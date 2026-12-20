# Kapitel 02 – Die Nachtleitung: Netzwerke und Dienste in 8 Workshops

In der Nachtstation einer nebligen Hafenstadt empfängst du Nachrichten über
eine stillgelegte Leitung. In acht Workshops untersuchst du IP-Adressen,
Netzwerkwege, Ports, HTTP, Namensauflösung und Dienststörungen. Du lernst,
technische Befunde zu vergleichen und funktionierende Kommunikation gezielt
nachzuweisen.

## Voraussetzungen und Ablauf

Du nutzt die Linux-Grundlagen aus Kapitel 01: Terminalbedienung, Navigation,
Dateiarbeit, Prozessdiagnose und das sichere Bearbeiten von Konfigurationen.
Neue Netzwerkbegriffe und Werkzeuge werden im jeweiligen Workshop eingeführt.
Bearbeite die Workshops in der angegebenen Reihenfolge.

Jeder Workshop startet in einer eigenen vorbereiteten Umgebung. Dateien oder
laufende Dienste aus früheren Sitzungen werden nicht benötigt. Geplant sind
jeweils etwa 30 Minuten; die tatsächliche Bearbeitungszeit muss noch im
Teilnehmerpilot geprüft werden. Hinweise und Musterlösungen stehen bei Bedarf
zur Verfügung.

## Die Workshops

1. [**02.01 – Das Rufzeichen der Nachtstation**](01-rufzeichen-der-nachtstation/) – Übernimm die Nachtstation und überprüfe ihre widersprüchliche Schichtübergabe. Unterscheide Benutzername und Hostname, ordne Schnittstellen ihre IPv4-Adressen zu und berichtige das Stationsregister.
2. [**02.02 – Der Weg über die Dächer**](02-weg-ueber-die-daecher/) – Eine Nachricht soll den Hafen erreichen. Untersuche IPv4-Subnetze, Gateways und Linux-Routen und prüfe mit Ping, welche Ziele tatsächlich antworten.
3. [**02.03 – Wer lauscht auf Leitung Zwei?**](03-wer-lauscht-auf-leitung-zwei/) – Leitung Zwei gilt als stillgelegt, doch ein Empfänger wartet auf Verbindungen. Ordne TCP- und UDP-Endpunkte ihren Prozessen zu und unterscheide Empfangsbereitschaft von aufgebauten Verbindungen.
4. [**02.04 – Das offene Fenster**](04-das-offene-fenster/) – Richte einen separaten HTTP-Prüfdienst ein. Vergleiche Loopback, konkrete IPv4-Bindung und Wildcard und teste den Zugriff aus der Nachtstation und vom Hafenrelais.
5. [**02.05 – Meldung an Xebico**](05-meldung-an-xebico/) – Morgan erwartet eine Meldung an Xebico. Untersuche HTTP-Anfragen und Antworten, unterscheide Verbindungs- und Anwendungsfehler und übermittle den dokumentierten Auftrag mit POST.
6. [**02.06 – Der Name im Register**](06-der-name-im-register/) – Die Gegenstelle antwortet per IP-Adresse, aber nicht unter ihrem Namen. Vergleiche DNS und Systemauflösung, korrigiere lokale Namenszuordnungen und prüfe den HTTP-Zugriff erneut.
7. [**02.07 – Störung in der Nachtzentrale**](07-stoerung-in-der-nachtzentrale/) – Der Nachrichtenbetrieb der Nachtzentrale stockt. Untersuche Dienststatus, Listener und Logs, repariere die Konfiguration und prüfe, ob die Anwendung ihre Aufgabe wieder erfüllt.
8. [**02.08 – Die Nachtleitung**](08-die-nachtleitung/) – Eine letzte Übertragung bleibt unvollständig. Kombiniere Netzwerk-, Namens- und Dienstdiagnose, stelle die Kommunikationskette wieder her und rufe die abschließende Nachricht ab.

## Versionsübersicht und Abnahmestatus

Alle acht Workshops sind inhaltlich vollständig und mit Illustrationen in der
[Kapitelstruktur](structure.json) eingebunden. Die praktische Killercoda-Abnahme
steht für alle Workshops aus. Die Einbindung als Release Candidate ist keine
Produktionsfreigabe.

| Workshop | Paketversion | Laufzeitversion | Bilder | Praktische Killercoda-Abnahme |
|---|---|---|---:|---|
| 02.01 | v1.0-rc3 | v1.0-rc2 | 7 | ausstehend |
| 02.02 | v1.0-rc3 | v1.0-rc3 | 8 | ausstehend |
| 02.03 | v1.0-rc3 | v1.0-rc1 | 7 | ausstehend |
| 02.04 | v1.0-rc5 | v1.0-rc5 | 8 | ausstehend |
| 02.05 | v1.0-rc2 | v1.0-rc2 | 8 | ausstehend |
| 02.06 | v1.0-rc3 | v1.0-rc2 | 8 | ausstehend |
| 02.07 | v1.0-rc3 | v1.0-rc1 | 7 | ausstehend |
| 02.08 | v1.0-rc2 | v1.0-rc1 | 9 | ausstehend |

