# Prüfbericht – v1.0-rc2

## Aktueller Repository-Stand

Paket- und Laufzeitversion v1.0-rc2; acht Illustrationen und Kapiteleintrag
sind vorhanden. Praktische Killercoda-Abnahme, Bilddarstellung und
Teilnehmerpilot stehen aus. Die folgenden Abschnitte sind die Historie
der jeweils genannten Paket- und Repository-Prüfungen. Ältere Angaben zu
fehlenden Bildern oder einer noch nicht erfolgten Integration gelten nur
für die damalige Revision. Vorhandene Testnachweise bleiben erhalten.

## RC2 – Angaben aus dem gelieferten Paket

- Acht bereitgestellte WebP-Dateien unverändert übernommen, vollständig dekodiert und visuell zugeordnet.
- Alle acht Referenzen mit relativen Pfaden `./assets/...`, deutschen Alt-Texten und eindeutigen Dateinamen geprüft. Die Abbildung des HTTP-GET-Aufbaus ist als gekürzte Darstellung erläutert.
- Paketvalidator und sämtliche 72/72 automatisierten Tests erneut bestanden. Die Lab-Logik ist bis auf die konsistente RC2-Versionskennung unverändert.
- Die tatsächliche Darstellung und der vollständige geroutete Praxistest in Killercoda FREE bleiben offen.

## Historischer Prüfbericht – v1.0-rc1

Datum: 16.12.2026. Bildloser Implementierungsentwurf, keine Produktionsfreigabe.

## Tatsächlich durchgeführt

Umgebung: Linux-Scratch-Executor, unprivilegiertes Konto agent (UID 1000), Bash 5.2.37, Python 3.12.16, curl 8.14.1.

Paketvalidator ./validate-package.sh: **72/72 automatisierte Tests bestanden**, keine übersprungenen Tests.

| Testgruppe | Erfolgreich | Umfang |
|---|---:|---|
| test_http.py | 33 | Echte Python-HTTP-Anwendung und curl-/Socket-Anfragen, flüchtige Loopback-Ports; kompletter Lernpfad |
| test_verify.py | 16 | Auswertung der tatsächlich eingebetteten CHECK-Logik mit kontrollierten Fixtures |
| test_startup.py | 10 | Foreground/Background-Trennung, Bereitschaftsstatus, Fehler, Timeout, versionierter Stub-Start und Fehlergrenzen |
| test_package.py | 13 | Statische Paketprüfung und negative Referenz-, Bild-, Rechte- und Dateitests |
| Gesamt | 72 | Alle erfolgreich |

Getestet wurden unter anderem: HTTP 200, 400, 404, 405 und 415, Allow-Header, Content-Type und Body, Größenbegrenzung (413), falsche Quelladresse, fehlende/mehrdeutige Request-Daten, TCP-Verbindungsfehler an unbesetztem Port, Training ohne Challenge-Freigabe, vollständige Challenge, alternative gültige curl-Anfragen, Reihenfolgeunabhängigkeit, monotone Erfolgsnachweise, parallele Anfragen/atomare Statusdateien und Fehler beim Schreiben der Evidenz (kein Erfolg bei Speicherfehler). Die echten Tests starteten den exakt in setup.sh eingebetteten HTTP-Code. Für die Loopback-Tests wurde die Prüfer-Quelladresse ausdrücklich an den lokalen Testkontext angepasst; weitere Fixtures prüfen die echte konfigurierte Quelladresse 10.26.1.10.

Weitere tatsächlich durchgeführte Prüfungen:

- Bash-Syntax, eingebetteter Python-Code, JSON und Referenzen, Skriptrechte, aufklappbare Hilfen sowie bildloser Modus mit assets/.gitkeep.
- Bytevergleich des eingebetteten Leitung-Zwei-Programmcodes mit 02.04 RC5: identisch.
- Teilnehmerstart in kontrollierten temporären Tests mit einem Stub für ip netns exec; kein echter Namespace-Wechsel behauptet.
- Nicht-root-Aufruf von Setup sowie Verify ohne vorbereiteten Lab-Status wurden abgelehnt.
- Direkte Netlink-Probe (ip address) und erneut in temporärem User-/Netzwerk-Namespace: Cannot open netlink socket: Operation not permitted. Die lokale Umgebung besitzt kein sudo. Vollständiges Setup, tatsächliche Konto-/Besitzprüfung und geroutete Kommunikation nicht ausgeführt.
- Redaktionelle Prüfung: keine Bildreferenzen, keine weiteren Terminal-Tabs, keine neuen Pflichtkonzepte erst in der Challenge. Keine Repository-Dateien geändert.

