# Musterlösung – 02.03

Interne Trainerreferenz; nicht in index.json verlinkt.

1. ip address: dach0 besitzt 10.26.1.10/24; Loopback 127.0.0.1. Ping prüft ICMP, nicht einen bestimmten Dienst.
2. ss -ltn: drei TCP-Listener, Archiv 10.26.1.10:4101.
3. `ps aux` zeigt die Prozessübersicht. Mit `ps aux | grep archivdienst.py` den Python-Prozess suchen, den möglichen `grep`-Treffer ignorieren und die PID ablesen. Bei `ss -ltnp` dieselbe PID suchen: Archivdienst an `10.26.1.10:4101`. Die PID ist dynamisch. Optional liefert `ps -fp 1234` Details; `1234` durch die tatsächliche PID ersetzen.
4. ss -tan: Archiv LISTEN und ESTAB; Gegenstelle 10.26.2.20 mit dynamischem Port. ss -lun: UDP 10.26.1.10:4101, UNCONN. Kein TCP-Verbindungsaufbau für UDP.
5. Die drei Teilaufgaben der Challenge verbinden Register, Prozesssuche, Netzwerkbefund und Dokumentation:

```bash
cd ~/nachtstation
cat dienstregister.txt
ps aux | grep leitung-zwei.py
```

Das Register nennt `leitung-zwei.py`. Die PID des Python-Prozesses ablesen; `grep` und mögliche startende `runuser`-Prozesse sind nicht der Dienst.

```bash
ss -ltnp
```

Dieselbe PID hinter `pid=` suchen. Aus dieser Listener-Zeile lokale IPv4-Adresse und Port ablesen. `-t` wählt das Protokoll TCP.

```bash
ss -tan
```

Den vollständigen lokalen Endpunkt mit den `ESTAB`-Zeilen vergleichen. Nur eine Verbindung an genau dieser lokalen Adresse samt Port zählt.

```bash
nano dienstprotokoll.txt
```

Erwartete Fassung im regulären Ausgangszustand:

```text
Dienst: leitung-zwei.py
Protokoll: tcp
Lokale IPv4-Adresse: 127.0.0.1
Port: 4272
PID: (tatsächliche Prozessnummer)
TCP-Verbindung (ESTAB): nein
```

Den PID-Platzhalter durch die Nummer aus der eigenen Sitzung ersetzen, ohne Klammern. Den Verbindungszustand aus der tatsächlichen Ausgabe übernehmen. Mit Strg+O speichern, den Dateinamen mit Enter bestätigen und Nano mit Strg+X verlassen.

```bash
cat dienstprotokoll.txt
```

Die gespeicherten Werte kontrollieren und anschließend **CHECK** ausführen.

Der zweite Loopback-Listener 127.0.0.1:4102 gehört zu stationsdienst.py, ebenso der UDP-Endpunkt. Die Prozesszuordnung ist notwendig. CHECK vergleicht den tatsächlichen Listener, dynamische PID und aktuelle ESTAB-Beobachtung mit der Datei. Sollte eine Verbindung zum Ziel tatsächlich aufgebaut sein, ist ja bei diesem Feld richtig; im regulären unangetasteten Lab ist nein vorgesehen. Der CHECK verändert nichts. Beliebige Editoren und Feldreihenfolgen sind erlaubt.

Listener beweist Empfangsbereitschaft, nicht tatsächliche Kommunikation oder Herkunft früherer Nachrichten. Die fiktionale Nachricht im Finish motiviert die nächste Untersuchung. Keine Flag.
