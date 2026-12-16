# Der Leitungsplan

Die Nachtstation ist mit dem Dachrelais verbunden. Das Dachrelais besitzt einen Anschluss an ein zweites Netz, in dem das Hafenrelais liegt.

Ein **Router** leitet IP-Pakete zwischen Netzwerken weiter. Als **Gateway** dient hier die Adresse des Routers, an die die Nachtstation Pakete für Ziele außerhalb ihres direkt verbundenen Netzes übergibt.

## Neuer Befehl: ip route

`ip route`{{exec}}

Linux zeigt seine IPv4-Routingtabelle. Der Befehl in dieser Form verändert keine Einstellungen.

Eine gekürzte Ausgabe aus der vorgesehenen Lab-Topologie:

```text
default via 10.26.1.1 dev dach0
10.26.1.0/24 dev dach0 proto kernel scope link src 10.26.1.10
```

| Bestandteil | Bedeutung |
|---|---|
| 10.26.1.0/24 | Zielnetz der direkt verbundenen Route |
| default | Ausweichroute, wenn keine spezifischere passende Route existiert |
| via 10.26.1.1 | Adresse des nächsten Gateways |
| dev dach0 | Ausgangsschnittstelle |
| src 10.26.1.10 | Bevorzugte Quelladresse dieser Route |

Der Rechner sendet Pakete für direkt verbundene Ziele über die zugehörige Schnittstelle, ohne sie erst an ein Gateway weiterzugeben. Für andere Ziele verwendet er in diesem Lab die Standardroute. Ein Gateway ist nicht automatisch ein Zugang zum Internet.

## Dein Auftrag

Führe den Befehl erneut selbst aus. Ermittle anhand der tatsächlichen Ausgabe das direkt verbundene Netz, die Ausgangsschnittstelle und die Standard-Gateway-Adresse.

Überlege: Muss ein Paket mit dem Ziel 10.26.1.1 zuerst über einen zusätzlichen Router weitergeleitet werden?

<details>
<summary>Hinweis 1 – Welche Route?</summary>

Vergleiche das Ziel mit dem direkt verbundenen Netz.

</details>

<details>
<summary>Hinweis 2 – Was steht in der Routingtabelle?</summary>

Die Zeile mit default nennt das Gateway. Die Zeile ohne via zum direkt verbundenen Netz nennt das Interface.

</details>

<details>
<summary>Hinweis 3 – Ausgabestelle</summary>

Suche hinter via die Gateway-Adresse und hinter dev den Schnittstellennamen.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ip route
```

Das direkt verbundene Netz ist 10.26.1.0/24, die Schnittstelle dach0 und das Standard-Gateway 10.26.1.1. Das Gateway liegt selbst im direkt verbundenen Netz. Für ein Paket an seine eigene Adresse ist kein weiterer Router als nächster Hop notwendig.

</details>
