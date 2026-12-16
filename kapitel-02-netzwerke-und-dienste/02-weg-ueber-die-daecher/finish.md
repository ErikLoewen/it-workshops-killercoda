# Leitung geprüft

Moin, das sieht ordentlich aus.

Du hast deine Netzwerkumgebung untersucht, unterschiedliche IPv4-Subnetze erkannt, die Routenauswahl geprüft und echte ICMP-Echo-Anfragen gesendet. Der CHECK bestätigt die dokumentierten technischen Befunde, nicht deine selbstständige Vorgehensweise.

## Was ist hängen geblieben?

Beantworte die Fragen zuerst aus dem Gedächtnis.

1. Welcher Befehl zeigt die IPv4-Routingtabelle?
2. Was unterscheidet die Zieladresse vom nächsten Hop?
3. Du kannst eine Route ermitteln, erhältst aber keine Ping-Antwort. Muss die Zielstation ausgeschaltet sein?

<details>
<summary>Antworten zur Selbstkontrolle</summary>

1. ip route.
2. Die Zieladresse bezeichnet das beabsichtigte Ziel des IP-Pakets; der nächste Hop ist die Adresse des Routers, an den das Paket in diesem Schritt zur Weiterleitung übergeben wird.
3. Nein. Eine Route ist noch kein Beweis erfolgreicher Übertragung. In unserem Lab ist die Kontrolladresse absichtlich nicht belegt; in anderen Netzen können zum Beispiel ICMP-Filter oder fehlende Rückrouten eine Antwort verhindern.

</details>

Du kannst die gleiche Denkweise später bei Containern verwenden: Zuerst klären, welche Netzwerkumgebung ein Programm verwendet. Dann den Weg und die tatsächliche Kommunikation prüfen.

---

Du legst das Verbindungsprotokoll ab.

Kurz darauf rattert der Empfänger.

```text
NACHTSTATION // MORGAN
DANKE FUER DIE PRUEFUNG.

BITTE LASSEN SIE LEITUNG ZWEI GEOEFFNET.
```

Dein Blick wandert zum Umschalter.

Leitung Zwei ist bereits geöffnet.

**Fortsetzung: 02.03 – Wer lauscht auf Leitung Zwei?**
