-- SPDX-License-Identifier: MPL-2.0
-- RPControlCenter. Separate GUI; no modifications to other addons.
local addonName, addon = ...
local L = addon.Console.L
local names = {"RPChatMod", "HexerRP", "PaladinRP", "JaegerRP", "DruidenRP", "MagierRP", "KriegerRP", "PriesterRP", "SchurkenRP", "SchamanenRP"}
local resetOnMute = {KriegerRP=true, PriesterRP=true, SchurkenRP=true, SchamanenRP=true}
local noGroupAlias = {SchurkenRP=true, SchamanenRP=true}
local selected = "RPChatMod"
-- Installed/enabled addons are not necessarily loaded for this character.
local function isLoaded(name)
    if not name then return false end
    local check = C_AddOns and C_AddOns.IsAddOnLoaded
    if type(check) ~= "function" then check = IsAddOnLoaded end
    if type(check) ~= "function" then return false end
    local loaded = check(name)
    return loaded == true or loaded == 1
end
local function current()
    if not isLoaded(selected) then return nil end
    local addon = _G[selected]
    if type(addon) == "table" and addon.ready and type(addon.db) == "table" then return addon end
    return nil
end
local function quietCore()
    if not isLoaded("RPChatMod") then return nil end
    local core = _G.RPChatMod
    if type(core) == "table" and core.ready and type(core.db) == "table"
        and type(core.db.quietLogin) == "boolean" and type(core.SetQuietLogin) == "function" then
        return core
    end
end
local function hasMusic(addon)
    return selected ~= "RPChatMod" and addon ~= nil
        and type(addon.db.musicEnabled) == "boolean" and type(addon.db.musicChance) == "number"
end
local function personalPriority(a)
    if a and type(a.GetPersonalTextChance) == "function"
        and type(a.SelectPersonalOrStandard) == "function" then
        local value = a.GetPersonalTextChance()
        if type(value) == "number" and value >= 0 and value <= 100
            and value == math.floor(value) then return value end
    end
end
local main, controls = nil, {}
local activeTab = "general"
local buildingTab = nil
local tabRegions = {general={}, ambient={}, class={}}
local function trackRegion(region)
    if region and buildingTab then
        local point, relative, relativePoint, x, y = region:GetPoint(1)
        if point and relative then
            table.insert(tabRegions[buildingTab], {widget=region, point=point, relative=relative, relativePoint=relativePoint, x=x, y=y})
        end
    end
end
local tabOffsets = {general=-25, ambient=275, class=440}
local function showTab(which)
    activeTab = which
    for tab, entries in pairs(tabRegions) do
        for _, entry in ipairs(entries) do
            local widget = entry.widget
            widget:ClearAllPoints()
            local offset = tabOffsets[tab] or 0
            if tab == "class" and entry.y > -500 then offset = 130 end
            widget:SetPoint(entry.point, entry.relative, entry.relativePoint, entry.x, entry.y + offset)
            if tab == which then widget:Show() else widget:Hide() end
        end
    end
    if controls.musicWidgets then
        for _, widget in ipairs(controls.musicWidgets) do
            local a = current()
            if which ~= "class" or not selected or selected == "RPChatMod" or (a and not hasMusic(a)) then widget:Hide() end
        end
    end
    if controls.raceLabel then
        local mage = selected ~= nil and selected ~= "RPChatMod"
        local rc = selected == "RPChatMod"
        for _, entry in ipairs(tabRegions.class) do
            local isMage = entry.widget == controls.mageLabel or entry.widget == controls.mageRaceValue or entry.widget == controls.mageRaceMinus or entry.widget == controls.mageRacePlus
            local isRC = entry.widget == controls.raceLabel or entry.widget == controls.raceFrame or entry.widget == controls.group or entry.widget == controls.groupLabel or entry.widget == controls.native or entry.widget == controls.nativeLabel or entry.widget == controls.statusButton
            if which == "class" and ((isMage and mage) or (isRC and rc)) then entry.widget:Show()
            elseif which == "class" and (isMage or isRC) then entry.widget:Hide() end
        end
    end