## Verbleibende Prüfungen

- Tatsächlicher Killercoda-FREE-Start einschließlich Namespace-Erstellung, Rechteprüfung des Dienstkontos und erwarteter Teilnehmerkontext.
- Reale geroutete Anfrage von 10.26.1.10 nach 10.26.2.26:4282, Rückroute, Kontrollport 4283, Listener/Befund von Leitung Zwei.
- Tatsächlicher CHECK in Killercoda einschließlich Rechte, wiederholter Prüfung, Reconnect, Reset und Setup-Failure.
- Darstellungsprüfung sämtlicher Teilnehmertexte, aufklappbarer Hilfen und Terminalaktionen.
- Reguläre Bearbeitungszeit von ca. 30 Minuten und Anfängerpilot; weder Zeit noch Lernwirkung gemessen.
- Illustrationen erst nach fachlicher Stabilisierung planen und einbinden.

Die automatisierten HTTP-Loopback-Tests demonstrieren die reale Anwendungskommunikation, aber keinen gerouteten Killercoda-Praxistest. Die praktische Freigabe steht aus.

## Repository-Integration am 16.12.2026

Auf Benutzerauftrag als neues Szenario 02.05 eingebunden.
Kapitelstruktur sowie Repository- und Kapitelübersicht wurden ergänzt.
Die vorhandenen Szenarien bleiben unverändert.

Erneut durchgeführt:

- Paketvalidator mit 72/72 erfolgreichen Tests, ohne übersprungene Tests.
  Dazu gehören echte HTTP-/curl-Loopback-Anfragen, Nachweis-Fixtures,
  Startprotokolltests und negative Paketprüfungen.
- Alle Kapitel- und Szenarioreferenzen im Repository geprüft.
- Eingebetteten Leitung-Zwei-Dienstcode bytegleich zu 02.04 RC5 bestätigt.
- `git diff --check`.
- Didaktische Sichtprüfung: Anschluss an das Finish von 02.04, Abruf,
  Vorhersage, angeleitete Fehlerdiagnose und eigene Erklärungen vorhanden.
  Die Challenge verwendet zuvor geübte GET-/POST-, Header- und Body-Konzepte.
- Primärquelle erneut geprüft: Die curl-Dokumentation bestätigt POST
  mit `-d` beziehungsweise `--data` und den Request-Body:
  https://everything.curl.dev/http/post/simple.html
  Killercoda-Struktur, Ubuntu-Backend und Startskriptzuordnung entsprechen
  dem in dieser Integrationsserie geprüften offiziellen Muster:
  https://killercoda.com/creators

Das vollständige Setup wurde auf dem Entwicklungsrechner nicht ausgeführt.
Praktische Killercoda-Abnahme einschließlich Namespace-/Kontorechten,
gerouteter Kommunikation, Reconnect und Zeitmessung sowie Illustrationen
bleiben offen.

## Repository-Aktualisierung auf RC2 am 16.12.2026

Acht Illustrationen und zugehörige Teilnehmertexte übernommen,
Versionskennungen und Kapitelübersicht aktualisiert. Bestehende
Integrationsnotizen bleiben erhalten. Lernziele, Aufgabenprogression und
Lab-Logik bleiben bis auf die Versionskennung unverändert.

Erneut bestanden: Paketvalidator mit 72/72 Tests, acht vollständige
Bildreferenzen einschließlich Alt-Text und WebP-Header-/Längenprüfung sowie
`git diff --check`. Alle acht Bilder wurden mit `ffmpeg` erfolgreich
dekodiert. Keine erneute visuelle Inhaltsprüfung durchgeführt.

Die Bildpfade entsprechen dem bereits anhand der offiziellen Dokumentation
geprüften Muster: https://killercoda.com/creators
Keine neue Webrecherche. Vollständiges Setup auf dem Entwicklungsrechner
nicht ausgeführt; Bilddarstellung und praktische Killercoda-Abnahme bleiben
offen.
