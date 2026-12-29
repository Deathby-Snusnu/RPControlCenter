-- SPDX-License-Identifier: MPL-2.0
local env = setmetatable({}, {__index=_G})
env._G=env
env.UIParent={}
env.SlashCmdList={}
env.print=function() end
local loaded={}
local function isLoaded(name) return loaded[name] == true end
env.C_AddOns={GetAddOnMetadata=function(name,key) assert(name=="RPControlCenter" and key=="Version"); return "9.8.7" end,
    IsAddOnLoaded=isLoaded}
-- The modern API is authoritative even when the legacy API disagrees.
env.IsAddOnLoaded=function() return true end
local window, eventFrame
local dropdowns, buttons, checks = {}, {}, {}
local function widget()
    local w={scripts={},shown=true,enabled=true}
    function w:SetPoint(...) self.point={...} end
    function w:GetPoint() return (unpack or table.unpack)(self.point or {}) end
    function w:ClearAllPoints() self.point=nil end
    function w:SetScript(name,fn) self.scripts[name]=fn end
    function w:RegisterEvent(name) self.events=self.events or {}; self.events[name]=true; eventFrame=self end
    function w:Show() local old=self.shown; self.shown=true; if not old and self.scripts.OnShow then self.scripts.OnShow(self) end end
    function w:Hide() self.shown=false end
    function w:IsShown() return self.shown end
    function w:SetText(v) self.text=v end
    function w:SetChecked(v) self.checked=v end
    function w:GetChecked() return self.checked end
    function w:SetEnabled(v) self.enabled=v end
    function w:CreateFontString() return widget() end
    for _,k in ipairs({"SetSize","SetWidth","SetJustifyH","SetMovable","EnableMouse","RegisterForDrag","StartMoving","StopMovingOrSizing","SetClampedToScreen"}) do w[k]=function() end end
    return w
