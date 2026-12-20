# Prüfbericht – v1.0-rc3

## Aktueller Repository-Stand

Paketversion v1.0-rc3, Laufzeitversion v1.0-rc1; sieben Illustrationen und
Kapiteleintrag sind vorhanden. Praktische Killercoda-Abnahme, Bilddarstellung
und Teilnehmerpilot stehen aus. Die folgenden Abschnitte sind die Historie
der jeweils genannten Paket- und Repository-Prüfungen. Ältere Angaben zu
fehlenden Bildern oder einer noch nicht erfolgten Integration gelten nur
für die damalige Revision. Vorhandene Testnachweise bleiben erhalten.

## Historie der Paket- und Repository-Prüfungen

Datum: 16.12.2026. Lokale Prüfung; reale FREE-Abnahme offen.

## Tatsächlich durchgeführt (RC1)

Umgebung: Linux-Scratch-Executor als unprivilegierter Benutzer (UID 1000), Python 3, Bash, iproute2.

- Paketvalidator bestanden: JSON, fünf Schritte, abschließender CHECK, Dateireferenzen, Markdown-Grundstruktur, Bash-Syntax der drei Shellskripte und ausführbare Rechte.
- 35 Tests des tatsächlich eingebetteten Verifier-Codes bestanden (kontrollierte ss-Fixtures und reale lokale Testdateien, einschließlich FIFO, Symlink, ungültigem Encoding, Übergröße, wiederholtem Lesen, dynamischer PID und falscher Zuordnung).
- Drei Tests der tatsächlich eingebetteten Dienstquellen bestanden: Client-Syntax, reale TCP-Verbindung mit Empfangsfunktion auf einem flüchtigen Loopback-Port sowie reale TCP-/UDP-Sockets mit derselben flüchtigen Portnummer und UDP-Datengramm. Kein vollständiger Dienstprozess-/Namespace-Test.
- Summe: 38/38 Python-Tests.
- Zwei Shell-Negativtests: setup.sh als Nicht-root und verify.sh ohne vorbereitetes Lab, jeweils Status 1 mit verständlicher Fehlermeldung.
- Unshare-Probe: ip link/address im neuen Namespace scheitern mit "Cannot open netlink socket: Operation not permitted". Die produktive Plattformkonfiguration wurde nicht verändert. ss konnte lokal keine vollständigen Prozessinformationen liefern. Deshalb wurde das vollständige Setup nicht gestartet.

## Ergänzung RC2 – Bildintegration (16.12.2026)

Angaben aus dem gelieferten RC2-Paket:

- Paketvalidator erneut bestanden; alle 38/38 Python-Tests erfolgreich erneut ausgeführt.
- Sieben unterschiedliche WebP-Dateien dekodiert und sieben eindeutige relative Markdown-Bildreferenzen einschließlich Alt-Text aufgelöst.
- Bildmotive und Beschriftungen visuell kontrolliert; Beispielwerte im Text an das Schaubild angepasst.
- Shellskripte, Python-Tests und index.json bytegenau unverändert gegenüber RC1.
- Reale Darstellung in Killercoda noch nicht getestet.

## Ergänzung RC3 – Korrektur der Bildpfade (16.12.2026)

Angaben aus dem gelieferten RC3-Paket:

- Fehlerbefund aus dem Praxistest: RC2 zeigte Bilder nicht an. Vergleich mit dem funktionierenden Archiv 02.02 RC3: Dort beginnen alle Bildpfade in Markdown mit `./assets/`; in 02.03 RC2 fehlte das führende `./`.
- Alle sieben Pfade nach diesem vorhandenen Muster korrigiert.
- Paketvalidator wie in 02.02 verschärft: Präfix, Endung, Alt-Text, Dateiexistenz, WebP-Header, Vollständigkeit und Eindeutigkeit. Positivtest sowie gezielter Negativtest ohne führendes `./`.
- 38/38 Python-Tests erneut bestanden. Bilddateien, Setup, Verify und index.json unverändert.
- Erneuter realer Killercoda-Darstellungstest steht noch aus.

## Ausstehend

