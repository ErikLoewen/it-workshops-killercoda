# Musterlösung – 02.03

Interne Trainerreferenz; nicht in index.json verlinkt.

1. ip address: dach0 besitzt 10.26.1.10/24; Loopback 127.0.0.1. Ping prüft ICMP, nicht einen bestimmten Dienst.
2. ss -ltn: drei TCP-Listener, Archiv 10.26.1.10:4101.
3. ss -ltnp: PID des Archiv-Listeners ablesen, ps -fp mit dieser PID ausführen. CMD enthält archivdienst.py. PID ist dynamisch.
4. ss -tan: Archiv LISTEN und ESTAB; Gegenstelle 10.26.2.20 mit dynamischem Port. ss -lun: UDP 10.26.1.10:4101, UNCONN. Kein TCP-Verbindungsaufbau für UDP.
5. cat dienstregister.txt; ss -ltnp; PIDs mit ps -fp abfragen, bis leitung-zwei.py identifiziert ist. ss -tan zur Kontrolle des lokalen Endpunkts. nano dienstprotokoll.txt, speichern, cat dienstprotokoll.txt und CHECK.

Erwartete Fassung:

```text
Dienst: leitung-zwei.py
Protokoll: tcp
Lokale IPv4-Adresse: 127.0.0.1
Port: 4272
PID: (tatsächliche Nummer)
TCP-Verbindung (ESTAB): nein
```

Der zweite Loopback-Listener 127.0.0.1:4102 gehört zu stationsdienst.py, ebenso der UDP-Endpunkt. Die Prozesszuordnung ist notwendig. CHECK vergleicht den tatsächlichen Listener, dynamische PID und aktuelle ESTAB-Beobachtung mit der Datei. Sollte eine Verbindung zum Ziel tatsächlich aufgebaut sein, ist ja bei diesem Feld richtig; im regulären unangetasteten Lab ist nein vorgesehen. Der CHECK verändert nichts. Beliebige Editoren und Feldreihenfolgen sind erlaubt.

Listener beweist Empfangsbereitschaft, nicht tatsächliche Kommunikation oder Herkunft früherer Nachrichten. Die fiktionale Nachricht im Finish motiviert die nächste Untersuchung. Keine Flag.
