# Testresultate – 02.08 v1.0-rc2

## Aktueller Repository-Stand

Paketversion v1.0-rc2, Laufzeitversion v1.0-rc1; neun Illustrationen und
Kapiteleintrag sind vorhanden. Praktische Killercoda-Abnahme, Bilddarstellung
und Teilnehmerpilot stehen aus. Die folgenden Abschnitte sind die Historie
der jeweils genannten Paket- und Repository-Prüfungen. Ältere Angaben zu
fehlenden Bildern oder einer noch nicht erfolgten Integration gelten nur
für die damalige Revision. Vorhandene Testnachweise bleiben erhalten.

## Paketprüfung RC1 (historisch)

Datum: 19.12.2026. ChatGPT-Arbeitsumgebung, unprivilegiert (UID 1000), Linux, Python 3.12.16.

## Tatsächlich ausgeführt

./validate-package.sh: **47/47 Tests bestanden**, keine Fehler und keine übersprungenen Tests.

| Testgruppe | Erfolgreich | Umfang |
|---|---:|---|
| Paket und statische Prüfung | 11/11 | JSON, Referenzen, Bash-Syntax, Ausführbarkeit, eingebettete Python-Programme, Version, Hint- und Spoilerschutz, erwarteter Finaldatensatz |
| Konfigurationsparser | 9/9 | Gültige/falsche Werte, Kommentare, fehlende/doppelte/überlange Eingaben, erlaubte Endpunkte |
| Lokaler Lifecycle und HTTP | 7/7 | Echte Prozesse und HTTP-Weiterleitung, kombinierte drei Fehler mit explizitem Resolver-Testseam, falscher Port, Anwendung der Konfiguration, PID-Schutz, dynamischer TCP-Peer |
| CHECK-Logik | 20/20 | Positive und wiederholte Prüfläufe, Teilzustände, DNS/NSS, beide Dienste, Route, Peer/Antwort, alternative Hosts-Lösungen, kein Spoiler |
| Summe | 47/47 | Alle lokalen Tests erfolgreich |

Lifecycle-Tests nutzen die aus setup.sh extrahierten echten Dienst- und Serverprogramme. Nur Lab-Pfade, Ports, Kontext und für den kombinierten Test die Adressauflösung werden durch temporäre Loopback-Fixtures ersetzt. Der Peer-Test setzt einen zweiten tatsächlichen Loopback-Quellanschluss und einen widersprechenden Header: Der Server gibt den realen TCP-Peer aus, nicht den Header. Der CHECK-Test verwendet kontrollierte Rückgaben; er ist kein vollständiger privilegierter Live-Test.

Lokales Testprotokoll: tests/local-test.log. Sichtprüfung: Lernziele, bekannte Syntax, Fehlerzustände, Pfade, Sollwerte, gestufte Hinweise, Musterlösung, Zeitbudget, CHECK und Finale konsistent; die Interpretation des Datensatzes befindet sich in einem erst nach Abruf zu öffnenden Dropdown.

## Nicht ausgeführt / offen

- Privilegierter vollständiger Namespace-/Mount-Test nicht möglich: unshare -m true meldet Operation not permitted; ip netns list meldet netlink Operation not permitted. Kein echtes privilegiertes Setup ausgeführt.
- DNS-Port 53, dnsmasq, tatsächliche geroutete DNS-/NSS-Auflösung, Hostintegrität, echter Kontextwechsel und Wiederanlauf in Killercoda bleiben im VM-Live-Test zu prüfen.
- tests/live-check.sh --fresh-disposable-vm ist paketiert und Bash-syntaktisch geprüft, aber nicht ausgeführt.
- Reale FREE-Sitzung, Darstellungen, Reconnect, frischer Start und Bearbeitungszeit noch nicht gemessen. Keine empirische Messung der Lernwirksamkeit.
- Illustrationen sind getrennt geplant, noch nicht generiert oder integriert.

Status: **bildloser RC1 zur praktischen Nachkontrolle**, keine Produktionsfreigabe. Keine Änderungen am Repository.

## Repository-Integration am 19.12.2026

Auf Benutzerauftrag als neues Szenario 02.08 und Finale in die Kapitelstruktur
eingebunden. Damit sind alle acht Szenarien von Kapitel 02 als Release
Candidates gelistet. Repository- und Kapitelübersicht wurden ergänzt;
bestehende Workshops und fremde uncommittete Änderungen bleiben unangetastet.

Das Intro entspricht nun dem gemeinsamen Standard mit eigener
Lernzielüberschrift und einheitlichem Abschlusstext. Technische
Startbedingungen und Sicherheitsregeln stehen bei der ersten Aufgabe.
Überzählige Leerzeilen am Ende der drei Laufzeitskripte wurden entfernt.
Lernziele, Zeitbudget und technische Funktion bleiben unverändert.

Erneut durchgeführt:

