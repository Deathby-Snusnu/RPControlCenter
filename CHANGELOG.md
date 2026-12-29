# Changelog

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

## Historischer Quellstand: 0.3.3 (unveröffentlicht)

Einheitliche lokale Lade- und Statuspräfixe (RPAddOns #30), TOC-Version auch im Fenstertitel. Eine Login-Zeile mit /rpconfig; kein neuer Hilfebefehl. Clientsprachabhängige Login-Texte in DE/EN/FR, bestehende GUI-Texte unverändert. Keine Änderung der Einstellungen oder RP-Ausgabe. Live-Client-Abnahme offen.

## Historischer Quellstand: 0.3.2 (unveröffentlicht)

- SchurkenRP und SchamanenRP als optionale Abhängigkeiten und in der Auswahl integriert. Gemeinsame allgemeine, Ambient-, Rassen- und MusicRP-Einstellungen.
- Auswahl aus einer gemeinsamen AddOn-Liste; MusicRP anhand der vorhandenen kompatiblen Einstellungen statt einer mehrfachen Klassenliste.
- Ambient-Vormerkung beim Stummschalten zurücksetzen; ungültigen GROUP-Kanal für die neuen Klassen ausblenden und gegen alte Callbacks absichern.
- Versionsangabe in TOC, Titel und Quellkopf synchronisiert (vorher uneinheitlich 0.3.0/0.3.1). Vertrags- und Lua-Mocktests ergänzt. Keine Änderungen an Klassen-AddOns oder automatischem Chatversand; Client-Test offen.

## Historischer Quellstand: 0.3.0 (unveröffentlicht)

- PriesterRP zur AddOn-Auswahl, optionalen TOC-Abhängigkeit und Klassen-/Ambient-Steuerung aufgenommen. Reset der vorgemerkten Ambient-Timer bei deaktivierter Ausgabe. Integration zunächst über RPAddOns; Ingame-Test ausstehend.

- KriegerRP zur Auswahl der Klassen-AddOns und zu den optionalen TOC-Abhängigkeiten ergänzt. Die volkstypische Textchance ist auch für KriegerRP in der Klasse-Ansicht einstellbar.
- Die Ambient-Seite kann die KriegerRP-Automatik und ihre Intervalle neu konfigurieren. KriegerRP merkt Ambient-Texte nur vor und versendet sie erst bei einer bewusst ausgelösten RP-Aktion; der Timer startet keinen Chat-Versand.
- Beschriftungen und README für Magier und Krieger vereinheitlicht. Tests und Ingame-Validierung stehen noch aus.

- Die Oberfläche bietet Bereiche für allgemeine, Ambient- und
  klassenspezifische Einstellungen.
- MagierRP ist auswählbar; seine Wahrscheinlichkeit für volkstypische
  Zaubertexte kann in 10-Prozent-Schritten geändert werden.
- Unterstützte Ambient-Intervalle lassen sich auch im Fenster in
  30-Sekunden-Schritten anpassen.
- Ambient-Timer werden nach einer Intervalländerung neu gestartet.
- Die Kanalauswahl wird für MagierRP ausgeblendet, da das AddOn diese
  Einstellung nicht unterstützt.

## 0.1.0 (2026-10-20)

- Eigenständiges Ingame-Optionsfenster und `/rpconfig`/`/rpcc`.
- Anbindung der vorhandenen SavedVariables der fünf RP-AddOns.
- RPChatMod: Volkssprache, Gruppensprache, native Emotes und Sprachdiagnose.
- Textchance, Ausgabe/Textsprache/Kanal, Diagnose und Wiederherstellung der Textchance.
- Hilfe und Installations-/Testhinweise.

## 0.2.0

- Ambient-Einstellungen für unterstützte AddOns integriert: aktivieren,
  Kampf-Freigabe, Chance und manueller Test; das Intervall wird angezeigt.
- Details stehen in [AMBIENT.md](AMBIENT.md).
