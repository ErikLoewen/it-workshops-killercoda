# Prüfbericht – v1.0-rc3

## Aktueller Repository-Stand

Paket- und Laufzeitversion v1.0-rc3; acht Illustrationen und Kapiteleintrag
sind vorhanden. Praktische Killercoda-Abnahme, Bilddarstellung und
Teilnehmerpilot stehen aus. Die folgenden Abschnitte dokumentieren die
jeweils genannten Paketrevisionen vor beziehungsweise während der Integration.
Frühere Integrations- und Statusangaben sind historisch, keine aktuellen
Arbeitsanweisungen. Vorhandene Testnachweise bleiben unverändert erhalten.

## Historischer Paketprüfbericht

Datum: 16.12.2026.

## Überarbeitung

Grundlage: vollständiges RC1-Paket, Projektanweisungen sowie Designstandard 03, Curriculum 02, Narrative Didaktik 05, Assessment 06, Lessons Learned 09 und Story Bible v1.1.

- Alle sieben Teilnehmerseiten didaktisch überarbeitet. Keine wiederkehrende Moin-Begrüßung; technische Erklärungen bleiben von der Handlung getrennt.
- Netzwerk, Subnetz, Präfix, Relais, Router, Gateway, Route, Routingtabelle, nächster Hop und ICMP vor den jeweiligen Aufgaben erklärt. Ein textlicher Leitungsplan macht die Topologie ohne zusätzliche Bilder verständlich.
- Gestufte Hilfen, ausgearbeitete Lösungswege, Vorhersage, Selbst-Erklärung und Transferaufgabe erhalten. Keine neuen Pflichtbefehle in der Challenge.
- 30 Minuten als Planungsziel beibehalten; Zeitverteilung leicht verschoben.
- Story, Netzwerktopologie, Adressen, Protokollformat, index.json, Testcode und Verify-Logik unverändert. Änderungen im Setup auf Begrüßung, Leitungsplan und Versionskennung begrenzt; im Verify nur Versionskennung angepasst. Die RC2 benötigt eine frische Testsitzung.

## In RC2 erneut durchgeführt

- Paketvalidierung erfolgreich: JSON, fünf Schritte, CHECK-Position, Dateireferenzen, Bash-Syntax, Ausführungsrechte, Markdown-Fences und details-Paare.
- 25 Python-Unittests bestanden, mit kontrollierten Fixtures für Netzwerkbefunde. Kein realer Netzwerkverkehr in diesen Tests.
- Zwei lokale Shell-Negativtests bestanden: Setup als Nicht-root und CHECK ohne vorbereitetes Lab brachen erwartungsgemäß mit Status 1 und konkretem Hinweis ab.
- Diff gegen RC1 geprüft: keine Änderungen der Netzwerkbefehle, Prüflogik oder Aufgabenfelder. Technische Referenzen aus RC1 sind im Trainerleitfaden erhalten; keine erneute offizielle Plattformabfrage für diese reine Textrevision.

## Noch offen

Der lokale Kontext erlaubt keine Netlink-Kommunikation (ip -4 route: Cannot open netlink socket: Operation not permitted); ping fehlt lokal. Kein Setup als root, kein echter ICMP-Test, kein Killercoda-FREE-Praxistest und keine Teilnehmerzeitmessung. Die tatsächliche Verständlichkeit für Anfänger ist im Pilot zu prüfen.

Die Bilder wurden in RC3 integriert. Ihre tatsächliche Darstellung auf Killercoda bleibt zu prüfen. Keine Repository- oder Kapitelstrukturänderung, kein Beginn von 02.03. Vor Freigabe den vollständigen funktionalen Testplan in einer echten FREE-Sitzung ausführen.

## RC3 – Illustrationen und erneute Validierung (16.12.2026)

- Acht bereitgestellte WebP-Dateien unverändert kopiert, benannt und lokal in assets/ abgelegt.
- Alle acht Bilder vollständig dekodiert: WebP, Breitbild (1671 oder 1672 × 941 Pixel).
- Alle vier technischen Bilder anhand der Adressen und Lernziele aus RC2 visuell geprüft. Das erste Subnetz-Schaubild zeigt Adressgruppen, nicht die tatsächlichen Geräte; der Begleittext erläutert, dass beide .1-Adressen zum Dachrelais gehören.
- Bildreferenzen nach vorhandener Repository-Konvention aus 02.01 (intro.md: ./assets/...). Alle acht Pfade und Alt-Texte in validate-package.sh geprüft, alle Dateien vorhanden.
- Paketstruktur, JSON, Markdown, Bash-Syntax, Ausführungsrechte und 25 Unit-Tests erneut erfolgreich geprüft.
- Diff zu RC2: sieben Teilnehmerseiten nur um Bildreferenzen und die Subnetz-Erläuterung ergänzt; Setup und Verify ausschließlich neue Versionskennung, Index und fachliche Logik unverändert.
- Keine reale Killercoda-Sitzung, keine Lernzeitmessung, keine visuelle Prüfung der Plattformdarstellung. Keine Repository-Änderung.
