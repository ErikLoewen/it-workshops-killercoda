# Testplan – 02.04 v1.0-rc5

## Lokal

./validate-package.sh: JSON, Bash-Syntax, Rechte, Dateireferenzen, Markdown, WebP-Pfad-/Vollständigkeitslogik. Automatisierte Tests prüfen den exakt eingebetteten Verifier mit kontrollierten Fixtures, Grenzen des Helfer-Argumentparsers und echte Python-HTTP-Prozesse auf flüchtigen Loopback-Ports. Die Loopback-Tests sind kein Test des gerouteten Übungsnetzes. Die sudo-Konfigurationssyntax muss mit echtem visudo auf der VM validiert werden. Setup ist für den lokalen unprivilegierten Kontext ungeeignet.

## Reale FREE-Sitzung

Nur in wegwerfbarer VM, nie auf produktivem Rechner. Vor/nach Setup Plattforminterfaces, Host-Routen, Firewall und Forwarding vergleichen. Nur Lab-Netzwerkzustand darf geändert werden; die gezielte Konto-/sudo-Regel ist die explizite Ausnahme bei der Vorbereitung. Kein externer Zugriff durch Teilnehmer.

| Fall | Soll |
|---|---|
| Background/Foreground | Setup läuft verborgen; Vordergrund wartet auf atomaren RC5-Bereitschaftsstatus; kein Root-Prompt als Erfolgszustand, Startmeldungen und Fehlerstatus prüfen |
| Frischer Start | Drei getrennte Namespaces mit bekannten Interfaces/Adressen, Konto telegrafist, Bereit-Meldung; keinerlei HTTP-Listener 4280/4281 |
| Bestehender Empfangsdienst | 127.0.0.1:4272, Prozess leitung-zwei.py, keine dauerhafte Verbindung; kein HTTP |
| Reale Hin-/Rückroute | Ping Nachtstation zum Hafenrelais und umgekehrt erfolgreich; Quelle des Hafen-Clients 10.26.2.20 |
| Relay-Helfer als Teilnehmer | hafen-curl fragt wirklich aus lf0204-hafen an; bei laufendem Server Peer-Adresse in Python-Serverlog 10.26.2.20 |
| Sudo-Policy | visudo -c erfolgreich; sudo -l -U telegrafist nur vorgesehene Helper-Kommandos, kein Root-Shell-/ip-Zugriff; falsche Ports/URL/Optionen/Extraargumente auch bei direktem sudo-Helper-Aufruf abgelehnt |
| Anfangs-CHECK | Kein Listener auf 4281; diagnostisches Feedback |
| Bindung 127.0.0.1:4280 | lokaler Loopback positiv, lokale Netzwerkadresse negativ, Hafenrelais negativ |
| Bindung 0.0.0.0:4280 | alle drei Anfragen positiv |
| Bindung 10.26.1.10:4280 | Loopback negativ, lokale Netzwerkadresse und Hafenrelais positiv |
| Hintergrundjob | Startmeldung nur in Logdatei, ss -ltnp, jobs, kill %+ beim eigenen aktuellen Job, Port danach frei; erneuter Start unmittelbar oder nach kurzem Warten möglich |
| Challenge falsche Bindung 127.0.0.1:4281 | CHECK verweigert, Bind-Adresse diagnostiziert |
| Challenge Wildcard 0.0.0.0:4281 | beide Netzwerk-Anfragen möglich; CHECK verweigert wegen zu breiter Bindung |
| Challenge richtige Bindung, falsches Verzeichnis | HTTP 200 mit falschem Inhalt; CHECK verweigert |
| Challenge falsche Ressource | HTTP 404, CHECK verweigert; nicht als TCP-Fehler deuten |
| Zusätzlicher Listener auf Loopback/IPv6 auf 4281 | CHECK verweigert |
| Richtige Challenge-Lösung | 10.26.1.10:4281, zwei echte Antworten mit erwarteter Datei, Loopback curl 7, CHECK erfolgreich |
| Alternative valide Lösung | absoluter Pfad statt relativer Pfad, gleichwertiger Dienst, erwarteter Endzustand wird akzeptiert |
| Wiederholter CHECK | gleicher Status, Listener und Datei unverändert; Server-Anfrageprotokoll darf wachsen |
| Dienst beendet | CHECK verweigert unmittelbar nach Beendigung |
| Technischer Client-Ausfall | eigener verständlicher Fehler; nie als Erfolg gewertet |
| Aufruf als Nicht-root außerhalb Lab-Namespace | expliziter technischer Fehler |
| Wiederholtes Setup | bestehende Jobs bleiben erhalten; bei intaktem Netz kein erneutes Anlegen |
| Neuer Start/Reset | frische VM, keine geerbten Jobs, beide Ports frei und ursprüngliche Dateien/Listener vorhanden |
| Setup-Failure | verständlicher Abbruch, keine fremden Ressourcen überschrieben; nur neu erstellte Lab-Ressourcen bereinigt |
| Terminal-Neuöffnung/Reconnect | Teilnehmerkontext bleibt erhalten oder kontrolliert wiederherstellen; kein versehentlicher Start in Host-Namespace. Eigene HTTP-Jobs bei Verlust wieder starten |
| Darstellungsprüfung | Markdown, alle acht WebP-Illustrationen (inklusive Selbstkontrolle), exec, Details, jobs/kill, CHECK, Finish, schmale Ansicht |

Für einen gezielten Sudo-Negativtest nur in der entbehrlichen VM als Teilnehmer: sudo -n -l -- /var/lib/labforge-0204/relay-curl http://10.26.1.10:9999/status.txt muss verweigert werden. Ebenso sudo -n -l -- /bin/bash. Keine fremden Netzwerkziele anfragen.

Im produktiven Lab keine Verkehrsport-Links: Die Anwendung bleibt im isolierten Lab-Netz. Positiv-/Negativtests dürfen nur kontrollierte Lab-Dienste betreffen. Der Werkzeugsatz und Namespace-Support des realen Backends muss getestet werden.

## Zeit und Pilot

| Kürzel | Setup min | Pflichtbearbeitung min | Gesamt min | Höchste Hilfestufe | CHECK Fehlversuche | Selbst-Erklärung 0–2 | Abbruchgrund |
|---|---|---|---|---|---|---|---|
| P01 | | | | | | | |

30 Minuten Planungsziel, 15 Minuten individuelle Reserve, 15 Minuten technischer Puffer. Sitzung einschließlich Laden/Lesen messen. Bei Überlastung zuerst Wiederholungen und Texte reduzieren. Tatsächliche FREE-Sitzung, Anfängerpilot und spätere Sichtprüfung der Illustrationen vor Freigabe dokumentieren.
