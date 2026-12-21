# Antwort vom Dachrelais

> **Fortschritt:** Abschnitt 4 von 5 · `████████░░` · 80 %

Der Leitungsplan sieht ordentlich aus. Aber Papier ist geduldig.

![Oben: Echo-Anfrage und zurückkehrende Echo-Antwort. Unten: gesendete Anfrage ohne empfangene Echo-Antwort; die Ursache bleibt offen.](./assets/0202-06-ping-anfrage-und-antwort.webp)

## Eine Antwort anfordern

Der Befehl `ping` sendet kleine Testpakete an eine IP-Adresse und wartet auf Antworten. Diese Art von Anfrage heißt **ICMP-Echo-Anfrage**. ICMP ist ein Netzwerkprotokoll, das unter anderem solche Tests ermöglicht. Wir müssen seinen Aufbau heute nicht kennen.

Teste zunächst, ob das Dachrelais antwortet:

`ping -n -c 3 -W 1 10.26.1.1`{{exec}}

| Option | Bedeutung |
|---|---|
| `-n` | Adressen als Zahlen anzeigen |
| `-c 3` | Genau drei Anfragen senden |
| `-W 1` | Die Wartezeit auf eine Antwort begrenzen (bei fehlender Antwort hier auf eine Sekunde) |

Bei späteren Tests kannst du dieselben Optionen beibehalten und nur das Ziel ändern. Einen laufenden Ping kannst du mit Strg+C beenden.

## Die Antwort lesen

```text
64 bytes from 10.26.1.1: icmp_seq=1 ttl=64 time=0.052 ms
...
3 packets transmitted, 3 received, 0% packet loss
```

Uns interessiert zunächst vor allem die letzte Zeile:

- `3 packets transmitted`: Drei Anfragen wurden gesendet.
- `3 received`: Drei Echo-Antworten wurden empfangen.
- `0% packet loss`: Keine Anfrage blieb unbeantwortet.

Die gemessenen Antwortzeiten und weitere Angaben können sich unterscheiden. Für unsere Prüfung reicht mindestens eine Echo-Antwort.

## Dein Auftrag

Prüfe nun selbst, ob das Hafenrelais unter `10.26.2.20` antwortet. Sende genau drei Testanfragen. Wie viele Echo-Antworten kommen zurück?

<details>
<summary>Hinweis 1 – Was wird diesmal geprüft?</summary>

Nicht nur der ausgewählte Weg, sondern ob auch eine Antwort von der Zieladresse zurückkommt.

</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

Verwende `ping` und begrenze die Anzahl der Anfragen.

</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Übernimm die Optionen aus dem ersten Test und ersetze die IP-Adresse.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ping -n -c 3 -W 1 10.26.2.20
```

Das Hafenrelais sollte mindestens eine Echo-Antwort liefern. Eine Zahl größer als null bei `received` bedeutet hier, dass eine Antwort zurückgekommen ist.

</details>

## Wenn keine Antwort kommt

Bei `0 received` ist keine Echo-Antwort eingetroffen. Auch eine Fehlermeldung wie `Destination Host Unreachable` ist keine Echo-Antwort vom Ziel.

Vielleicht ist die Adresse unbenutzt, vielleicht ist der Weg unterbrochen oder das Ziel erlaubt keine Ping-Antworten. Daraus allein können wir nicht ableiten, dass ein Computer ausgeschaltet ist. Und selbst ein erfolgreicher Ping verrät uns nicht, ob dort eine bestimmte Anwendung läuft.

Das vorbereitete Hafenrelais unter `10.26.2.20` sollte antworten. Falls nicht, prüfe die Adresse und wiederhole den Test einmal. Bleibt die Antwort aus, kann ein Fehler in der Lab-Vorbereitung vorliegen. Verändere keine Netzwerkeinstellungen.
