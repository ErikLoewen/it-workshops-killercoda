# Testresultate – 02.06 v1.0-rc3

## Aktueller Repository-Stand

Paketversion v1.0-rc3, Laufzeitversion v1.0-rc2; acht Illustrationen und
Kapiteleintrag sind vorhanden. Praktische Killercoda-Abnahme, Bilddarstellung
und Teilnehmerpilot stehen aus. Die folgenden Abschnitte sind die Historie
der jeweils genannten Paket- und Repository-Prüfungen. Ältere Angaben zu
fehlenden Bildern oder einer noch nicht erfolgten Integration gelten nur
für die damalige Revision. Vorhandene Testnachweise bleiben erhalten.

## RC3 – Angaben aus dem gelieferten Paket

Acht freigegebene WEBP-Bilder (1672 × 941 Pixel) mit Alt-Texten und
relativen Markdown-Pfaden integriert. Der Pakettest prüft acht eindeutige
Referenzen, ihre Platzierung und RIFF/WEBP-Kennungen samt Dateilängen.
Laut externem Prüfbericht wurden alle Bilder vollständig dekodiert;
von 52 Tests bestanden dort 51, ein dnsmasq-Parsertest wurde übersprungen.
Technische Skripte und index.json sind gegenüber RC2 unverändert.
Live-Darstellung und vollständige Killercoda-Abnahme bleiben offen.

## RC2 – Angaben aus dem gelieferten Paket

Didaktische Revision: funktionierender Normalfall vor der Fehlersuche;
lokale Hosts-Auflösung vor direkter DNS-Abfrage. NSS wird erst nach
beobachteter Abweichung erklärt. TTL, NXDOMAIN und Resolver-Konfiguration
sind optionale Vertiefungen. Schrittdateien 2 und 3 sind neu benannt;
Index, Musterlösung, Trainerleitfaden, Testplan und Pakettests angepasst.
Netzwerk, Dienste und CHECK-Logik bleiben bis auf Versionsmarker unverändert.

Der mitgelieferte Prüfbericht nennt 52 eindeutige Testfälle: 51 bestanden,
ein dnsmasq-Parsertest mangels installiertem dnsmasq übersprungen.
Diese Angaben betreffen die externe Arbeitsumgebung, nicht die Integration.

## Historischer Prüfbericht – v1.0-rc1

Datum: 17.12.2026. Umgebung: unprivilegierte ChatGPT-Arbeitsumgebung (UID 1000), nicht Killercoda. Kein Zugriff auf privilegierte Netzwerk- oder Mount-Namespaces. Die Szenariodateien wurden außerhalb des Repositorys erstellt; keine Commits, Pushes oder Änderungen an bestehenden Workshops.

## Durchgeführt

| Prüfung | Resultat |
|---|---|
| JSON, index-Referenzen, ausführbare Rechte, Markdown-Hilfeleitern, bildloser Modus | bestanden |
| Bash-Syntax (einschließlich live-check.sh) | bestanden |
| Syntax der eingebetteten Python-Runtime und Bashrc | bestanden |
| HTTP mit echten curl-Loopback-Anfragen an die ausgeführte Serverimplementierung | 5/5 bestanden |
| Hosts-Parser und validierte Alternativ-/Fehlzustände (Fixtures) | 13/13 bestanden |
| CHECK-Logik (kontrollierte Tool-Rückgaben) | 11/11 bestanden |
| Startprotokoll (Statusdateien, Stub) | 6/6 bestanden |
| Isolation: Inode-Vergleich real mit temporären Dateien, Guards und statische Prüfung | 6/6 bestanden |
| DNS-Konfigurationsprüfung statisch | 3/3 bestanden |
| DNS-Konfigurationsparser mit tatsächlichem dnsmasq | übersprungen: dnsmasq nicht installiert |
| Pakettests | 6/6 bestanden |

`./validate-package.sh`: 6 Pakettests im statischen Vorlauf; vollständige Suite 51 eindeutige Testfälle, davon 50 bestanden, 1 übersprungen. Die Pakettests werden im vollständigen Lauf erneut ausgeführt und nicht doppelt als eindeutige Fälle gezählt. HTTP-Fixtures verbinden über temporäre Loopback-Ports; DNS-, NSS- und CHECK-Fixtures ersetzen keine echte Auflösung oder geroutete Verbindung.

## Nicht durchgeführt / offene Abnahme

- `unshare -m true`: Operation not permitted; `ip netns list`: netlink Operation not permitted. Daher kein Start des privilegierten setup.sh in dieser Umgebung.
- Echter dnsmasq-Dienst, UDP-/TCP-Abfragen per dig im Lab, tatsächliches getent/curl bei fehlerhafter und gelöster Lab-Hosts-Datei sowie Bind-Mount-Isolation und Nano-Speicherverhalten in Ubuntu müssen in einer frischen Wegwerf-VM geprüft werden.
- `tests/live-check.sh --fresh-disposable-vm` liegt als zusätzlicher Integrationstest bei, wurde nur auf Bash-Syntax geprüft und nicht ausgeführt.
- Echte Start-/Reset-Idempotenz, Teilnehmerkontext, Host-Resolver-Unverändertheit, Killercoda-UI und CHECK-Exitcode in der Plattform, Paketverfügbarkeit und FREE-Pilotdauer sind noch offen.
- Ein Setup-Guard prüft die tatsächliche Umgebung vor Freigabe der Shell. Das ist eine implementierte Sicherheitsmaßnahme, kein bereits erfolgter Live-Test.

**Status:** bildloser Release Candidate zur praktischen Prüfung. Keine Produktionsfreigabe. Kein nächster Workshop begonnen.

## Repository-Integration am 18.12.2026

