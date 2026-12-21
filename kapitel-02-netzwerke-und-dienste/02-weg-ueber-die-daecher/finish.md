# Leitung geprüft

> **Navigation:** 5 von 5 Abschnitten. Der Workshop ist erst nach bestandenem Abschluss-CHECK abgeschlossen.

Die Netzwerkuntersuchung ist abgeschlossen. Du hast gelernt, wie Linux zwischen direkt erreichbaren Zielen und Zielen in anderen Netzwerken unterscheidet. Außerdem hast du den gewählten Weg und die tatsächlichen Antworten getrennt untersucht.

## Was ist hängen geblieben?

Beantworte die Fragen zuerst aus dem Gedächtnis.

1. Warum benötigt die Nachtstation das Dachrelais, um das Hafenrelais zu erreichen?
2. Welcher Befehl zeigt Linux' gewählten Weg zu einer bestimmten IP-Adresse?
3. Was weißt du, wenn eine Route vorhanden ist, aber ein Ping keine Antwort liefert?

<details>
<summary>Antworten zur Selbstkontrolle</summary>

1. Das Hafenrelais liegt in einem anderen Subnetz. Das Dachrelais verbindet beide Netze und leitet die Pakete weiter.
2. `ip route get`, gefolgt von der Zieladresse.
3. Linux kennt einen vorgesehenen Weg, aber im Test kam keine Echo-Antwort zurück. Das beweist keinen ausgeschalteten Rechner. Die Kontrolladresse in diesem Lab ist absichtlich nicht belegt.

</details>

Auch bei Docker-Containern wirst du später zwischen dem vorgesehenen Netzwerkweg und einer tatsächlich funktionierenden Verbindung unterscheiden müssen.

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

![Zwei mechanische Schalter am Telegraphenpult; am zweiten leuchtet die grüne Kontrolllampe.](./assets/0202-08-leitung-zwei.webp)

**Fortsetzung: 02.03 – Wer lauscht auf Leitung Zwei?**
