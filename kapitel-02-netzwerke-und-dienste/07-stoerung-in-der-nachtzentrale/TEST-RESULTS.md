# Testresultate – 02.07 v1.0-rc3

## Aktueller Repository-Stand

Paketversion v1.0-rc3, Laufzeitversion v1.0-rc1; sieben Illustrationen und
Kapiteleintrag sind vorhanden. Praktische Killercoda-Abnahme, Bilddarstellung
und Teilnehmerpilot stehen aus. Die folgenden Abschnitte sind die Historie
der jeweils genannten Paket- und Repository-Prüfungen. Ältere Angaben zu
fehlenden Bildern oder einer noch nicht erfolgten Integration gelten nur
für die damalige Revision. Vorhandene Testnachweise bleiben erhalten.

## Paketprüfung RC1 (historisch)

Datum: 19.12.2026. ChatGPT-Arbeitsumgebung, unprivilegiert (UID 1000), Linux, Python 3.13.5. Keine produktive Killercoda-VM.

## Tatsächlich durchgeführt

`./validate-package.sh`: 30 eindeutige Testfälle erfolgreich, keine Fehler, keine übersprungenen Tests.

| Testgruppe | Ergebnis | Aussage |
|---|---:|---|
| Paket und statische Prüfung | 7/7 | JSON, Referenzen, Bash-Syntax, Ausführbarkeit, eingebettete Python-Programme, Versionen, Hilfe-/Story- und Isolationsmuster |
| Konfigurationsparser | 9/9 | Gültige Werte, Kommentare/Leerzeichen, unzulässige, fehlende, doppelte und übergroße Eingaben |
| Reale lokale Lifecycle-/HTTP-Tests | 5/5 | Tatsächliche Prozesse, fehlgeschlagener Start und Betriebsmeldung, 502, gespeicherte vs. angewendete Konfiguration, Restart, Stop, Nachrichtenweiterleitung, ungültiger Restart und Schutz gegen fremde PID |
| CHECK-Logik mit kontrollierten Rückgaben | 9/9 | Positive/wiederholte Prüfung und gezielte negative Zustände |

Die Lifecycle-Tests verwenden die aus setup.sh extrahierte Dienstimplementierung sowie die originale HTTP-Gegenstellenimplementierung. Ausschließlich feste Pfade, Ports, Zielname und Kontextprüfung sind auf temporäre Loopback-Tests angepasst; keine Veränderung von /etc/hosts, Host-DNS oder Host-Routing. Echte curl-Anfragen, Prozessidentität und pidfd-Signale wurden geprüft. Die CHECK-Logik wurde mit kontrollierten Rückgaben getestet und nicht als vollständiger Namespace-Live-Test gewertet.

Sichtprüfung: Teilnehmertexte, Befehle, Pfade, Zielports, Konfigurationsformat, Wartungsanleitung, Lösung, Zeitplanung, CHECK und Story konsistent. Die finale Nachricht erscheint nicht im vorangehenden Teilnehmertext. Keine Illustrationen enthalten.

## Nicht durchgeführt / offen

- `unshare -m true`: Operation not permitted. `ip netns list`: netlink Operation not permitted. Daher kein vollständiges privilegiertes Setup, keine echten gerouteten Tests oder Resolver-/Mount-Isolationsmessung in dieser Umgebung.
- dnsmasq und dig sind hier nicht verfügbar. Die unveränderte DNS-Basiskonfiguration von 02.06 wurde nicht erneut mit dnsmasq geparst oder live betrieben.
- `tests/live-check.sh --fresh-disposable-vm` nur auf Bash-Syntax geprüft. Der vollständige Live-Test prüft u. a. Prozessidentität über unterschiedliche ip-netns-exec-Mount-Kontexte, echte DNS-/NSS-Auflösung, Hostintegrität, negative/positive CHECKs, Wiederholung und erneutes Setup.
- Tatsächliche Killercoda-UI, Paketverfügbarkeit, Startbereitschaft, Reconnect, frischer Reset und reguläre Bearbeitungsdauer in FREE bleiben offen.
- Keine empirische Messung von Lernwirksamkeit oder Bearbeitungszeit.

**Status:** bildloser Release Candidate zur praktischen Nachkontrolle, keine Produktionsfreigabe. Keine Repository-Änderungen.

## Repository-Integration am 19.12.2026

Auf Benutzerauftrag als neues Szenario 02.07 eingebunden.
Kapitelstruktur sowie Repository- und Kapitelübersicht wurden ergänzt.
Die vorhandenen Workshops und ihre uncommitteten Änderungen bleiben
unangetastet.

Das Intro wurde an den gemeinsamen Repository-Standard angepasst:
Auftrag und Lernziele besitzen eigene Überschriften, der Abschlusstext
ist vereinheitlicht. Notwendige Teilnehmer- und Sicherheitshinweise stehen
nun beim ersten Schritt. Lernziele, Zeitbudget und technische Abläufe
bleiben unverändert.

Erneut durchgeführt:

- Paketvalidator mit 30/30 erfolgreichen Tests, ohne übersprungene Tests.
  Darunter echte lokale Prozess-/HTTP-Tests für Startfehler, Weiterleitung,
  Reparatur, Neustart und das Nicht-Signalisieren eines fremden Prozesses.
