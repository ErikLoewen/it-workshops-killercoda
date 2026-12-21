# Bereit oder bereits verbunden?

> **Fortschritt:** Abschnitt 4 von 5 · `████████░░` · 80 %

Ein Listener wartet auf eingehende TCP-Verbindungen. Ob schon eine Verbindung aufgebaut wurde, ist eine andere Frage.

`ss -tan`{{exec}}

`-a` zeigt in dieser Kombination auch lauschende und verbundene TCP-Endpunkte.

| Zustand | Bedeutung |
|---|---|
| `LISTEN` | Der Endpunkt wartet auf eingehende TCP-Verbindungen. |
| `ESTAB` | Eine TCP-Verbindung zwischen zwei Endpunkten ist aufgebaut. |

![LISTEN: Ein TCP-Listener wartet auf Verbindungen. ESTAB: Eine TCP-Verbindung zwischen zwei Endpunkten ist aufgebaut.](./assets/0203-05-listen-und-estab.webp)

Ein Dienst kann auf weitere Verbindungen warten, obwohl bereits eine besteht. Deshalb kann derselbe lokale Port mehrmals vorkommen. Bei einer aufgebauten Verbindung zeigt `Peer Address:Port` den anderen Endpunkt.

## Dein Auftrag

Untersuche Port `4101`. Findest du zusätzlich zu `LISTEN` eine Zeile mit `ESTAB`? Welche IP-Adresse steht bei dieser Zeile in `Peer Address:Port`?

Betrachte anschließend UDP:

`ss -lun`

`-u` wählt UDP. Der vorbereitete UDP-Endpunkt wird als `UNCONN` angezeigt; das ist kein TCP-`LISTEN`-Zustand. UDP benötigt keinen TCP-artigen Verbindungsaufbau.

Finde auch hier die Portnummer 4101. Warum kann dieselbe Nummer für beide Protokolle verwendet werden?

<details>
<summary>Hinweis 1 – Konzept</summary>

Trenne Empfangsbereitschaft und eine aufgebaute Verbindung. Vergleiche TCP und UDP anhand ihrer eigenen Zustände.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

`ss -tan` für TCP und `ss -lun` für UDP.
</details>

<details>
<summary>Hinweis 3 – Auswertung</summary>

Suche bei TCP die Zeilen mit derselben lokalen Adresse und demselben Port `4101`. Lies bei `ESTAB` die Peer-IP vor dem letzten Doppelpunkt. Suche dann im UDP-Ergebnis nach Port `4101`.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ss -tan
ss -lun
```

Der Archivdienst sollte auf `10.26.1.10:4101` lauschen und zusätzlich eine vorbereitete TCP-Verbindung zum Hafenrelais `10.26.2.20` besitzen. Dessen Portnummer kann variieren. UDP `10.26.1.10:4101` ist ein eigener Endpunkt. TCP und UDP nutzen getrennte Portnummernbereiche.

`ESTAB` bedeutet nicht, dass gerade Nutzdaten übertragen werden. Die Peer-Adresse identifiziert auch keinen Menschen.
</details>

Wenn die vorbereitete Verbindung fehlt, wiederhole die Anzeige einmal. Bleibt sie aus, melde den technischen Fehler. Beende keine Prozesse und baue keine eigene Verbindung auf.