end
local function db()
    RPControlCenter_CharacterDB = type(RPControlCenter_CharacterDB) == "table" and RPControlCenter_CharacterDB or {}
    local data = RPControlCenter_CharacterDB
    if type(data.debug) ~= "boolean" then data.debug = false end
    if type(data.previousChance) ~= "table" then data.previousChance = {} end
    return data
end
local function info(message)
    addon.Console.Notify(message)
end
local function makeText(parent, text, x,y, width)
    local label = parent:CreateFontString(nil,"OVERLAY","GameFontNormal")
    label:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y)
    label:SetWidth(width or 280); label:SetJustifyH("LEFT");label:SetText(text)
    trackRegion(label)
    return label
end
local function button(parent, text, x,y,w, fn)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(w or 135,24);b:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y)
    b:SetText(text);b:SetScript("OnClick",fn)
    trackRegion(b)
    return b
end
local function setSetting(key, value)
    local addon=current()
    if not addon then return end
    if key == "chatChannel" and value == "GROUP" and noGroupAlias[selected] then return end
    if key == "outputLanguage" and type(addon.SetOutputLanguage) == "function" then
        local ok, why=addon.SetOutputLanguage(value)
        if not ok then info(L("Sprache nicht verfuegbar: ", "Language unavailable: ", "Langue indisponible : ")..tostring(why));return end
    elseif type(addon.SetSetting)=="function" then addon.SetSetting(key,value)
    else addon.db[key]=value end
    if resetOnMute[selected] and key == "textChance" and tonumber(value) == 0 and
        type(addon.ResetAmbientTimer) == "function" then
        addon.ResetAmbientTimer()
    end
    if db().debug then info(selected .. "." .. key .. " = " .. tostring(value)) end
end
local function dropdown(parent,x,y,width,options,onPick,available)
    local d=CreateFrame("Frame",nil,parent,"UIDropDownMenuTemplate")
    d:SetPoint("TOPLEFT",parent,"TOPLEFT",x-16,y+5)
    UIDropDownMenu_SetWidth(d,width or 165)
    UIDropDownMenu_Initialize(d,function(self,level)
        for _,opt in ipairs(options) do
            if not available or available(opt[1]) then
                local item=UIDropDownMenu_CreateInfo()
                item.text=opt[2];item.value=opt[1]
                item.func=function()
                    if not available or available(opt[1]) then
                        UIDropDownMenu_SetSelectedValue(d,opt[1]);onPick(opt[1])
                    end
                end
                UIDropDownMenu_AddButton(item,level)
            end
        end
    end)
    trackRegion(d)
    local setter = function(value, emptyText)
        UIDropDownMenu_SetSelectedValue(d,value)
        UIDropDownMenu_SetText(d, (function()
            for _,o in ipairs(options) do if o[1]==value then return o[2] end end
            return value == nil and (emptyText or "") or tostring(value)
        end)())
    end
    return setter, d
end
local function checkbox(parent,text,x,y,fn)
    local c=CreateFrame("CheckButton",nil,parent,"UICheckButtonTemplate")
    c:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y);c:SetSize(28,28)
    local label=makeText(parent,text,x+32,y-6,300)
    c:SetScript("OnClick",function(self) fn(self:GetChecked() and true or false) end)
    trackRegion(c)
    return c,label