Auf Benutzerauftrag als neues Szenario 02.06 eingebunden.
Kapitelstruktur sowie Repository- und Kapitelübersicht wurden ergänzt.
Die vorhandenen Szenarien bleiben unverändert.

Erneut durchgeführt:

- Paketvalidator: sechs Pakettests im Vorlauf und 51/51 eindeutige Tests
  der vollständigen Suite bestanden, ohne übersprungene Tests.
- Der echte dnsmasq-Konfigurationsparser ist auf diesem Entwicklungsrechner
  verfügbar; auch dieser zuvor übersprungene Test bestand. Er startet
  keinen DNS-Dienst.
- Alle Kapitel- und Szenarioreferenzen geprüft.
- Leitung-Zwei-Dienstcode bytegleich zu 02.05 RC2 bestätigt.
- `git diff --check`.
- Didaktische Sichtprüfung: Vergleich von IP- und Namenszugriff,
  direkte DNS-Abfrage, NSS-Diagnose und geführte Korrektur bereiten
  die selbstständige zweite Namenskorrektur vor. Abruf und Reflexion
  bleiben enthalten; der narrative Anschluss an 02.05 ist konsistent.
- Primärquellen erneut geprüft: `ip netns exec` erzeugt einen Mount-Namespace
  und bindet namespace-spezifische Dateien aus `/etc/netns/NAME` ein.
  NSS verwendet die konfigurierte Quellenreihenfolge und beendet bei
  erfolgreicher Auflösung standardmäßig die Suche.
  - https://man7.org/linux/man-pages/man8/ip-netns.8.html
  - https://man7.org/linux/man-pages/man5/nsswitch.conf.5.html
  - Killercoda-Struktur und Startskriptzuordnung entsprechen dem bereits
    geprüften offiziellen Muster: https://killercoda.com/creators

Das vollständige Setup und `tests/live-check.sh` wurden auf dem
Entwicklungsrechner nicht ausgeführt. Tatsächliche Mount-/Netzwerkisolation,
DNS-/NSS-Auflösung im Lab, gerouteter HTTP-Zugriff, Nano-Speicherverhalten,
Reconnect, Plattformdarstellung und Bearbeitungszeit bleiben praktisch
zu prüfen. Illustrationen sind noch nicht enthalten.

## Repository-Aktualisierung auf RC2 am 18.12.2026

RC2 übernommen und nach ausdrücklicher Zustimmung mit den vorhandenen
Änderungen an Intro und erstem Schritt zusammengeführt. Die Überschrift
`## Lernziele`, der gemeinsame Intro-Abschlusstext und die aufgabenspezifischen
Sicherheitshinweise im ersten Schritt bleiben erhalten.
Änderungen außerhalb von 02.06 wurden nicht übernommen; nur die
Kapitelübersicht wurde auf RC2 aktualisiert.

Die beiden alten Schrittdateien wurden durch die neu benannten RC2-Dateien
ersetzt. Index, Hilfen, Musterlösung, Trainerleitfaden und Tests bilden
die neue Reihenfolge ab: zuerst funktionierende lokale Auflösung, dann
DNS, danach die Fehlerdiagnose. Das reduziert notwendige neue Begriffe
zu Beginn; optionale Vertiefungen bleiben verfügbar.

Erneut bestanden: sieben Pakettests im Vorlauf und 52/52 eindeutige Tests
der vollständigen Suite, ohne übersprungene Tests. Der echte dnsmasq-Parser
ist hier verfügbar und bestand ebenfalls. Bash-Syntax von
`tests/live-check.sh` sowie `git diff --check` für den Änderungsumfang geprüft.

Keine neue Webrecherche: Die Revision ändert Didaktik und Versionsmarker,
nicht Netzwerkarchitektur oder CHECK-Kriterien. Technische Quellen stehen
im RC1-Integrationsbericht. Das vollständige Setup und der Live-Test wurden
nicht ausgeführt. Praktische Killercoda-Abnahme und Illustrationen bleiben
offen.

## Repository-Aktualisierung auf RC3 am 19.12.2026

Acht Illustrationen, ihre Teilnehmerreferenzen und die erweiterte Bildprüfung
übernommen. Kapitelübersicht und Dokumentationsversionen auf RC3 aktualisiert.
Setup, CHECK, index.json und Runtime-Versionsmarker bleiben wie im Paket
vorgesehen auf dem technischen Stand von RC2.

Die gemeinsame Intro-Struktur, die Sicherheitshinweise im ersten Schritt
und bestehende Integrationsnotizen bleiben erhalten. Die leere Verwaltungsdatei
`assets/.gitkeep` entfällt, da das Verzeichnis nun Bilder enthält.
Andere lokale Änderungen außerhalb des Szenarios wurden nicht übernommen.

Erneut bestanden: sieben Pakettests im Vorlauf sowie 52/52 eindeutige Tests
der vollständigen Suite ohne übersprungene Tests, einschließlich des echten
dnsmasq-Konfigurationsparsers. Alle acht WebP-Dateien mit `ffmpeg` dekodiert;
Bildreferenzen, Alt-Texte, Platzierung und Dateikennungen im Pakettest geprüft.
`git diff --check` für den Änderungsumfang bestanden.

Lernziele und Aufgabenprogression bleiben unverändert. Alle technischen
Informationen sind weiterhin im Text verfügbar. Keine erneute visuelle
Inhaltsprüfung und keine neue Webrecherche; das Bildpfadmuster entspricht
der bereits geprüften Dokumentation: https://killercoda.com/creators

Das vollständige Setup wurde nicht ausgeführt. Praktische Killercoda-Abnahme
und Bilddarstellung in der Plattform bleiben offen.
