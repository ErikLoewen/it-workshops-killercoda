# Interaktive IT-Workshops mit Killercoda

Dieses Repository enthält praxisnahe, browserbasierte IT-Workshops. Die
Übungen laufen als Killercoda-Szenarien und vermitteln technische Grundlagen
in aufeinander aufbauenden Kapiteln. Auf die Linux-Grundlagen folgen Netzwerke
und Dienste. Container und weitere Cloud-Technologien sind für spätere
Kapitel vorgesehen.

## Kapitel 01 – Der Ruf des Leuchtturms

**Kapitel 01 ist vollständig:** Acht aufeinander aufbauende Workshops führen
praktisch in die Linux-Grundlagen ein. Im alten Leuchtturm bedienst du das
Terminal, navigierst durch das Dateisystem, verwaltest Dateien und Rechte,
untersuchst Prozesse und reparierst die Konfiguration des Leuchtfeuers.

Alle acht Szenarien sind im Repository enthalten und in der Kapitelstruktur
verlinkt:

1. [**01.01 – Moin Terminal: Nachtschicht im Leuchtturm**](kapitel-01-linux-grundlagen/workshop-0101-terminal-sicher-bedienen/) – Befehle ausführen, Ausgaben und
   Fehlermeldungen lesen sowie Vordergrundprozesse beenden
2. [**01.02 – Navigation im Nebel: Wo bin ich hier?**](kapitel-01-linux-grundlagen/workshop-0102-navigation-und-pfade/) – mit `pwd`, `ls` und `cd` durch den
   Leuchtturm navigieren sowie absolute und relative Pfade unterscheiden
3. [**01.03 – Dateien, Ordner und die erste Spur**](kapitel-01-linux-grundlagen/workshop-0103-dateien-und-verzeichnisse/) – Im Leuchtturm Ordner und Textdateien erstellen und das Logbuch in den Kartenraum verschieben
4. [**01.04 – Kopieren, aufräumen, nichts versenken**](kapitel-01-linux-grundlagen/workshop-0104-dateien-kopieren-und-sicher-loeschen/) – mit `cp`, `rm`,
   `rmdir` und kontrolliertem `rm -r` arbeiten; `rm -rf` wird ausschließlich
   als Gefahrenkombination analysiert
5. [**01.05 – Gesperrtes Signal: Wer darf das ausführen?**](kapitel-01-linux-grundlagen/workshop-0105-dateirechte-und-ausfuehrbarkeit/) – Rechte mit
   `ls -l` lesen, die Ausführbarkeit mit `chmod u+x` und `chmod u-x` ändern
   und eine vorbereitete Datei über `./dateiname` ausführen
6. [**01.06 – Licht aus im Sturm: Was blockiert den Leuchtturm?**](kapitel-01-linux-grundlagen/workshop-0106-serverressourcen-untersuchen/) – Ressourcen und
   Prozesse untersuchen, einen CPU-Verursacher finden und kontrolliert beenden
7. [**01.07 – Falsches Signal: Die Konfiguration des Leuchtfeuers reparieren**](kapitel-01-linux-grundlagen/workshop-0107-prozesse-und-dienste/) – Betriebsprotokoll und
   Konfiguration prüfen, bearbeiten und sicher anwenden
8. [**01.08 – Das fragmentierte Archiv**](kapitel-01-linux-grundlagen/workshop-0108-linux-grundlagen-praxistransfer/) – die Linux-Grundlagen
   in einer integrativen Abschlussmission anwenden

Die [Wurzelstruktur](structure.json) bindet das Kapitel ein. Die Reihenfolge
der acht Szenarien wird in der
[Kapitelstruktur](kapitel-01-linux-grundlagen/structure.json) festgelegt.

## Kapitel 02 – Die Nachtleitung: Netzwerke und Dienste in 8 Workshops

In der Nachtstation einer nebligen Hafenstadt empfängst du Nachrichten über
eine stillgelegte Leitung. In acht Workshops untersuchst du IP-Adressen,
Netzwerkwege, Ports, HTTP, Namensauflösung und Dienststörungen. Du lernst,
technische Befunde zu vergleichen und funktionierende Kommunikation gezielt
nachzuweisen.

Vorausgesetzt werden die Linux-Grundlagen aus Kapitel 01. Die Inhalte sind
vollständig ausgearbeitet und als illustrierte Release Candidates eingebunden.
Die praktische Killercoda-Abnahme steht noch aus.