end
local refresh
local function create()
    if main then return end
    main=CreateFrame("Frame","RPControlCenterFrame",UIParent,"BasicFrameTemplateWithInset")
    main:SetSize(650,465);main:SetPoint("CENTER")
    main:SetMovable(true);main:EnableMouse(true)
    main:RegisterForDrag("LeftButton");main:SetScript("OnDragStart",main.StartMoving);main:SetScript("OnDragStop",main.StopMovingOrSizing)
    main.TitleText:SetText("RPControlCenter " .. addon.Console.Version())
    main:SetClampedToScreen(true)
    main:Hide()
    main:SetScript("OnShow",function() if refresh then refresh() end end)
    makeText(main,"AddOn",20,-45)
    local addonOptions = {}
    for _, name in ipairs(names) do addonOptions[#addonOptions+1] = {name,name} end
    controls.selectAddon,controls.addonFrame=dropdown(main,120,-44,200,addonOptions,
        function(v) selected=v;refresh() end,isLoaded)
    controls.status=makeText(main,"",20,-88,560)
    buildingTab = "general"
    controls.output=checkbox(main,L("RP-Textausgabe aktiv", "RP text output enabled", "Sortie de texte RP active"),20,-123,function(enabled)
        local addon=current();if not addon then return end
        local memory=db().previousChance
        if enabled then
            local value=tonumber(memory[selected]) or addon.defaults.textChance or 30
            if value<=0 then value=addon.defaults.textChance or 30 end
            setSetting("textChance",value)
        else
            if addon.db.textChance>0 then memory[selected]=addon.db.textChance end
            setSetting("textChance",0)
        end
        refresh()
    end)
    makeText(main,L("Textwahrscheinlichkeit", "Text probability", "Probabilité du texte"),20,-169)
    controls.chanceValue=makeText(main,"",205,-169,65)
    controls.chanceMinus=button(main,"- 10 %",290,-164,82,function()
        local a=current();if not a then return end
        setSetting("textChance",math.max(0,(tonumber(a.db.textChance) or 0)-10));refresh()
    end)
    controls.chancePlus=button(main,"+ 10 %",385,-164,82,function()
        local a=current();if not a then return end
        setSetting("textChance",math.min(100,(tonumber(a.db.textChance) or 0)+10));refresh()
    end)
    makeText(main,L("Textsprache", "Text language", "Langue du texte"),20,-211)
    controls.lang,controls.langFrame=dropdown(main,170,-207,155,{{"deDE","Deutsch"},{"enUS","English"},{"frFR","Français"}},function(v)setSetting("outputLanguage",v);refresh() end)
    controls.channelLabel=makeText(main,L("Ausgabekanal", "Output channel", "Canal de sortie"),20,-250)
    controls.channel,controls.channelFrame=dropdown(main,170,-246,155,{
        {"SAY",L("Sagen", "Say", "Dire")},{"YELL",L("Schreien", "Yell", "Crier")},{"PARTY",L("Gruppe", "Party", "Groupe")},
        {"RAID",L("Schlachtzug", "Raid", "Raid")},{"INSTANCE_CHAT",L("Instanz", "Instance", "Instance")},{"AUTO",L("Automatisch", "Automatic", "Automatique")},{"GROUP",L("Gruppenkanal", "Group channel", "Canal de groupe")}
    },function(v)setSetting("chatChannel",v);refresh() end,
        function(v) return v ~= "GROUP" or not noGroupAlias[selected] end)
    buildingTab = "class"
    controls.raceLabel=makeText(main,L("Volkssprache (nur RPChatMod)", "Racial language (RPChatMod only)", "Langue raciale (RPChatMod uniquement)"),20,-290,235)
    controls.race,controls.raceFrame=dropdown(main,275,-286,165,{{"auto",L("Automatisch", "Automatic", "Automatique")},{"on",L("Erzwingen", "Force", "Forcer")},{"off",L("Aus", "Off", "Désactivé")}},function(v)setSetting("racialLanguageMode",v);refresh() end)
    controls.group,controls.groupLabel=checkbox(main,L("Gruppensprache verwenden (nur RPChatMod)", "Use group language (RPChatMod only)", "Langue de groupe (RPChatMod uniquement)"),20,-326,function(v)
        setSetting("groupLanguageMode",v and "on" or "off");refresh()
    end)
    controls.native,controls.nativeLabel=checkbox(main,L("Native WoW-Emotes (nur RPChatMod)", "Native WoW emotes (RPChatMod only)", "Emotes WoW natives (RPChatMod uniquement)"),20,-359,function(v)
        setSetting("nativeEmotes",v);refresh()
    end)
    buildingTab = "general"
    controls.debug,controls.debugLabel=checkbox(main,L("Diagnosemeldungen bei Aenderungen", "Log setting changes", "Journaliser les modifications"),20,-392,function(v)
        db().debug=v;refresh()
    end)
    buildingTab = "ambient"
    controls.ambientLabel=makeText(main,L("Ambient-System (unterstützte Klassen-AddOns)", "Ambient system (supported class addons)", "Système ambiant (extensions compatibles)"),20,-431,520)
    controls.ambient=checkbox(main,L("Ambient aktiviert", "Ambient enabled", "Ambiance active"),20,-458,function(value)
        local a=current(); if not a or type(a.db.ambientEnabled) ~= "boolean" then return end
        setSetting("ambientEnabled",value)
        if a.ResetAmbientTimer then a.ResetAmbientTimer() end
        refresh()
    end)
    controls.ambientCombat=checkbox(main,L("Ambient im Kampf zulassen", "Allow ambient in combat", "Ambiance en combat"),245,-458,function(value)
        setSetting("ambientInCombat",value);refresh()
    end)
    controls.ambientChance=makeText(main,L("Ambient-Chance: --", "Ambient chance: --", "Chance ambiante : --"),20,-500,220)
    controls.ambientMinus=button(main,"- 10 %",250,-494,80,function()
        local a=current();if not a or type(a.db.ambientChance)~="number" then return end
        setSetting("ambientChance",math.max(0,a.db.ambientChance-10));refresh()
    end)
    controls.ambientPlus=button(main,"+ 10 %",340,-494,80,function()
        local a=current();if not a or type(a.db.ambientChance)~="number" then return end
        setSetting("ambientChance",math.min(100,a.db.ambientChance+10));refresh()
    end)
    controls.ambientInterval=makeText(main,L("Ambient-Intervall: --", "Ambient interval: --", "Intervalle ambiant : --"),20,-545,280)
    controls.ambientTest=button(main,L("Test Ambient", "Test ambient", "Tester ambiance"),390,-541,165,function()
        local a=current()
        if not a or type(a.TryAmbient)~="function" then info(L("Ambient nicht verfuegbar.", "Ambient unavailable.", "Ambiance indisponible."));return end
        if not a.TryAmbient(nil,true) then info(L("Ambient-Ausgabe blockiert: Klasse, Kampf, Cooldown oder deaktiviert.", "Ambient blocked: class, combat, cooldown or disabled.", "Ambiance bloquée : classe, combat, recharge ou désactivation.")) end
    end)
    controls.intervalHint=makeText(main,L("Intervall aendern (je 30 Sek.):", "Adjust interval (30 seconds):", "Modifier l’intervalle (30 s) :"),20,-588,240)
    local function adjustInterval(which, delta)
        local a=current()
        if not a or type(a.db.ambientMinInterval) ~= "number" or type(a.db.ambientMaxInterval) ~= "number" then return end
        local lower = math.max(30, math.min(3600, math.floor(a.db.ambientMinInterval)))
        local upper = math.max(30, math.min(7200, math.floor(a.db.ambientMaxInterval)))
        if which == "min" then
            lower = math.max(30, math.min(3600, lower + delta))
            if lower > upper then upper = lower end
        else
            upper = math.max(30, math.min(7200, upper + delta))
            if upper < lower then lower = upper end
        end
        setSetting("ambientMinInterval",lower)
        setSetting("ambientMaxInterval",upper)
        if type(a.ResetAmbientTimer) == "function" then a.ResetAmbientTimer() end
        refresh()
    end
    controls.minDown=button(main,"Min -30",245,-583,86,function() adjustInterval("min",-30) end)
    controls.minUp=button(main,"Min +30",335,-583,86,function() adjustInterval("min",30) end)
    controls.maxDown=button(main,"Max -30",425,-583,86,function() adjustInterval("max",-30) end)
    controls.maxUp=button(main,"Max +30",515,-583,86,function() adjustInterval("max",30) end)
    buildingTab = "class"
    controls.mageLabel=makeText(main,L("Volkstypische Fähigkeits- und Zaubertexte", "Racial ability and spell texts", "Textes raciaux des sorts et techniques"),20,-605,300)
    controls.mageRaceValue=makeText(main,"--",305,-605,70)
    controls.mageRaceMinus=button(main,"- 10 %",390,-600,85,function()
        local a=current()
        if not a or type(a.db.racialTextChance)~="number" then return end
        setSetting("racialTextChance",math.max(0,a.db.racialTextChance-10))
        refresh()
    end)
    controls.mageRacePlus=button(main,"+ 10 %",480,-600,85,function()
        local a=current()
        if not a or type(a.db.racialTextChance)~="number" then return end
        setSetting("racialTextChance",math.min(100,a.db.racialTextChance+10))
        refresh()
    end)
    -- MusicRP appears for addons with compatible per-character settings.
    controls.musicEnabled,controls.musicEnabledLabel=checkbox(main,L("MusicRP (Klassen mit MusicRP)", "MusicRP (supported classes)", "MusicRP (classes compatibles)"),20,-750,function(value)
        local a=current()
        if not hasMusic(a) then return end
        setSetting("musicEnabled",value);refresh()
    end)
    controls.musicChanceLabel=makeText(main,L("MusicRP-Chance: --", "MusicRP chance: --", "Chance MusicRP : --"),20,-790,210)
    controls.musicMinus=button(main,"- 5 %",260,-785,90,function()
        local a=current()
        if not hasMusic(a) then return end
        setSetting("musicChance",math.max(0,a.db.musicChance-5));refresh()
    end)
    controls.musicPlus=button(main,"+ 5 %",365,-785,90,function()
        local a=current()
        if not hasMusic(a) then return end
        setSetting("musicChance",math.min(100,a.db.musicChance+5));refresh()
    end)
    controls.musicHint=makeText(main,L("Eigene Songmotive, keine Original-Lyrics", "Original song motifs, no quoted lyrics", "Motifs musicaux originaux, sans paroles citées"),20,-825,460)
    controls.musicWidgets={controls.musicEnabled,controls.musicEnabledLabel,
        controls.musicChanceLabel,controls.musicMinus,controls.musicPlus,controls.musicHint}
    controls.statusButton=button(main,L("Sprachstatus", "Language status", "État des langues"),390,-700,150,function()
        local a=_G.RPChatMod
        if isLoaded("RPChatMod") and a and a.ready and a.HandleCommand then a.HandleCommand("languagestatus")
        else info(L("RPChatMod ist nicht geladen", "RPChatMod is not loaded", "RPChatMod n’est pas chargé")) end
    end)
    buildingTab = "general"
    controls.quietLogin,controls.quietLabel=checkbox(main,L(
        "Leiser Login (ab nächstem /reload)", "Quiet login (after next /reload)",
        "Connexion silencieuse (au prochain /reload)"),20,-298,function(value)
        local core=quietCore()
        if core then core.SetQuietLogin(value) end
        refresh()
    end)
    controls.quietLabel:SetWidth(550)
    -- The runtime command also saves this field directly. Generic SetSetting
    -- implementations in older classes may reject unknown settings.
    local function changePriority(value, relative)
        local a = current()
        local before = personalPriority(a)
        if before == nil then return end
        a.db.personalTextChance = math.max(0, math.min(100, relative and before + value or value))
        if db().debug then info(selected .. ".personalTextChance = " .. tostring(a.db.personalTextChance)) end
        refresh()
    end
    controls.priorityLabel=makeText(main,"",20,-365,295)
    controls.priorityZero=button(main,"0 %",320,-360,65,function() changePriority(0,false) end)
    controls.priorityMinus=button(main,"- 5",390,-360,65,function() changePriority(-5,true) end)
    controls.priorityPlus=button(main,"+ 5",460,-360,65,function() changePriority(5,true) end)
    controls.priorityFull=button(main,"100 %",530,-360,85,function() changePriority(100,false) end)
    controls.priorityButtons={controls.priorityZero,controls.priorityMinus,controls.priorityPlus,controls.priorityFull}
    buildingTab = nil
    button(main,L("Hilfe", "Help", "Aide"),20,-420,90,function()
        info(L("/rpconfig zeigt die GUI. Einstellungen werden pro Charakter gespeichert.", "/rpconfig opens the GUI. Settings are saved per character.", "/rpconfig ouvre l’interface. Les réglages sont propres au personnage."))
        info(L("0% Textchance unterdrueckt Texte, nicht unbedingt Emote-Animationen.", "0% text chance suppresses text, not necessarily emote animations.", "0 % supprime les textes, pas forcément les animations d’emotes."))
        info(L("Persönliche Priorität: 0 = nur Standard, 100 = persönliche Texte bevorzugen; 1–99 = Mischung. Keine zusätzliche Textchance.", "Personal priority: 0 = standard only, 100 = prefer personal; 1–99 = mix. Not an output chance.", "Priorité personnelle : 0 = standard, 100 = priorité aux textes personnels ; 1–99 = mélange. Pas une chance de sortie."))
        info(L("Debug protokolliert Aenderungen im Control Center; kein globales AddOn-Log.", "Debug logs Control Center changes, not all addon messages.", "Le diagnostic journalise les modifications du panneau, pas toutes les extensions."))
    end)
    button(main,L("Allgemein", "General", "Général"),20,-116,130,function() showTab("general") end)
    button(main,"Ambient",160,-116,130,function() showTab("ambient") end)
    button(main,L("Klasse", "Class", "Classe"),300,-116,130,function() showTab("class") end)
    -- The diagnostic toggle belongs to the general page, not to Ambient.
    for _, entry in ipairs(tabRegions.general) do
        if entry.widget == controls.debug then entry.y = -335 end
        if entry.widget == controls.debugLabel then entry.y = -341 end
    end
    showTab(activeTab)
end
refresh=function()
    if not main then return end
    -- Keep the current selection if still loaded; otherwise use the first
    -- loaded supported addon, or a genuine empty state.
    if not isLoaded(selected) then
        selected = nil
        for _, name in ipairs(names) do
            if isLoaded(name) then selected = name; break end
        end
    end
    controls.selectAddon(selected, L("Keine RP-AddOns geladen", "No RP addons loaded", "Aucune extension RP chargée"))
    if selected then UIDropDownMenu_EnableDropDown(controls.addonFrame)
    else UIDropDownMenu_DisableDropDown(controls.addonFrame) end
    local a=current()
    controls.status:SetText(a and (L("Aktiv: ", "Active: ", "Actif : ") .. selected .. L(" | gespeicherte Charaktereinstellungen", " | saved character settings", " | réglages du personnage"))
        or (selected and (selected .. L(" ist noch nicht bereit", " is not ready yet", " n’est pas encore prête"))
            or L("Kein unterstütztes RP-AddOn geladen.", "No supported RP addon loaded.", "Aucune extension RP compatible chargée.")))
    local present=a~=nil
    local d=present and a.db or {}
    controls.output:SetChecked(present and (tonumber(d.textChance) or 0)>0)
    controls.chanceValue:SetText(present and (tostring(d.textChance).." %") or "--")
    controls.lang(d.outputLanguage or "deDE")
    controls.channel(d.chatChannel or "SAY")
    local rc=present and selected=="RPChatMod"
    controls.race(d.racialLanguageMode or "auto")
    controls.group:SetChecked(rc and d.groupLanguageMode=="on")
    controls.native:SetChecked(rc and d.nativeEmotes and true or false)
    controls.raceLabel:SetText(L("Volkssprache", "Racial language", "Langue raciale")..(rc and "" or L(" (nur RPChatMod)", " (RPChatMod only)", " (RPChatMod uniquement)")))
    local ambientAvailable=present and type(d.ambientEnabled)=="boolean" and type(a.TryAmbient)=="function"
    controls.ambient:SetChecked(ambientAvailable and d.ambientEnabled)
    controls.ambient:SetEnabled(ambientAvailable)
    controls.ambientCombat:SetChecked(ambientAvailable and d.ambientInCombat)
    controls.ambientCombat:SetEnabled(ambientAvailable)
    controls.ambientChance:SetText(ambientAvailable and (L("Ambient-Chance: ", "Ambient chance: ", "Chance ambiante : ")..tostring(d.ambientChance).." %") or L("Ambient-Chance: --", "Ambient chance: --", "Chance ambiante : --"))
    controls.ambientInterval:SetText(ambientAvailable and (L("Intervall: ", "Interval: ", "Intervalle : ")..tostring(d.ambientMinInterval)..L(" bis ", " to ", " à ")..tostring(d.ambientMaxInterval)..L(" Sekunden", " seconds", " secondes")) or L("Intervall: --", "Interval: --", "Intervalle : --"))
    for _, b in ipairs({controls.minDown,controls.minUp,controls.maxDown,controls.maxUp,controls.ambientMinus,controls.ambientPlus,controls.ambientTest}) do b:SetEnabled(ambientAvailable) end
    local mage = present and selected~="RPChatMod" and type(d.racialTextChance)=="number"
    controls.mageRaceValue:SetText(mage and (tostring(d.racialTextChance).." %") or "--")
    controls.mageRaceMinus:SetEnabled(mage)
    controls.mageRacePlus:SetEnabled(mage)
    local musicAvailable=hasMusic(a)
    controls.musicEnabled:SetChecked(musicAvailable and d.musicEnabled)
    controls.musicEnabled:SetEnabled(musicAvailable)
    controls.musicChanceLabel:SetText(musicAvailable and
        (L("MusicRP-Chance: ", "MusicRP chance: ", "Chance MusicRP : ")..tostring(d.musicChance).." %") or L("MusicRP-Chance: --", "MusicRP chance: --", "Chance MusicRP : --"))
    controls.musicMinus:SetEnabled(musicAvailable)
    controls.musicPlus:SetEnabled(musicAvailable)
    local core=quietCore()
    controls.quietLogin:SetChecked(core ~= nil and core.db.quietLogin)
    controls.quietLogin:SetEnabled(core ~= nil)
    local priority=personalPriority(a)
    controls.priorityLabel:SetText(priority ~= nil and
        (L("Persönliche Textpriorität: ", "Personal text priority: ", "Priorité personnelle : ") .. tostring(priority) .. " %")
        or (a and L("Textpriorität: AddOn-Update nötig", "Personal priority: update AddOn", "Priorité : mettre à jour l’extension")
            or L("Textpriorität: --", "Personal priority: --", "Priorité personnelle : --")))
    for _, b in ipairs(controls.priorityButtons) do b:SetEnabled(priority ~= nil) end
    controls.quietLabel:SetText(core and L(
        "Leiser Login (ab nächstem /reload)", "Quiet login (after next /reload)",
        "Connexion silencieuse (au prochain /reload)") or L(
        "Leiser Login (RPChatMod 0.7.6+ erforderlich)", "Quiet login (requires RPChatMod 0.7.6+)",
        "Connexion silencieuse (RPChatMod 0.7.6+ requis)"))
    controls.debug:SetChecked(db().debug)
    showTab(activeTab)
    -- Disable protected choices when the chosen addon is unavailable.
    controls.output:SetEnabled(present)
    controls.chanceMinus:SetEnabled(present)
    controls.chancePlus:SetEnabled(present)
    local setDropdownEnabled = present and UIDropDownMenu_EnableDropDown or UIDropDownMenu_DisableDropDown
    setDropdownEnabled(controls.langFrame)
    setDropdownEnabled(controls.channelFrame)
    if rc then UIDropDownMenu_EnableDropDown(controls.raceFrame)
    else UIDropDownMenu_DisableDropDown(controls.raceFrame) end
    controls.statusButton:SetEnabled(rc)
    controls.group:SetEnabled(rc)
    controls.native:SetEnabled(rc)
end
SLASH_RPCONTROLCENTER1="/rpconfig"
SLASH_RPCONTROLCENTER2="/rpcc"
SlashCmdList["RPCONTROLCENTER"]=function(message)
    create()
    if main:IsShown() then main:Hide() else refresh();main:Show() end
end
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent",function(_, event, loadedName)
    if event == "PLAYER_LOGIN" then
        db();addon.Console.Login()
    elseif event == "ADDON_LOADED" then
        -- Ignore unrelated addons; the dropdown only manages the RP suite.
        for _, name in ipairs(names) do
            if loadedName == name then
                if main and main:IsShown() then refresh() end
                return
            end
        end
        return
    end
    if main and main:IsShown() then refresh() end
end)