end
env.CreateFrame=function(kind,_,parent,template)
    local w=widget()
    if template=="BasicFrameTemplateWithInset" then w.TitleText=widget(); window=w end
    if template=="UIDropDownMenuTemplate" then dropdowns[#dropdowns+1]=w end
    if kind=="Button" then buttons[#buttons+1]=w end
    if kind=="CheckButton" then checks[#checks+1]=w end
    return w
end
local activeMenu
env.UIDropDownMenu_SetWidth=function() end
env.UIDropDownMenu_Initialize=function(w,fn) w.init=fn end
env.UIDropDownMenu_CreateInfo=function() return {} end
env.UIDropDownMenu_AddButton=function(item) activeMenu[item.value]=item.func end
env.UIDropDownMenu_SetSelectedValue=function(w,v) w.value=v end
env.UIDropDownMenu_SetText=function(w,v) w.text=v end
env.UIDropDownMenu_EnableDropDown=function(w) w.enabled=true end
env.UIDropDownMenu_DisableDropDown=function(w) w.enabled=false end
local function fire(event,name)
    assert(eventFrame.events[event], "event not registered: "..event)
    eventFrame.scripts.OnEvent(eventFrame,event,name)
end
local function menu(i)
    activeMenu={}
    dropdowns[i].init(dropdowns[i],1)
    return activeMenu
end
local function pick(i,v) assert(menu(i)[v],"missing option "..v)() end
local function click(label)
    for _,b in ipairs(buttons) do
        if b.text==label and b.shown and b.enabled then b.scripts.OnClick(b); return end
    end
    error("missing visible button "..label)
end
local function toggle(i,value)
    local w=checks[i]; assert(w.shown and w.enabled)
    w.checked=value; w.scripts.OnClick(w)
end
local function classAddon()
    local a={ready=true,defaults={textChance=30},db={textChance=30,outputLanguage="deDE",chatChannel="SAY",racialTextChance=40,ambientEnabled=true,ambientInCombat=false,ambientChance=70,ambientMinInterval=180,ambientMaxInterval=420,musicEnabled=false,musicChance=15},resets=0,ambientTests=0}
    a.ResetAmbientTimer=function() a.resets=a.resets+1 end
    a.TryAmbient=function() a.ambientTests=a.ambientTests+1; return true end
    return a
end
local rogue,shaman=classAddon(),classAddon()
-- Capability mirrors the new runtimes (absent field defaults to 100).
local function supportsPriority(a)
    a.GetPersonalTextChance=function()
        local v=a.db.personalTextChance
        if type(v)=="number" and v>=0 and v<=100 and v==math.floor(v) then return v end
        return 100
    end
    a.SelectPersonalOrStandard=function() error("Control Center must not select text") end
end
supportsPriority(rogue)
supportsPriority(shaman)
env.SchurkenRP=rogue; env.SchamanenRP=shaman
loaded.SchurkenRP=true; loaded.SchamanenRP=true
-- A global runtime table by itself is not proof of loading.
env.HexerRP=classAddon(); loaded.UnrelatedAddon=true
local namespace = {}
for _, path in ipairs({"core/Console.lua", "RPControlCenter.lua"}) do
    local f
    if setfenv then f=assert(loadfile(path)); setfenv(f,env)
    else f=assert(loadfile(path,"t",env)) end
    f("RPControlCenter",namespace)
end
env.SlashCmdList.RPCONTROLCENTER("")
assert(window.TitleText.text=="RPControlCenter 9.8.7")
local all=menu(1)
local count=0; for _ in pairs(all) do count=count+1 end
assert(count==2 and all.SchurkenRP and all.SchamanenRP)
assert(not all.HexerRP and not all.UnrelatedAddon and not all.RPChatMod)
assert(dropdowns[1].value=="SchurkenRP" and dropdowns[1].enabled)
fire("PLAYER_LOGIN")
assert(dropdowns[1].value=="SchurkenRP")
-- A loaded addon can still be waiting for its runtime to become ready.
loaded.JaegerRP=true; fire("ADDON_LOADED","JaegerRP")
assert(menu(1).JaegerRP and dropdowns[1].value=="SchurkenRP")
pick(1,"JaegerRP"); assert(not checks[1].enabled and not dropdowns[2].enabled)
loaded.JaegerRP=nil
fire("ADDON_LOADED","UnrelatedAddon")
assert(dropdowns[1].value=="JaegerRP") -- unrelated event is ignored
window:Hide(); window:Show()
assert(dropdowns[1].value=="SchurkenRP" and not menu(1).JaegerRP)
pick(1,"SchurkenRP")
click("- 5");assert(rogue.db.personalTextChance==95 and shaman.db.personalTextChance==nil)
click("0 %");click("- 5");assert(rogue.db.personalTextChance==0)
click("+ 5");assert(rogue.db.personalTextChance==5)
click("100 %");click("+ 5");assert(rogue.db.personalTextChance==100)
assert(rogue.db.textChance==30 and rogue.db.musicChance==15 and rogue.resets==0)
pick(1,"SchamanenRP");click("- 5");assert(shaman.db.personalTextChance==95 and rogue.db.personalTextChance==100)
shaman.db.personalTextChance="bad";pick(1,"SchamanenRP");click("- 5");assert(shaman.db.personalTextChance==95)
pick(1,"SchurkenRP")
assert(checks[8].shown and not checks[8].enabled)
local core=classAddon(); core.db.quietLogin=false
-- Old runtimes remain disabled; stale callbacks must not write the field.
env.RPChatMod=core
loaded.RPChatMod=true; fire("ADDON_LOADED","RPChatMod")
assert(menu(1).RPChatMod and dropdowns[1].value=="SchurkenRP")
pick(1,"RPChatMod")
for _,b in ipairs(buttons) do
    if b.text=="0 %" or b.text=="100 %" or b.text=="- 5" or b.text=="+ 5" then
        assert(b.shown and not b.enabled)
        b.scripts.OnClick(b)
    end
end
assert(core.db.personalTextChance==nil)
supportsPriority(core)
pick(1,"RPChatMod");click("0 %");assert(core.db.personalTextChance==0)
pick(1,"SchurkenRP")
core.SetQuietLogin=function(value)core.db.quietLogin=value;return true end
env.RPChatMod=core
pick(1,"SchurkenRP")
assert(checks[8].shown and checks[8].enabled)
toggle(8,true);assert(core.db.quietLogin == true and rogue.db.quietLogin == nil)
toggle(8,false);assert(core.db.quietLogin == false)
env.RPChatMod=nil; loaded.RPChatMod=nil
pick(1,"SchurkenRP");assert(not checks[8].enabled and not menu(1).RPChatMod)
pick(2,"enUS")
assert(rogue.db.outputLanguage=="enUS" and shaman.db.outputLanguage=="deDE")
assert(not menu(3).GROUP)
pick(3,"PARTY");assert(rogue.db.chatChannel=="PARTY")
toggle(1,false);assert(rogue.db.textChance==0 and rogue.resets==1)
toggle(1,true);assert(rogue.db.textChance==30)
click("Klasse")
assert(checks[7].shown and checks[7].enabled)
toggle(7,true);click("+ 5 %")
assert(rogue.db.musicEnabled and rogue.db.musicChance==20 and not shaman.db.musicEnabled)
click("+ 10 %");assert(rogue.db.racialTextChance==50)
click("Ambient")
toggle(5,false);assert(not rogue.db.ambientEnabled and rogue.resets==2)
toggle(5,true);toggle(6,true)
click("Min +30");assert(rogue.db.ambientMinInterval==210 and rogue.db.ambientInCombat)
click("Test Ambient");assert(rogue.ambientTests==1 and shaman.ambientTests==0)
pick(1,"SchamanenRP");click("Allgemein")
assert(not menu(3).GROUP);pick(3,"YELL");pick(2,"frFR")
toggle(1,false);toggle(1,true)
assert(shaman.db.textChance==30 and shaman.resets==1)
click("Klasse");toggle(7,true);click("- 5 %")
assert(shaman.db.musicChance==10 and rogue.db.musicChance==20)
assert(shaman.db.chatChannel=="YELL" and rogue.db.chatChannel=="PARTY")
shaman.db.musicChance=nil
pick(1,"SchamanenRP");assert(not checks[7].shown and not checks[7].enabled)
env.SchamanenRP=nil
pick(1,"SchamanenRP");assert(checks[7].shown and not checks[7].enabled)
local stale=menu(1).SchamanenRP
loaded.SchamanenRP=nil
stale(); assert(not menu(1).SchamanenRP)
window:Hide();window:Show()
assert(dropdowns[1].value=="SchurkenRP")
-- Empty state, even with global runtime tables still present.
loaded.SchurkenRP=nil
window:Hide();window:Show()
assert(next(menu(1))==nil and dropdowns[1].value==nil and not dropdowns[1].enabled)
assert(not checks[1].enabled and not dropdowns[2].enabled and not checks[7].shown)
click("Allgemein"); assert(not checks[1].enabled)
for _,b in ipairs(buttons) do
    if b.text=="0 %" or b.text=="100 %" or b.text=="- 5" or b.text=="+ 5" then
        assert(not b.enabled);b.scripts.OnClick(b)
    end
end
assert(rogue.db.personalTextChance==100)
loaded.RPChatMod=true; env.RPChatMod=core
fire("ADDON_LOADED","RPChatMod")
assert(dropdowns[1].value=="RPChatMod" and dropdowns[1].enabled)
click("Klasse");assert(not checks[7].shown)
loaded.SchurkenRP=true;fire("ADDON_LOADED","SchurkenRP")
assert(dropdowns[1].value=="RPChatMod")
assert(menu(3).GROUP)
for _,name in ipairs({"KriegerRP","PriesterRP","MagierRP","PaladinRP"}) do
    local old=classAddon(); env[name]=old; loaded[name]=true; fire("ADDON_LOADED",name)
    pick(1,name);click("Allgemein");toggle(1,false)
    if name=="KriegerRP" or name=="PriesterRP" then assert(old.resets==1) end
    toggle(1,true);assert(old.db.textChance==30)
    click("Klasse");toggle(7,true);click("+ 5 %")
    assert(old.db.musicEnabled and old.db.musicChance==20)
end
-- Client UI language must not change the independent RP output locale.
for _, locale in ipairs({
    {"enUS", "General", "Class", "Help", "Say"},
    {"enGB", "General", "Class", "Help", "Say"},
    {"frFR", "Général", "Classe", "Aide", "Dire"},
}) do
    env.GetLocale=function() return locale[1] end
    -- Legacy loader API, including the numeric boolean used by older clients.
    env.C_AddOns.IsAddOnLoaded=nil
    env.IsAddOnLoaded=function(name) return loaded[name] and 1 or nil end
    dropdowns, buttons, checks = {}, {}, {}
    local fresh={}
    for _, path in ipairs({"core/Console.lua", "RPControlCenter.lua"}) do
        local f
        if setfenv then f=assert(loadfile(path)); setfenv(f,env)
        else f=assert(loadfile(path,"t",env)) end
        f("RPControlCenter",fresh)
    end
    env.SlashCmdList.RPCONTROLCENTER("")
    assert(dropdowns[3].text==locale[5])
    assert(menu(1).RPChatMod and menu(1).SchurkenRP and not menu(1).HexerRP)
    click(locale[3]); assert(not checks[8].shown)
    click(locale[2]); assert(checks[8].shown)
    click(locale[4])
    pick(1,"SchurkenRP")
    assert(rogue.db.outputLanguage=="enUS")
end
-- Clients without a load-state API must not pretend any addon is loaded.
env.IsAddOnLoaded=nil
window:Hide();window:Show()
assert(next(menu(1))==nil and not dropdowns[1].enabled and dropdowns[1].value==nil)
print("RPControlCenter GUI mock tests passed")