- Realer Namespace-Aufbau, Routing und Archiv-Verbindung über das Dachrelais.
- Echte Prozesssichtbarkeit mit ss -p unter telegrafist, ps-Ausgabe und kompletter CHECK in Killercoda.
- Wiederholtes Setup, frische Sitzung, Abschlussdarstellung, Terminal-Reconnect, tatsächliche Teilnehmerzeit.
- Darstellung aller sieben integrierten Illustrationen im realen Killercoda-Frontend prüfen.
- Kapitel 02.02 praktische FREE-Abnahme weiterhin ausstehend gemäß dessen Repository-Prüfbericht. Vor Veröffentlichung Projektfreigabe einholen.

Kein Szenario auf GitHub verändert oder veröffentlicht. Keine empirische Lernwirkung behauptet.

## Repository-Integration am 16.12.2026

Auf Benutzerauftrag aus `kapitel-02-workshop-0203-leitung-zwei-v1.0-rc1.zip`
übernommen und als drittes Szenario in Kapitel 02 eingebunden.

- `./validate-package.sh` erneut bestanden: Paketstruktur, JSON, Dateireferenzen,
  Markdown-Grundstruktur, Bash-Syntax, Ausführungsrechte und 38/38 Python-Tests.
- Alle drei `structure.json`-Dateien im Repository auf gültiges JSON und
  vorhandene Szenario- beziehungsweise Kapitelziele geprüft.
- Didaktische Sichtprüfung: Abruf und Vorhersage, angeleitete Listener- und
  Prozessanalyse, selbstständige Übertragung in der Challenge sowie Reflexion
  bleiben erhalten. Die Geschichte schließt an das Finish von 02.02 an.
- Offizielle Killercoda-Beispiele für Gruppen, Foreground-Skripte und das
  Ubuntu-Backend erneut geprüft. Die verwendeten `ss`-Optionen mit dem
  iproute2-Handbuch abgeglichen:
  - https://github.com/killercoda/scenario-examples-groups/blob/main/structure.json
  - https://github.com/killercoda/scenario-examples/blob/main/foreground-background-scripts/index.json
  - https://github.com/killercoda/scenario-examples/blob/main/ubuntu-simple/index.json
  - https://man7.org/linux/man-pages/man8/ss.8.html

Das vollständige Setup wurde auf dem Entwicklungsrechner bewusst nicht
ausgeführt. Die oben genannten praktischen Prüfungen in einer frischen
Killercoda-VM, der Anfängerpilot und die Illustrationen bleiben offen.
Kapitel 01 und die Szenarien 02.01/02.02 wurden nicht verändert.

## Repository-Aktualisierung auf RC2 am 16.12.2026

RC2 ergänzt sieben Illustrationen mit Alt-Texten und passt die Beispielwerte
an die Schaubilder an. Lernziele, Challenge-Kriterien und technische Skripte
bleiben unverändert. Die RC1-Integrationsnotizen bleiben als Historie erhalten.

Bei der Integration erneut geprüft: Paketvalidator mit 38/38 erfolgreichen
Tests, sieben eindeutige Bildreferenzen mit Alt-Text und WebP-Dateikennungen
sowie `git diff --check`. Eine erneute visuelle Bildprüfung und ein
Killercoda-Lauf wurden dabei nicht durchgeführt. Keine neue Webrecherche,
da nur Illustrationen und zugehörige Texte übernommen wurden.

## Repository-Aktualisierung auf RC3 am 16.12.2026

Bildpfade und verschärften Paketvalidator übernommen, Versionsangaben
aktualisiert und bestehende Integrationsnotizen erhalten. Lernziele,
Aufgabenprogression und technische Dienstskripte bleiben unverändert.

Erneut bestanden: Paketvalidator mit 38/38 Python-Tests sowie
`git diff --check`. Ein gezielter Negativtest in einer temporären Paketkopie
bestätigt, dass der Validator einen Bildpfad ohne führendes `./` zurückweist.
Die offizielle Creator-Dokumentation zeigt das verwendete Muster
`![From subdirectory](./assets/image1.png)`:
https://killercoda.com/creators

Der erneute Darstellungstest in Killercoda bleibt offen.