- Paketvalidator mit 47/47 erfolgreichen Tests ohne übersprungene Tests.
  Darunter reale lokale Prozesse und HTTP-Weiterleitung, die kombinierte
  Dreifachstörung mit kontrollierter Resolver-Fixture, PID-Schutz,
  Reparatur ohne beziehungsweise mit Neustart und tatsächlicher TCP-Peer
  unabhängig von einem widersprechenden HTTP-Header.
- Alle Kapitel- und Szenarioreferenzen geprüft.
- Leitung-Zwei-Dienstcode bytegleich zu 02.07 bestätigt.
- Bash-Syntax einschließlich Live-Test und eingebettete Python-Quellen
  durch den Paketvalidator geprüft.
- Didaktische Sichtprüfung: Die Abschlussmission kombiniert bekannte
  DNS-/NSS-, Dienst- und Konfigurationsdiagnose. Keine neuen Pflichtbefehle,
  gestufte Hilfen, eigene Begründungen und technischer Gesamtcheck vorhanden.
  Die finale Interpretation bleibt bis zum Abruf aufklappbar verborgen.
- Primärquelle erneut geprüft: Eine verbundene Stream-Socket-Gegenstelle
  besitzt eine beobachtbare Peer-Adresse. Diese ist ein Kommunikationsendpunkt,
  keine Identitäts- oder Herkunftsbestätigung:
  https://man7.org/linux/man-pages/man2/getpeername.2.html
  Killercoda-Struktur und Startskriptzuordnung entsprechen dem bereits
  geprüften offiziellen Muster: https://killercoda.com/creators

Das vollständige Setup und der privilegierte Live-Test wurden nicht
auf dem Entwicklungsrechner ausgeführt. Tatsächliche Namespace-/Mount-
Isolation, geroutete DNS-/NSS-/HTTP-Kommunikation, Plattformstart, Reconnect,
Reset und Bearbeitungszeit bleiben praktisch zu prüfen.
Illustrationen sind noch nicht enthalten.

## Repository-Integration RC2 am 19.12.2026

Das Archiv `kapitel-02-workshop-0208-die-nachtleitung-v1.0-rc2.zip`
ergänzt neun WEBP-Illustrationen und die zugehörigen Bildtests.
Alle Bilddateien und die aktualisierte Testsuite wurden bytegleich
übernommen. Die Kapitelübersicht nennt nun v1.0-rc2 mit Illustrationen.

Der gemeinsame Intro-Aufbau, die Sicherheitshinweise in Schritt 1 und
die bisherige Integrationshistorie bleiben erhalten. Das Intro-Bild steht
direkt unter dem Titel. Die drei technischen Grafiken unterstützen den
Vergleich von Netzwerkweg, DNS-/Systemauflösung und Dienstfunktion.
Keine Pflichtinformation steht ausschließlich in Bildern. Die fünf
Finalbilder bleiben vollständig im erst nach dem Abruf zu öffnenden
Dropdown. Lernziele, Hilfestufen und Zeitbudget bleiben unverändert.

Erneut durchgeführt:

- `./validate-package.sh`: **47/47 Tests bestanden**, keine Fehler und
  keine übersprungenen Tests. Das aktuelle Protokoll liegt unter
  `tests/local-test.log`.
- Alle neun WEBP-Dateien mit `ffmpeg` vollständig und fehlerfrei dekodiert;
  Abmessungen mit `ffprobe` geprüft: 1671 beziehungsweise 1672 × 941 Pixel.
- Neun eindeutige relative Bildverweise, deutsche Alt-Texte, WEBP-Kennung
  und Platzierung aller fünf Finalbilder durch den Paketvalidator geprüft.
- Die drei technischen Grafiken visuell mit den Sollwerten und Aufgaben
  verglichen; keine fachlichen Widersprüche festgestellt.
- 86 Kapitel- und Szenarioreferenzen geprüft.
- Laufzeitskripte, Runtime-Marker, CHECK, Challenge, Trainerleitfaden,
  Live-Test, Validator und `index.json` gegenüber dem integrierten RC1
  bytegleich bestätigt.
- Offizielle Killercoda-Dokumentation erneut geprüft:
  https://killercoda.com/creators, Abschnitt „Display Images in Markdown“.
  Relative Bildpfade wie `./assets/image1.png` sind dokumentiert.

Das vollständige Setup und der privilegierte Live-Test wurden nicht auf
dem Entwicklungsrechner ausgeführt. Tatsächliche Namespace-/Mount-Isolation,
geroutete DNS-/NSS-/HTTP-Kommunikation, Plattformstart, Reconnect, Reset,
Bilddarstellung in Killercoda und Bearbeitungszeit bleiben praktisch zu
prüfen.

Status: **illustrierter RC2 zur praktischen Nachkontrolle**,
keine Produktionsfreigabe. Fremde lokale Änderungen bleiben unberührt.
