# Testplan – 02.07 v1.0-rc3

## A. Unprivilegierte Paketprüfung

Aus dem Szenarioordner `./validate-package.sh`.

- JSON, index-Referenzen, Ubuntu-Backend, Setup/Foreground/Verify-Rechte.
- Bash-Syntax aller Skripte und Python-Syntax aller eingebetteten Programme.
- Keine HTTP-URLs außerhalb von Befehls-/Codeblöcken in Teilnehmertexten (kein Browser-Aufruf für Loopback).
- Sieben eindeutige relative WEBP-Bildreferenzen mit Alt-Text, Dateiformat und vollständiger Zuordnung prüfen.
- Keine Flags, keine asynchronen Watcher, keine zweite Terminalanforderung.
- Host-Isolationsmuster und sichere, feste Dienstnamen kontrollieren.
- Konfigurationsparser: falsche und gültige Varianten, Duplikate, Pflichtschlüssel, begrenzte Ziele.
- Reale HTTP-Tests mit temporären Loopback-Ports: tatsächlicher Startfehler, echter 502 durch nicht belegten Zielport, erfolgreicher Start, Listener/PID, Fehlerlog, Korrektur ohne Neustart, Wiederherstellung nach Restart, Nachricht durchgeleitet, Stop und Wiederanlauf.
- CHECK-Unit-Tests mit kontrollierten Rückgaben; diese sind kein Live-Nachweis.
- Die unprivilegierten Tests ersetzen für den Lifecycle-Test ausschließlich die festen Lab-Pfade, Ports, Zielnamen und Kontextprüfung durch temporäre lokale Testwerte; keine echten Resolver-/Namespace-Tests.

## B. Vollständiger Test in frischer Wegwerf-VM (geplant)

Nicht auf einer produktiven Maschine ausführen. Vor Start Host-Resolverdateien und Host-Routen erfassen. In separater frischer Killercoda-Test-VM entweder Teilnehmerpfad manuell testen oder aus dem Szenariowurzelverzeichnis `tests/live-check.sh --fresh-disposable-vm` (als root, nicht parallel zur Creator-Session) ausführen. Der Test lässt das Lab zum Prüfen zurück; VM anschließend verwerfen.

| Fall | Erwartung |
|---|---|
| Start | Setup ready, richtige Teilnehmer-Shell, DNS TCP/UDP und HTTP direkt erreichbar |
| Kontext | isolierte hosts/nsswitch/resolv, nicht schreibbar, keine sudo-Freigabe |
| Initialer Prüfdienst | tatsächlicher Startfehler, kein 4280-Listener, Log nennt ungültigen Port |
| Initiale Nachtzentrale | echter Prozess/4281, HTTP 502, Log nennt 4283 |
| CHECK vor Reparatur | nicht bestanden, diagnostischer Hinweis |
| Prüfdienst repariert | gültig, läuft, HTTP 200; CHECK weiterhin negativ |
| Challenge-Datei geändert, nicht angewendet | CHECK negativ, alter Laufzeitfehler |
| Challenge korrigiert und restarted | HTTP 200, exakter Status-/Nachrichtentext; CHECK 0 |
| Wiederholter CHECK | CHECK weiterhin 0, kein Reparatur-/Speichervorgang |
| Ungültige neue Konfiguration und restart | gültiger laufender Prozess wird nicht beendet |
| Alternativlösung | Kommentare, Leerzeichen, stop/start nach Validierung, beliebiger Editor |
| Reconnect / zweite Setup-Ausführung | Zustand bleibt im intakten Lab erhalten, keine Überschreibung; keine Root-Arbeit |
| Reset | frische VM stellt Ausgangsfehler reproduzierbar her |
| Hostintegrität | Host-Resolver-Hashes/Inodes/Routen vor und nach identisch |
| Plattform | Intro, Startbereitschaft, Skript-Exitcode, Details, CHECK, Finish, keine zusätzlichen Terminals |
| Bilder | Alle sieben WEBP-Dateien werden an den vorgesehenen Stellen dargestellt; technische Beschriftungen sind lesbar |
| Zeit | in tatsächlicher FREE-Sitzung inkl. Lesen, Bearbeiten, CHECK und Abruf messen |

Bei Setup-/Isolationfehlern keine sudo-Ausnahmen generieren: technische Ursache prüfen, neue Wegwerf-VM verwenden. Tests und Status in TEST-RESULTS.md getrennt nach echter Ausführung und geplantem Plattformtest erfassen.