- Alle Kapitel- und Szenarioreferenzen geprüft.
- Leitung-Zwei-Dienstcode bytegleich zu 02.06 bestätigt.
- Bash-Syntax einschließlich `tests/live-check.sh` sowie eingebettete
  Python-Programme durch den Paketvalidator geprüft.
- `git diff --check` für den Änderungsumfang.
- Didaktische Sichtprüfung: Diagnose und geführte Reparatur des Prüfdienstes
  bereiten die eigenständige Reparatur der Nachtzentrale vor. Vorhersage,
  Selbst-Erklärung und zustandsbasierter CHECK bleiben erhalten.
- Primärquelle erneut geprüft: pidfd referenziert einen bestimmten Prozess
  stabil und vermeidet das Signalisieren eines anderen Prozesses nach
  PID-Wiederverwendung:
  https://man7.org/linux/man-pages/man2/pidfd_send_signal.2.html
  Killercoda-Struktur, Ubuntu-Backend und Startskriptzuordnung entsprechen
  dem bereits geprüften offiziellen Muster: https://killercoda.com/creators

Das vollständige Setup und der privilegierte Live-Test wurden nicht auf
dem Entwicklungsrechner ausgeführt. Tatsächliche Namespace-/Mount-Isolation,
DNS-/NSS-Auflösung im Lab, geroutete Kommunikation, Plattformstart,
Reconnect und Bearbeitungszeit bleiben praktisch zu prüfen.
Illustrationen sind noch nicht enthalten.

## Repository-Integration RC3 am 20.12.2026

Das Archiv
`kapitel-02-workshop-0207-stoerung-in-der-nachtzentrale-v1.0-rc3.zip`
wurde in das bereits gelistete Szenario integriert. Es enthält die
HTTP-Darstellungskorrektur aus RC2 und sieben WEBP-Dateien aus RC3.
Bilddateien und Testsuite wurden bytegleich übernommen.

Schritt 3 und Challenge nennen Adresse, Port und Ressource getrennt als
Code und verlangen die HTTP-Prüfung mit curl im Teilnehmerterminal.
Damit erscheinen die Loopback-Ziele nicht mehr als Browser-Links.
Die drei Lehrgrafiken unterstützen den Vergleich von Erreichbarkeit,
Namensauflösung, Dienstzustand und tatsächlicher Anwendungsantwort.
Keine Pflichtinformation steht ausschließlich in Bildern.

Der gemeinsame Intro-Aufbau, die Teilnehmer- und Sicherheitshinweise in
Schritt 1 sowie die bisherige Integrationshistorie bleiben erhalten.
Das Intro-Bild steht direkt unter dem Titel. Lernziele, gestufte Hilfen,
Konfigurationszyklus, selbstständige Challenge und Zeitbudget bleiben
unverändert. Veraltete RC2- beziehungsweise „bildlos“-Angaben in Lösung,
Trainerleitfaden und Testplan wurden auf den RC3-Paketstand gebracht.
Die Kapitelübersicht nennt nun v1.0-rc3 mit Illustrationen.

Erneut durchgeführt:

- `./validate-package.sh`: **32/32 Tests bestanden**, keine Fehler und
  keine übersprungenen Tests. Davon 9 Pakettests, 9 Parsertests,
  5 reale lokale Lifecycle-/HTTP-Tests und 9 CHECK-Tests mit kontrollierten
  Rückgaben. Enthalten sind die neuen Bild- und HTTP-Link-Regressionstests.
- Alle sieben WEBP-Dateien mit `ffmpeg` vollständig und fehlerfrei
  dekodiert. Mit `ffprobe` Abmessungen von 1671 beziehungsweise
  1672 × 941 Pixel bestätigt.
- Die drei technischen Grafiken visuell mit den Aufgaben und Sollwerten
  verglichen. Sie unterstützen die bestehenden Diagnosehandlungen.
- 86 Kapitel- und Szenarioreferenzen geprüft.
- `setup.sh`, `foreground.sh`, `verify.sh`, `index.json`,
  `validate-package.sh` und `tests/live-check.sh` gegenüber dem
  integrierten RC1 bytegleich bestätigt. Die Archivskripte unterscheiden
  sich nur durch zusätzliche abschließende Leerzeilen. Runtime-Code,
  CHECK und Versionsmarker bleiben unverändert auf RC1.
- Offizielle Killercoda-Dokumentation erneut geprüft:
  https://killercoda.com/creators, Abschnitt „Display Images in Markdown“.
  Relative Bildpfade wie `./assets/image1.png` sind dokumentiert.

Das vollständige Setup und der privilegierte Live-Test wurden nicht auf
dem Entwicklungsrechner ausgeführt. Tatsächliche Namespace-/Mount-Isolation,
DNS-/NSS-Auflösung im Lab, geroutete Kommunikation, Plattformstart,
Reconnect, Reset, Bilddarstellung in Killercoda und Bearbeitungszeit
bleiben praktisch zu prüfen.

**Status:** illustrierter RC3 zur praktischen Nachkontrolle,
keine Produktionsfreigabe. Fremde lokale Änderungen bleiben unberührt.