1. [**02.01 – Das Rufzeichen der Nachtstation**](kapitel-02-netzwerke-und-dienste/01-rufzeichen-der-nachtstation/) – Übernimm die Nachtstation und überprüfe ihre widersprüchliche Schichtübergabe. Unterscheide Benutzername und Hostname, ordne Schnittstellen ihre IPv4-Adressen zu und berichtige das Stationsregister.
2. [**02.02 – Der Weg über die Dächer**](kapitel-02-netzwerke-und-dienste/02-weg-ueber-die-daecher/) – Eine Nachricht soll den Hafen erreichen. Untersuche IPv4-Subnetze, Gateways und Linux-Routen und prüfe mit Ping, welche Ziele tatsächlich antworten.
3. [**02.03 – Wer lauscht auf Leitung Zwei?**](kapitel-02-netzwerke-und-dienste/03-wer-lauscht-auf-leitung-zwei/) – Leitung Zwei gilt als stillgelegt, doch ein Empfänger wartet auf Verbindungen. Ordne TCP- und UDP-Endpunkte ihren Prozessen zu und unterscheide Empfangsbereitschaft von aufgebauten Verbindungen.
4. [**02.04 – Das offene Fenster**](kapitel-02-netzwerke-und-dienste/04-das-offene-fenster/) – Richte einen separaten HTTP-Prüfdienst ein. Vergleiche Loopback, konkrete IPv4-Bindung und Wildcard und teste den Zugriff aus der Nachtstation und vom Hafenrelais.
5. [**02.05 – Meldung an Xebico**](kapitel-02-netzwerke-und-dienste/05-meldung-an-xebico/) – Morgan erwartet eine Meldung an Xebico. Untersuche HTTP-Anfragen und Antworten, unterscheide Verbindungs- und Anwendungsfehler und übermittle den dokumentierten Auftrag mit POST.
6. [**02.06 – Der Name im Register**](kapitel-02-netzwerke-und-dienste/06-der-name-im-register/) – Die Gegenstelle antwortet per IP-Adresse, aber nicht unter ihrem Namen. Vergleiche DNS und Systemauflösung, korrigiere lokale Namenszuordnungen und prüfe den HTTP-Zugriff erneut.
7. [**02.07 – Störung in der Nachtzentrale**](kapitel-02-netzwerke-und-dienste/07-stoerung-in-der-nachtzentrale/) – Der Nachrichtenbetrieb der Nachtzentrale stockt. Untersuche Dienststatus, Listener und Logs, repariere die Konfiguration und prüfe, ob die Anwendung ihre Aufgabe wieder erfüllt.
8. [**02.08 – Die Nachtleitung**](kapitel-02-netzwerke-und-dienste/08-die-nachtleitung/) – Eine letzte Übertragung bleibt unvollständig. Kombiniere Netzwerk-, Namens- und Dienstdiagnose, stelle die Kommunikationskette wieder her und rufe die abschließende Nachricht ab.

Versionen und offene Arbeiten stehen in der
[Kapitelübersicht](kapitel-02-netzwerke-und-dienste/README.md).

## Repository-Struktur

Jedes Szenario besitzt eine `index.json` mit den Killercoda-Metadaten sowie
Markdown-Dateien für Einführung, Lernschritte, Aufgabe, Lösung und Abschluss.
Die zugehörigen Setup- und Prüfskripte bereiten die Übungsumgebung vor und
validieren die Ergebnisse.

```text
.
├── structure.json
├── README.md
├── kapitel-01-linux-grundlagen/
│   ├── structure.json
│   ├── workshop-0101-terminal-sicher-bedienen/
│   ├── workshop-0102-navigation-und-pfade/
│   ├── workshop-0103-dateien-und-verzeichnisse/
│   ├── workshop-0104-dateien-kopieren-und-sicher-loeschen/
│   ├── workshop-0105-dateirechte-und-ausfuehrbarkeit/
│   ├── workshop-0106-serverressourcen-untersuchen/
│   ├── workshop-0107-prozesse-und-dienste/
│   └── workshop-0108-linux-grundlagen-praxistransfer/
└── kapitel-02-netzwerke-und-dienste/
    ├── structure.json
    ├── 01-rufzeichen-der-nachtstation/
    ├── 02-weg-ueber-die-daecher/
    ├── 03-wer-lauscht-auf-leitung-zwei/
    ├── 04-das-offene-fenster/
    ├── 05-meldung-an-xebico/
    ├── 06-der-name-im-register/
    ├── 07-stoerung-in-der-nachtzentrale/
    └── 08-die-nachtleitung/
```

> **Status: Kapitel 01 abgeschlossen**
>
> Alle acht Workshops sind ausgearbeitet, technisch geprüft und in der
> vorgesehenen Reihenfolge veröffentlicht. Kapitel 02 ist inhaltlich vollständig
> und illustriert; seine praktische Killercoda-Abnahme steht noch aus.
