# Leitung Zwei

> **Navigation:** 5 von 5 Abschnitten. Der Workshop ist erst nach bestandenem Abschluss-CHECK abgeschlossen.

Der Empfangsdienst ist tatsächlich in Betrieb. Das Dienstprotokoll entspricht dem beobachteten Netzwerkzustand.

## Was ist hängen geblieben?

Beantworte zuerst aus dem Gedächtnis:

1. Was unterscheidet eine IP-Adresse von einem Port?
2. Welcher Befehl zeigt TCP-Listener und Prozessinformationen?
3. Was unterscheidet LISTEN von ESTAB?
4. Ein Server antwortet auf Ping, aber ein Programm kann keine Verbindung zu seinem Webdienst herstellen. Was würdest du als Nächstes auf dem Server untersuchen?

<details>
<summary>Antworten zur Selbstkontrolle</summary>

1. Die IP-Adresse dient der Adressierung eines Netzwerkanschlusses. Der Port hilft bei der Zuordnung der Kommunikation im verwendeten Transportprotokoll.
2. `ss -ltnp`.
3. `LISTEN` bezeichnet einen wartenden TCP-Endpunkt, `ESTAB` eine aufgebaute TCP-Verbindung. Kein Zustand allein beweist, dass gerade Nutzdaten fließen.
4. Mit `ss` prüfen, ob der betreffende TCP-Dienst überhaupt lauscht, auf welchem Port und mit welchem Prozess. Ein erfolgreicher Ping allein beweist keinen funktionierenden Webdienst.
</details>

Auch bei Docker wirst du später zwischen einem laufenden Prozess, seinem Listener und einer funktionierenden Verbindung unterscheiden.

---

Du legst das Protokoll neben die Unterlagen der Nachtstation.

`127.0.0.1`.

Diese Adresse kommt dir bekannt vor. Im Übergabeprotokoll war sie fälschlicherweise als Gegenstation vermerkt. Jetzt steht sie wieder vor dir, diesmal als lokaler Endpunkt des Empfangsdienstes.

Du weißt noch nicht, woher die Nachrichten stammen. Zum Zeitpunkt deiner Untersuchung war keine TCP-Verbindung zu diesem Listener aufgebaut.

Der Empfänger beginnt zu rattern.

```text
NACHTSTATION // MORGAN
BITTE PRUEFEN SIE LEITUNG ZWEI
VOM HAFENRELAIS AUS.
```

Du blickst zum Fenster.

![Blick aus der Telegraphenstation auf die nächtliche, nebelverhangene Hafenstadt.](./assets/0203-07-blick-zum-hafen.webp)

**Fortsetzung: 02.04 – Das offene Fenster**