Die **Paketversion** bezeichnet den integrierten Lieferstand einschließlich
Teilnehmertexten und Bildern. Redaktionelle Repository-Anpassungen werden
zusätzlich über den Git-Stand nachvollzogen. Die **Laufzeitversion** bezeichnet
den technischen Stand beziehungsweise die Bereitschaftskennung des Setups.
Reine Text- oder Bildrevisionen ändern diese Kennung nicht zwangsläufig.
Unterschiedliche Paket- und Laufzeitversionen sind deshalb kein Fehler.

## Wartung und ausstehende Prüfungen

Jeder Szenarioordner enthält eine Musterlösung, einen Trainerleitfaden, einen
Testplan und einen Prüfbericht (`test-results.md` in 02.01, `TEST-RESULTS.md`
in 02.02–02.08). Vorhandene lokale Testergebnisse bleiben als Nachweise
erhalten. Sie ersetzen weder einen vollständigen Plattformtest noch einen
Teilnehmerpilot.

Vor der Freigabe sind insbesondere Teilnehmerstart, Netzwerk- und
Mount-Isolation, geroutete Kommunikation, CHECK-Rückmeldungen, Wiederholung,
Reconnect, Reset sowie die Darstellung aller Bilder und Hilfen praktisch
zu prüfen. Zeitmessungen stehen ebenfalls aus.

Historische Paket- und Integrationsanweisungen sind in den jeweiligen
Wartungsdateien als solche gekennzeichnet. Die verbindlichen Arbeitsregeln
stehen in der [Repository-AGENTS.md](../AGENTS.md) und den dort genannten
Referenzen.

Einige historische Leitfäden verweisen auf externe „Projektdateien“ und eine
„Story Bible“. Diese Unterlagen sind nicht Bestandteil dieses Repositorys.
Ihre Verweise bleiben als Herkunftsangaben erhalten; ein Abgleich mit diesen
externen Grundlagen steht weiterhin aus.

## Redaktionelle Vereinheitlichung: Phase 02.B

Stand: 20.12.2026. Kapitel- und Workshopbeschreibungen, Übersichten,
technische Auszeichnung und Abschlussübergänge wurden redaktionell
vereinheitlicht. Die Wartungsdokumentation unterscheidet nun aktuellen
Paketstand, Laufzeitstand und historische Integrationsangaben.
Lernziele, Aufgabeninhalt, Geschichte und technische Abläufe bleiben erhalten.

Statisch geprüft wurden die acht Szenariopakete, JSON und Dateireferenzen,
Markdown-Grundstruktur, Bash- und Python-Syntax sowie alle 62 Bildreferenzen.
Alle 62 WebP-Dateien ließen sich vollständig dekodieren und wurden visuell
mit den zugehörigen Teilnehmertexten abgeglichen. Die vorhandenen
statischen Paketprüfungen bestanden ebenfalls; in 02.06–02.08 waren dies
zusammen 27 ausgewählte Tests. Vollständige funktionale Testsuiten,
privilegierte Setups und praktische Killercoda-Tests wurden in dieser
redaktionellen Phase nicht ausgeführt.

Ein Vergleich mit dem Arbeitsstand zu Beginn dieser Phase bestätigt:
Kapitel 01, Laufzeitskripte, Tests, Testprotokolle und Bilddateien blieben
unverändert. In den Szenario-`index.json` wurden nur Beschreibungen geändert.
Vorhandene Befehlsblöcke und Terminalaktionen blieben erhalten.

### Offene Befunde

<details>
<summary>Bildkorrektur in 02.07 (enthält Lösungshinweise)</summary>

Die HTTP-502-Grafik in
`07-stoerung-in-der-nachtzentrale/assets/0207-06-http-bad-gateway.webp`
nennt den vorgesehenen Port `4282` am roten Fehlerpfeil. Im tatsächlichen
Fehlerzustand verwendet die Nachtzentrale Port `4283`. Alt-Text und
Begleittext unterscheiden jetzt Sollziel und tatsächlichen
Verbindungsversuch, ohne die Abschlussdiagnose vorwegzunehmen.
Die Grafik selbst bleibt unverändert; eine Bildkorrektur steht aus.

</details>

- Die direkte Testabdeckung der HTTP-Auswertungsfunktion in 02.07 und 02.08
  bleibt eine technische Folgeaufgabe. In dieser Phase wurden keine
  Prüfskripte oder Tests geändert.
- Die Bildreferenzen, Alt-Texte und Platzierungen wurden für alle acht
  Workshops geprüft. Die Darstellung und Lesbarkeit im schmalen
  Killercoda-Layout bleiben praktisch zu prüfen. Bildpositionen,
  atmosphärische Storybilder, technische Lehrgrafiken und Spoilerbereiche
  blieben erhalten.
- Praktische Plattformabnahme und Zeitmessungen sind weiterhin für alle acht
  Workshops offen. Die oben genannten statischen Ergebnisse sind keine
  Produktionsfreigabe.

Referenzen für Struktur und Bildpfade:
[Killercoda Creator Documentation](https://killercoda.com/creators) und
[offizielle Gruppenbeispiele](https://github.com/killercoda/scenario-examples-groups).
