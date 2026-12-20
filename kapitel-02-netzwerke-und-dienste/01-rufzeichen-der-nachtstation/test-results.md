# Testergebnisse – 02.01 v1.0-rc3

## Aktueller Repository-Stand

Paketversion v1.0-rc3, Laufzeitversion v1.0-rc2; sieben Illustrationen und
Kapiteleintrag sind vorhanden. Praktische Killercoda-Abnahme, Bilddarstellung
und Teilnehmerpilot stehen aus. Die folgenden Testergebnisse und
Einschränkungen bleiben als Nachweise der jeweils genannten Revision erhalten;
sie sind keine neu ausgeführten Tests der redaktionellen Vereinheitlichung.

## Bildintegration rc3

Sieben vom Autor bereitgestellte WebP-Bilder unverändert übernommen. Alle Dateien erfolgreich mit Pillow geöffnet/verifiziert; Seitenverhältnis ungefähr 16:9. Relative Bildreferenzen, eindeutige Dateinamen, nichtleere Alt-Texte und 41 Verify-Tests erneut mit `validate-package.sh` geprüft. Setup, Verify, Challenge und Testcode sind gegenüber rc2 unverändert. Die 21 lokalen Integrationstests unten sind die dokumentierten Ergebnisse aus rc2, nicht erneut ausgeführt. Tatsächliche Bilddarstellung in Killercoda und reale FREE-Sitzung bleiben offen.

## Übernommene lokale Testergebnisse aus rc2

**Datum:** 15.12.2026 | **Testumgebung:** lokaler Debian-13-Container, Bash, Python 3, iproute2, reale lokale Interfaces, keine echte Killercoda-VM. Die Linux-Integrationstests nutzten ein temporär erstelltes Teilnehmerkonto und eine echte interaktive PTY-Shell. Das Testkonto und die Setup-Statusdateien wurden anschließend entfernt.

## Ergebnisübersicht

| Prüfung | Ergebnis |
|---|---|
| JSON, Dateireferenzen, Schrittfolge, CHECK-Referenz, Markdown-Grundstruktur | bestanden |
| Bash-Syntax der drei Skripte und ausführbare Rechte | bestanden |
| Tests des exakten Python-Codes in verify.sh | 41/41 bestanden |
| Lokale Setup-/Shell-/Datei-/CHECK-Integration | 21/21 bestanden |
| Terminal-Clear vor Begrüßung und Prompt (PTY) | bestanden |
| Alle drei Arbeitsdateien ASCII, auch bei C-Locale; eigene CHECK-Ausgaben ASCII | bestanden |
| Alternative Interface-IP-Paare und mehrere IPv4 pro Interface | bestanden im Fixture-Test |
| Reale Interface-Zuordnung und wiederholter CHECK | bestanden im lokalen Linux-Container |
| Frischer lokaler Neuaufbau | bestanden (kein Plattformreset) |
| Tatsächliches Nano im Teilnehmerterminal | nicht geprüft |
| Bedingte Paketinstallation | nicht geprüft |
| Erfolgreiche Hostname-Umstellung im kompletten Setup | nicht geprüft; Fallback geprüft |
| Killercoda FREE, Markdown-/CHECK-/Finish-Verhalten im Browser | offen |
| Realistische Bearbeitungszeit und Teilnehmerpilot | offen |

## Änderungen und erneute Prüfung in rc2

Der Teilnehmerstart leert das Terminal innerhalb der interaktiven Shell. Alle vom Workshop erzeugten Arbeitsdateien und eigenen Setup-/CHECK-Meldungen verwenden ASCII. Eine bestimmte UTF-8-Locale wird nicht verlangt. Die Teilnehmertexte im Browser bleiben reguläres Deutsch. Alle 41 Verify-Tests und 21 Integrationstests wurden für rc2 erneut ausgeführt und bestanden. Die tatsächliche Browserdarstellung sowie das Scrollback-Verhalten sind noch in Killercoda zu prüfen.

## Beobachtete Einschränkungen

1. Nano war im lokalen Testcontainer nicht installiert. Nur für die lokale Setup-Werkzeugprüfung wurde ein temporärer Pfad auf den vorhandenen Editor vi als `nano` bereitgestellt. Die tatsächlichen Dateibearbeitungen wurden als Teilnehmer über Shell-Umleitung getestet, nicht als Nano-Bedienung. Das ausgelieferte Setup enthält keinen Shim und installiert Nano nur bei Bedarf. Der Paketinstallationspfad wurde nicht ausgeführt.
2. Die Änderung des Hostnamens war im Testcontainer nicht erlaubt. Das unveränderte Setup meldete den vorgesehenen Fallback, und der CHECK akzeptierte den tatsächlichen Plattform-Hostname. Der erfolgreiche Normalpfad mit `nachtstation` muss in Killercoda praktisch geprüft werden.
3. Die lokale Testumgebung verfügte über genau eine geeignete zusätzliche IPv4-Schnittstelle. Mehrere Schnittstellen und mehrere Adressen wurden deshalb über kontrollierte Fixtures geprüft. Die Netzwerkdaten des Live-Tests wurden direkt vom lokalen Kernel gelesen.
4. Lokale Setup-/Shell-Runden lagen in diesem Test unter einer Sekunde ohne Paketinstallation. Das ist keine Messung der Killercoda-Bootzeit oder der regulären 30-minütigen Bearbeitungszeit.
5. Die erste Testserie deckte einen Fehler bei einem Verzeichnis anstelle einer Registerdatei auf. Die Dateitypprüfung wurde vor das Öffnen des Python-Streams verlegt. Anschließend bestanden alle 41 Tests und die lokale Integration.

## Reproduzierbare Nachweise

- `tests/test_verify.py`: Testcode für den exakt eingebetteten Verifier.
- `tests/integration-local.py`: optionaler Root-Test, nur in einer entbehrlichen VM bzw. einem geeigneten Container, mit explizitem `--disposable`.
- `tests/static-test.log`: endgültiges automatisiertes Testprotokoll.
- `tests/live-test.log`: endgültiges lokales Integrationsprotokoll.

## Abnahme auf Killercoda (auszufüllen)

| Prüfkriterium | Ergebnis / Bemerkung |
|---|---|
| FREE-Konto / Backend / Browser / Datum | offen |
| Setup, Clear, ASCII-Ausgaben, echte Nano-Bedienung, Hostname, Prompt | offen |
| Alle Teilnehmer-Schritte und Dropdown-Hilfen | offen |
| CHECK negativ, positiv, wiederholt | offen |
| Finish nach CHECK / Xebico-Meldung | offen |
| Neue Sitzung / Reset | offen |
| Bearbeitungszeit inklusive Setup | offen |
| Praktische Nachkontrolle durch Erik | offen |
| Illustrationen | eingebunden; Browserprüfung offen |
| OpenCode-Integration | im Repository eingebunden; praktische Abnahme weiterhin offen |

Keine empirische Lernwirksamkeit behauptet; keine Produktionsfreigabe. Keine Repository-Dateien geändert.
