# Testplan – 02.05 v1.0-rc1

## Lokal

./validate-package.sh prüft Paketstruktur, JSON, Bash-Syntax, Rechte, eingebetteten Python-Code, Markdown-Details und Bildmodus. unittest führt echte HTTP-Server- und curl-Loopback-Anfragen, kontrollierte Nachweis-Fixtures und Startprotokolltests mit temporären Pfaden/Stubs aus. Kein lokaler Loopback-Test ersetzt eine reale geroutete Verbindung.

## Reale FREE-Sitzung

Ausschließlich in frischer wegwerfbarer VM. Vor/nach Setup Host-Interfaces, Routen, Firewall und Forwarding vergleichen. Nur Lab-Ressourcen, zwei unprivilegierte Konten und der versionierte Lab-Status werden angelegt.

| Fall | Soll |
|---|---|
| Start | Background beendet sich, Foreground wartet begrenzt; telegrafist im lf0205-nacht-Namespace, kein Root-Prompt als Erfolgszustand |
| Konten und Rechte | Getrennte UIDs, kein Teilnehmer-sudo, Programm und Sitzungskennung root-eigen; Nachweis nur für xebico-svc schreibbar, Teilnehmer kann weder überschreiben noch entfernen |
| Netzwerk | Drei Namespaces/Interfaces wie 02.04, ausschließlich Lab-Gateway leitet weiter; Hin-/Rückroute, Ping zu .26 und tatsächliche Quelladresse .10 |
| Leitung Zwei | 127.0.0.1:4272, unveränderter Roh-TCP-Code, keine HTTP-Antwort |
| 4282 | Listener ausschließlich 10.26.2.26:4282, Dienstkonto xebico-svc |
| 4283 | Kein Listener, curl 7, keine HTTP-Antwort |
| Frischer CHECK | Kein gültiger Challenge-Nachweis, verständliches Feedback |
| GET /status | 200 mit erwartetem Text, keine Challenge-Freigabe |
| GET /archiv | 404; keine Freigabe |
| GET /probe | 405 mit Allow: POST |
| POST /probe mit -d ohne Header | 415 |
| POST /probe mit text/plain und TEST | 400, konkrete Fehlermeldung |
| POST /probe korrekt | 200, Trainingsbestätigung, CHECK weiterhin negativ |
| GET /auftrag | 200, aktueller Übermittlungsauftrag, CHECK weiterhin negativ |
| POST /meldung falsche Methode | 405 und Allow: POST, CHECK negativ |
| POST /meldung falscher Pfad | 404, CHECK negativ |
| POST /meldung ohne/falsche Daten | 400, CHECK negativ |
| POST /meldung falsches/fehlendes Content-Type bei nichtleerem Body | 415, CHECK negativ |
| Erfolgreiche Challenge | GET /auftrag und POST /meldung korrekt, HTTP 200 mit kompletter Morgan-Antwort, CHECK unmittelbar erfolgreich |
| Äquivalente Lösung | -d bzw. --data, optionale -X POST, lange Optionsnamen, ein abschließender Zeilenumbruch, gleichwertiger Content-Type |
| Reihenfolge | Beide erfolgreichen Fachhandlungen genügen unabhängig von ihrer Reihenfolge |
| Wiederholter CHECK | Gleicher Status ohne Änderung der Evidenz |
| Anfrage aus unpassendem Quellkontext | Kein Challenge-Nachweis aus anderer TCP-Quelladresse |
| Kein TTY-Lärm | Hintergrundlogs getrennt, Prompt nach jeder Anfrage intakt |
| Erneutes Setup | Gültige bestehende Umgebung und Nachweis bleiben erhalten |
| Neue Sitzung | Frischer Nachweis und neuer Sitzungsbezug, Startzustand reproduzierbar |
| Setup-Failure | Fehlerstatus, bounded wait, nur neu erzeugte Lab-Ressourcen entfernt |
| Reconnect | Teilnehmerkontext prüfen, kein Arbeiten im Root-/Host-Kontext; im Zweifel frische Sitzung |
| Darstellung | Markdown, Details, exec, CHECK und Finish in tatsächlicher Killercoda-Oberfläche |

Gezielte negative Rechteprüfung nur in der Wegwerf-VM durch die Kursleitung: als telegrafist Schreibbarkeit der Evidenz, ihres Verzeichnisses, der Sitzungskennung und des Anwendungscodes prüfen; keine fremden Daten verändern. Root kann intern den Besitzer und Modus prüfen. Keine externe Anfrage.

## Pilot und Freigabe

| Kürzel | Setup Min. | Pflichtbearbeitung Min. | Gesamt Min. | Höchste Hilfestufe | CHECK Fehlversuche | Selbst-Erklärung 0–2 | Abbruchgrund |
|---|---:|---:|---:|---|---:|---:|---|
| P01 | | | | | | | |

30 Minuten Planungsziel inklusive Setup und CHECK, 15 Minuten individuelle Reserve, 15 Minuten technischer Puffer. Tatsächliche Zeiten, typische Fehlvorstellungen und Hilfenutzung erfassen. Bei Überlastung zusätzliche Experimente/Texte kürzen, keine neuen Pflichtkonzepte. Erst nach fachlicher Stabilisierung Bilder planen und danach Darstellung prüfen. Keine Veröffentlichung oder praktische Freigabe allein aufgrund lokaler Tests.
