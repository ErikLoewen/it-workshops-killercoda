# Trainerleitfaden – 02.03

Stand 16.12.2026, v1.0-rc2. Konzept v0.2, Implementierungsentwurf.

Vorwissen: Linux-Dateien/Editor, 02.01 (ip address, IPv4, Loopback), 02.02 (Route, Gateway, ICMP). Keine neuen Pflichtbefehle in der Challenge. Kein sudo, nc, HTTP, Docker, systemd oder Socket-Programmierung voraussetzen.

| Phase | Min. |
|---|---:|
| Intro und Setup | 2 |
| Mentales Modell/Abruf | 5 |
| Listener | 4 |
| Prozess | 5 |
| Verbindung/UDP | 5 |
| Challenge | 6 |
| CHECK und Finish | 3 |
| Regulär | 30 |
| Individuelle Reserve | 15 |
| Technischer Puffer | 15 |
| FREE-Grenze | 60 |

| Beobachtbares Lernziel | Nachweis |
|---|---|
| IP und Port unterscheiden | Vorhersage und Auswertung Schritt 1/2 |
| Dienst und Prozess verbinden | Identifikation Archivdienst via PID Schritt 3 |
| TCP und UDP unterscheiden | Kontrast gleicher Portnummer Schritt 4 |
| Listener ermitteln | Zustände und Endpunkte mit ss Schritt 2 |
| LISTEN und ESTAB unterscheiden | Archivverbindung Schritt 4 |
| Unbekannten Dienst selbstständig dokumentieren | Challenge und CHECK, Reflexion |

Didaktik: Abruf (ip address, Ping); worked example (ss -ltn, ss -ltnp); Scaffolding/Fading (selbst tippen, Prozessnummer austauschen, selbstständige Zuordnung); Kontrast (TCP/UDP, LISTEN/ESTAB); Self-Explanation und Transfer zu späterer Dienstdiagnose. Keine gemessene Lernwirkung.

## Technische Architektur

Drei voneinander isolierte Netz-Namespaces lf0203-nacht, lf0203-dach, lf0203-hafen mit 02.02-Topologie. Dachrelais: 10.26.1.1/24 und 10.26.2.1/24, Forwarding nur dort. Nachtstation: dach0 10.26.1.10/24, default via 10.26.1.1, lo aktiv. Hafenrelais: 10.26.2.20 und .26/24, Rückroute zu 10.26.1.0/24 via 10.26.2.1. Kein externes Interface im Lab.

| Prozess | Endpunkt |
|---|---|
| archivdienst.py | TCP 10.26.1.10:4101 |
| stationsdienst.py | TCP 127.0.0.1:4102 und UDP 10.26.1.10:4101 |
| leitung-zwei.py | TCP 127.0.0.1:4272 |
| archiv-client.py | Hafenrelais 10.26.2.20, eine aufgebaute Verbindung zum Archiv |

Root bereitet in der Wegwerf-VM die Namespaces und root-eigenen Dienstskripte vor. Dienste und Client laufen als telegrafist, damit ss -p die Prozessinfos im Lab zeigen kann. Keine interaktive Kommunikation mit den Diensten; keine HTTP-Implementierung. Teilnehmer dürfen nur das Dokument bearbeiten. Bei abgebrochenem Setup werden nur neu angelegte Ressourcen entfernt. Gleiches Setup in derselben funktionsfähigen Sitzung erhält das Protokoll; frische Sitzung erzeugt die Vorlage. Teilnehmer-Shell bleibt im Namespace. Reconnect praktisch prüfen.

## Typische Missverständnisse

- Port = physische Buchse: logische Nummer erläutern.
- Eine IP = ein Dienst: mehrere Endpunkte betrachten.
- PID = Port: PID bezeichnet Prozess, Port den Kommunikationsendpunkt.
- Programmname python3 = Dienst: CMD und tatsächliche PID zuordnen.
- TCP/UDP identische Nummer = derselbe Dienst: getrennte Transportprotokolle.
- LISTEN = verbunden: ESTAB-Kontrast.
- ESTAB = Datenübertragung oder Identitätsnachweis: kein solcher Nachweis.
- 127.0.0.1 = fremde Station: an 02.01 erinnern, Bind-Erreichbarkeit erst 02.04.

CHECK prüft Zustand und Dokumentation; er erkennt keinen individuellen Lösungsweg. Selbst-Erklärung separat 0 (falsch/fehlend), 1 (passender Befund), 2 (Befund plus korrekter Schluss). Transferfrage: Ping erfolgreich, Webdienst nicht erreichbar; zuerst Listener/Port prüfen.

## Quellen

Projektdateien 00–10 und Projekt-README (gelesen), AGENTS.md, Repository-Skills und RC3 von 02.02 (im vorangegangenen Konzept geprüft). Offizielle Referenzen erneut abgefragt 16.12.2026: https://killercoda.com/creators ; https://github.com/killercoda/scenario-examples ; https://man7.org/linux/man-pages/man8/ss.8.html ; https://man7.org/linux/man-pages/man1/ps.1.html . Keine neue Backend-ID oder unbestätigte Markdown-Aktion. Kein Flag/Watcher. Keine Produktionsfreigabe.
