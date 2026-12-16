# Prüfbericht – v1.0-rc1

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
