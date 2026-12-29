# Readme

## Aktueller Quellstand: 0.3.6 (unveröffentlicht)

Die AddOn-Auswahl zeigt nur tatsächlich geladene, unterstützte RP-AddOns
(anhand der WoW-Lade-API, nicht der Installation oder Charakterklasse).
Die Auswahl bleibt beim Aktualisieren erhalten, solange ihr AddOn geladen ist;
sonst wird das erste geladene AddOn gewählt. Ohne geladene RP-AddOns bleibt
die Auswahl leer und deaktiviert. Nachladen und erneutes Öffnen aktualisieren
die Auswahl. Geladene, aber noch nicht bereite AddOns bleiben sichtbar, ihre
Einstellungen sind gesperrt. Keine Änderungen an SavedVariables oder Chatversand.
Ingame-Abnahme offen.

## Historischer Quellstand: 0.3.5 (unveröffentlicht)

Im Tab **Allgemein**: persönliche Textpriorität pro ausgewähltem AddOn und Charakter.
0 % = nur Standard, 100 % = persönliche Texte bevorzugen (Standardwert), ±5
Prozentpunkte für Mischmodi. Exakte Zwischenwerte sind weiterhin per Slash-Befehl
möglich. Nur geladene, kompatible Runtimes aktivieren die Bedienelemente.
Unabhängig von Text-, Ambient- und MusicRP-Auslösechancen; keine Änderung an
Chatversand oder Cooldowns. Ingame-Abnahme offen.

## Historischer Quellstand: 0.3.4 (unveröffentlicht)

Quiet Login: optionaler, charakterbezogener Modus über RPChatMod; nur Login-Zeilen fremder Klassen werden unterdrückt. Ohne kompatibles RPChatMod, bei unbekannter Klasse oder deaktivierter Einstellung bleibt die Meldung sichtbar. Warnungen und Fehler bleiben immer sichtbar. Zentraler Schalter auf Allgemein, nur bei kompatiblem RPChatMod verfügbar; Oberfläche DE/EN/FR nach Client-Sprache. Keine Änderungen an RP-Texten, Chatversand oder Makros. Live-Abnahme offen.

## RPControlCenter 0.3.6

## Historischer Quellstand: 0.3.3 (unveröffentlicht)

