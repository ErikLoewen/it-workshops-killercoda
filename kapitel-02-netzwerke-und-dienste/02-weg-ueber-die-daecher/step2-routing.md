# Der Leitungsplan

> **Fortschritt:** Abschnitt 2 von 5 · `████░░░░░░` · 40 %

In der Geschichte ist ein **Relais** eine Zwischenstation, die Nachrichten weiterleitet. Das Hafenrelais ist unser Prüfziel. Das Dachrelais übernimmt im Linux-Übungsnetz eine besondere Aufgabe: Es verbindet zwei getrennte Netzwerke.

```text
       Netzwerk 10.26.1.0/24
       Nachtstation: 10.26.1.10
            | dach0
            |
       +----+-----------------+
       | Dachrelais (Router)  |
       | oben:  10.26.1.1     |
       | unten: 10.26.2.1     |
       +----+-----------------+
            |
       Hafenrelais: 10.26.2.20
       Netzwerk 10.26.2.0/24
```

Ein **Router** ist ein Gerät oder System, das Daten zwischen unterschiedlichen Netzwerken weiterleitet. Das Dachrelais hat deshalb in jedem der beiden Netze eine eigene IP-Adresse.

Ein **Gateway** ist hier die Gegenstelle, über die du ein anderes Netzwerk erreichen kannst. Für die Nachtstation ist das die ihr zugewandte Adresse des Dachrelais, `10.26.1.1`.

Daten werden im Netzwerk in kleinen Einheiten, den **Paketen**, übertragen. Linux verwendet eine **Route**, also eine Regel, um zu entscheiden, wohin es ein Paket schickt. Alle diese Regeln stehen in der **Routingtabelle**.

![Das Dachrelais verbindet zwei Subnetze. Links die Nachtstation 10.26.1.10 über dach0 mit dem Gateway 10.26.1.1, rechts der Routeranschluss 10.26.2.1 mit dem Hafenrelais 10.26.2.20.](./assets/0202-04-router-und-gateway.webp)

## Den Weg nachschlagen

Mit diesem Befehl zeigst du die Routingtabelle an. Er verändert nichts:

`ip route`{{exec}}

Eine typische, gekürzte Ausgabe sieht so aus:

```text
default via 10.26.1.1 dev dach0
10.26.1.0/24 dev dach0 proto kernel scope link src 10.26.1.10
```

So liest du die beiden Zeilen:

- `default via 10.26.1.1`: Der Standardweg führt über das Dachrelais, wenn keine passendere Route vorhanden ist. Das ist unsere **Standardroute**.
- `10.26.1.0/24 dev dach0`: Dieses Netzwerk ist direkt über den Anschluss `dach0` erreichbar, ohne einen Router zur Weiterleitung zu benötigen.

Merke dir zunächst `via` (über welches Gateway?) und `dev` (über welchen Netzwerkanschluss?). Die übrigen Angaben brauchst du hier noch nicht. Ein Gateway kann Netze verbinden, ohne Zugang zum Internet zu haben.

## Dein Auftrag

Führe `ip route` selbst aus und finde in deiner Ausgabe:

1. Das direkt verbundene Netzwerk.
2. Den Namen des Anschlusses, über den Linux Daten dorthin sendet.
3. Die Adresse des Standard-Gateways.

Überlege: Braucht die Nachtstation einen weiteren Router, um das Dachrelais selbst unter `10.26.1.1` zu erreichen?

<details>
<summary>Hinweis 1 – Welche Adresse gehört wohin?</summary>

Vergleiche die ersten drei Zahlen des Ziels mit dem eigenen /24-Netz.

</details>

<details>
<summary>Hinweis 2 – Welcher Befehl?</summary>

Zeige die Routingtabelle mit `ip route` an.

</details>

<details>
<summary>Hinweis 3 – Welche Wörter sind wichtig?</summary>

`default via` zeigt den Standardweg; `dev` nennt den Anschluss.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ip route
```

Dein direkt verbundenes Netz ist `10.26.1.0/24`, dein Anschluss `dach0`. Das Standard-Gateway hat die Adresse `10.26.1.1`. Es liegt selbst im selben Subnetz wie die Nachtstation. Für die Kommunikation mit dieser Adresse ist daher kein weiterer Router zur Weiterleitung nötig.

</details>
