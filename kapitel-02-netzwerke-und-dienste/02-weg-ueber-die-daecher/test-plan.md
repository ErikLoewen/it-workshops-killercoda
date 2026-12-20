# Testplan – 02.02

Version v1.0-rc3. Keine Produktionsfreigabe ohne realen FREE-Praxistest und Projektentscheidung.

## 1. Lokale statische Prüfung und Unit-Tests

Im Szenarioordner ./validate-package.sh starten. Prüft index.json, Dateireferenzen, Bash-Syntax, Ausführungsrechte, Pflichtstruktur, Aufgabenformate und Referenzen. Python-Tests übernehmen den tatsächlich in verify.sh enthaltenen Code und injizieren kontrollierte Routenausgaben/Ping-Ergebnisse; sie führen keine Netzwerkbefehle aus und simulieren keine Plattformfreigabe. Anforderungen: Python 3, Bash, iproute2 (Pfadprüfung; kein funktionsfähiges Netz für Fixtures nötig).

## 2. Funktionale Matrix

| Fall | Soll |
|---|---|
| Start in frischer Ubuntu-Wegwerf-VM | drei Namespaces, isolierte veth-Verbindungen, Teilnehmer-Shell |
| Host-Netz vor und nach Setup | keine geänderten Host-Routen, Interfaces, Forwarding oder Firewall |
| Unprivilegierter Benutzer | whoami telegrafist, richtiger Namespace, ip und ping verfügbar |
| Direktes Ziel | route get 10.26.1.1 ohne via |
| Entferntes Ziel | route get .20 bzw. .26 via 10.26.1.1 |
| Testverbindung | Echo-Antwort von .1, .20 und .26; keine Echo-Antwort von .99 |
| Frisches Protokoll | CHECK scheitert konkret an leeren Feldern |
| Teilzustand / vertauschtes Ziel und Gateway | gezielte Meldungen |
| Musterlösung / alternativer Editor / Reihenfolge | CHECK erfolgreich |
| Falsche Antwort ja/nein | CHECK scheitert |
| IPv4 mit Präfix, doppelte/leere/fehlende Felder | CHECK scheitert mit Hinweis |
| Falsche Dateiart, fehlende Datei, falsches Encoding | CHECK scheitert kontrolliert, blockiert nicht |
| Wiederholter CHECK | gleiche Befunde, Protokoll bytegleich |
| Kaputtes Lab-Netz | kein fälschlicher Erfolg; technischer Fehler |
| Setup erneut | bestehendes Protokoll bleibt erhalten |
| Neue Sitzung | frische leere Vorlage |
| Paket fehlt / Namespace nicht erlaubt | begrenzter Installationsversuch oder verständlicher Abbruch |
| Nicht privilegierter CHECK außerhalb Lab | technischer Fehler statt Host-Abfrage |

## 3. Reale Killercoda-FREE-Abnahme

1. Das bereits in der Kapitelstruktur eingebundene Szenario über den vorgesehenen Creator-Testprozess in einer frischen Sitzung öffnen. Die Einbindung ist keine praktische Produktionsfreigabe. Zeitmessung mit Sitzungsbeginn starten.
2. Start, Leerung des Terminals, ASCII-Arbeitsdateien, Begrüßung und unprivilegierte interaktive Bash prüfen. Prüfen, dass Terminal-Neuöffnung bzw. Reconnect den vorgesehenen Kontext erhält; falls nicht, Bedienhinweis oder technische Korrektur vor Freigabe.
3. In der Teilnehmer-Shell whoami, pwd, ip address, ip route, beide Route-get-Fälle und alle Ping-Ziele prüfen. Ziel .99 darf keine Echo-Antwort liefern; ICMP-Fehlermeldungen des Gateways nicht als Zielantwort werten.
4. Teilnehmerweg inklusive anklickbarer erster Befehle, restlicher selbstständiger Eingaben, Nano, Hilfen und Finish durchführen. Vergleich der tatsächlichen Ausgabe mit den Beispielen. Prüfen, ob Anfänger Netz, Subnetz, Relais, Router, Gateway, Route, nächsten Hop und Echo-Antwort allein aus den Teilnehmertexten erklären können. Textlichen Leitungsplan und alle acht WebP-Illustrationen auch bei schmaler Killercoda-Ansicht kontrollieren; relative Bildpfade, Lesbarkeit und Alt-Texte prüfen.
5. CHECK mit leerer, teilweise und vollständig ausgefüllter Datei durchführen. Zusätzliche Negativfälle und alternative valide Lösung testen. Prüfen, dass CHECK aus dem richtigen Namespace liest und nicht die Datei verändert.
6. Neuaufruf in derselben Umgebung sowie frische FREE-Sitzung überprüfen. Keine tatsächlichen externen Verbindungen aus dem isolierten Lab.
7. Setup-Zeit, Lesezeit, Eingaben, Rückfragen, Korrekturen, CHECK und Abschluss erfassen. Zeiten aus Unit-Tests gelten nicht als Teilnehmerzeit.

Sicherheitsprüfung vor Freigabe: Nur in ausdrücklich entbehrlicher VM mit root außerhalb des Lab die Plattformroute/Interfaces vor und nach Setup vergleichen. Der Teilnehmer soll keine ip netns- oder sudo-Befehle benötigen. Kein Ausführen des Setup auf produktiven Systemen.

## 4. Pilotprotokoll

| Kürzel | Setup min | Pflichtbearbeitung min | Gesamt min | Höchste Hilfestufe | CHECK Fehlversuche | Erklärung/Transfer (0–2) | Abbruchgrund |
|---|---|---|---|---|---|---|---|
| P01 | | | | | | | |
| P02 | | | | | | | |

30 Minuten Planungsziel, 15 Minuten individuelle Reserve, 15 Minuten weiterer Puffer. Bei kleinen Gruppen absolute Häufigkeiten, individuelle Zeiten und qualitative Befunde dokumentieren.

## 5. Freigabe

Statische und funktionale Prüfung, echter FREE-Praxistest, Zeitmessung, Prüfung der Bilddarstellung, finaler Repository-Review und Projektfreigabe. Der Eintrag in `structure.json` ist bereits vorhanden; eine Produktionsfreigabe steht noch aus. Kapitel 01 bleibt unverändert.