Einheitliche lokale Lade- und Statuspräfixe (RPAddOns #30), TOC-Version auch im Fenstertitel. Eine Login-Zeile mit /rpconfig; kein neuer Hilfebefehl. Clientsprachabhängige Login-Texte in DE/EN/FR, bestehende GUI-Texte unverändert. Keine Änderung der Einstellungen oder RP-Ausgabe. Live-Client-Abnahme offen.

Zentrales Ingame-Fenster für RPChatMod, HexerRP, PaladinRP, JaegerRP, DruidenRP, MagierRP, KriegerRP, PriesterRP, SchurkenRP und SchamanenRP (sobald geladen).

## Installation

Kopiere `RPControlCenter` neben die gewünschten Text-AddOns in
`Interface/AddOns`. Aktiviere es in der AddOn-Auswahl. Öffne es mit
`/rpconfig` oder `/rpcc`; die anderen AddOns sind optional.

## Einstellungen

- AddOn-Auswahl: nur tatsächlich geladene RP-AddOns. Stellt die **echten** pro Charakter gespeicherten Einstellungen des ausgewählten AddOns dar, sobald dieses bereit ist.
- RP-Textausgabe: setzt `textChance` auf 0; bei Wiederaktivierung wird der vorherige positive Wert wiederhergestellt. Emote-Animationen können weiter ausgeführt werden.
- Textchance: ±10 Prozentpunkte; Textsprache: `outputLanguage`; Ausgabekanal: `chatChannel`.
- RPChatMod: `racialLanguageMode` (`auto/on/off`), `groupLanguageMode` (`on/off`), `nativeEmotes`.
- Ambient: aktivieren, Kampf-Freigabe, Chance in 10-Prozent-Schritten,
  Intervalländerung in 30-Sekunden-Schritten und Test für unterstützte
  Ambient-AddOns. Die Intervalle lassen sich auch über die Slash-Befehle
  der jeweiligen AddOns setzen. Details stehen in [AMBIENT.md](https://github.com/Deathby-Snusnu/RPAddOns/blob/main/docs/AMBIENT-HANDBUCH.md).
- Diagnose: meldet **nur Einstellungsänderungen durch das Control Center**, kein systemweites Debugging.
- Sprachstatus: ruft die bestehende Diagnose `/rc languagestatus` auf.

Die Optionen der ausgewählten Text-AddOns bleiben in ihren ursprünglichen
`SavedVariablesPerCharacter` gespeichert. Das Control Center speichert nur
Diagnosemodus und zuletzt verwendete Textchancen in
`RPControlCenter_CharacterDB`. Änderungen über Slash-Befehle werden beim
erneuten Öffnen aktualisiert. Die Bereiche heißen **Allgemein**, **Ambient**
und **Klasse**.

## MusicRP für die neun Klassen-AddOns

Im Tab **Klasse** stehen MusicRP-Aktivierung und Chance (±5 Prozentpunkte) für geladene, bereite Klassen-AddOns mit den kompatiblen Charaktereinstellungen `musicEnabled` (Boolean) und `musicChance` (Zahl) zur Verfügung. Ein geladenes, aber nicht bereites Klassen-AddOn hat deaktivierte Bedienelemente; bei RPChatMod oder geladenen inkompatiblen AddOns sind sie ausgeblendet. Werte werden ausschließlich in der gewählten Charakterdatenbank gespeichert.

## MagierRP

MagierRP erscheint in der AddOn-Auswahl, wenn es geladen ist. Für ein geladenes MagierRP gibt es die
Einstellung **volkstypische Zaubertexte** (0 bis 100 % in Schritten von 10 %).
Diese Änderung wird pro Charakter in den MagierRP-SavedVariables gespeichert.
Ohne geladenes und bereites MagierRP ist diese Einstellung deaktiviert.
MagierRP unterstützt den Ausgabekanal `chatChannel` und das konfigurierbare
Ambient-System mit Aktivierung, Kampf-Freigabe, Chance, Intervall und Test.
Die passenden Felder werden angezeigt, wenn MagierRP geladen und bereit ist. Die Integration benötigt
`racialTextChance` in der Charakterdatenbank und `_G.MagierRP`. Ein
Client-Test bleibt erforderlich.

## Grenzen

Dies ist eine erste WoW-Forever-16001-GUI. Die Textsprache ist **nicht** die
WoW-Volkssprache. Die Kanalliste blendet `GROUP` bei SchurkenRP und SchamanenRP aus. Bei anderen älteren AddOns kann die Option weiterhin angezeigt werden; `GROUP` nur für RPChatMod verwenden und ansonsten
die gültigen Kanäle der jeweiligen AddOn-README beachten. Keine automatische
Zaubererkennung, Textbearbeitung oder automatisches globales Debug-Logging.

## Backup

Vor der Installation vorhandene AddOn-Ordner und den `WTF`-Ordner sichern.
Das Control Center ändert keine Textlisten oder Quellcodedateien der anderen
AddOns. Im Spiel persistiert WoW SavedVariables beim Ausloggen/Reload.

## Test im Spiel

1. `/rpconfig`: prüfen, dass nur geladene RP-AddOns auswählbar sind. Für jedes geladene AddOn die Steuerung prüfen, insbesondere die Kanalauswahl.
2. RPChatMod: Volkssprache `auto`, Gruppensprache aktivieren, mit `/rc languagestatus` testen.
3. RP-Ausgabe deaktivieren, Chat-Text kontrollieren und anschließend wieder aktivieren.
4. `/reload`, gespeicherte Werte kontrollieren.
5. RP-AddOns vorübergehend charakterbezogen deaktivieren und neu laden; sie dürfen nicht erscheinen. Ohne geladene RP-AddOns muss die Auswahl leer sein. Andere AddOns dürfen nicht erscheinen.

## Lizenz

Code MPL-2.0, siehe `LICENSE`.

## KriegerRP

KriegerRP erscheint in der AddOn-Auswahl, sobald es installiert und geladen
ist. Unter **Klasse** kann dieselbe volkstypische Textchance wie beim Magier
geändert werden. Sprache, Chatkanal, Textchance und Cooldown bleiben
charakterbezogene Einstellungen in `KriegerRP_CharacterDB`.

KriegerRP wird in einem eigenständigen GitHub-Repository entwickelt:
[Deathby-Snusnu/KriegerRP](https://github.com/Deathby-Snusnu/KriegerRP).
RPAddOns bindet es als Git-Submodul ein.

### KriegerRP: Ambient und volkstypische Texte

Bei Auswahl von KriegerRP kann die Seite **Klasse** die Chance auf
volkstypische Texte verändern. Die Seite **Ambient** steuert
`ambientEnabled`, Kampffreigabe, Chance und Intervall. Ein Reset von
`KriegerRP.ResetAmbientTimer()` verwirft ausstehende Timerzustände.

**Wichtig:** KriegerRP verwendet ab dem angepassten Stand in
[KriegerRP PR #1](https://github.com/Deathby-Snusnu/KriegerRP/pull/1)
dieselbe wartende Ambient-Ausgabe wie die älteren Klassen-AddOns:
Ein Timer sendet keinen Chat. Der Text erscheint erst anlässlich
eines aktiv ausgelösten RP-Befehls.

Neue Krieger-Charaktere starten mit 30 % Textchance, 20 Sekunden
Cooldown und aktivierter Ambient-Vormerkung (180 bis 420 Sekunden).
Vorhandene SavedVariables werden nicht pauschal überschrieben.
Siehe das [KriegerRP-Ambient-Handbuch](https://github.com/Deathby-Snusnu/KriegerRP/blob/feature/initial-warrior-addon/AMBIENT.md).

## PriesterRP

PriesterRP erscheint in der AddOn-Auswahl, sobald es installiert und geladen ist. Der Reiter **Klasse** steuert `racialTextChance`, **Ambient** steuert vorgemerkte Ambient-Texte. Sprache, Ausgabechance, Cooldown und Kanal bleiben pro Charakter in `PriesterRP_CharacterDB` gespeichert. Das Control Center verändert keine Quelldateien des Priester-AddOns.

PriesterRP liegt jetzt als eigenständiges Repository unter [Deathby-Snusnu/PriesterRP](https://github.com/Deathby-Snusnu/PriesterRP) und wird über `RPAddOns/addons/PriesterRP` als Git-Submodul eingebunden. Nach Aktualisierungen den Submodulzeiger des Sammelprojekts nachziehen.

## SchurkenRP und SchamanenRP

Beide Klassen erscheinen in der AddOn-Auswahl, wenn ihr AddOn geladen ist. Allgemein: Textchance, Ausgabe ein/aus, Sprache und Kanal; Ambient: Aktivierung, Kampf, Chance, Intervall und manueller Test; Klasse: volkstypische Textchance und MusicRP. Bei 0 % wird der vorgemerkte Ambient-Zustand zurückgesetzt. `GROUP` ist für beide nicht gültig und wird ausgeblendet bzw. gegen alte Menücallbacks abgefangen. Werte bleiben in `SchurkenRP_CharacterDB` bzw. `SchamanenRP_CharacterDB`. Cooldown bleibt über `/srp cooldown <Sekunden>` bzw. `/shrp cooldown <Sekunden>` einstellbar. Keine automatische Chat-Ausgabe. Beide AddOns sind optional; die GUI funktioniert auch ohne sie.

Test im Client: zwischen beiden AddOns wechseln, Einstellungen getrennt verändern, Textausgabe auf 0 % und wieder an, Ambient/MusicRP prüfen, `/reload`, Werte kontrollieren. Fehlende AddOns separat prüfen. Lua-Mocktests ersetzen keinen Client-Test.
