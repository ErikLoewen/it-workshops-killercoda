# Der Blick vom Hafenrelais

> **Fortschritt:** Abschnitt 3 von 5 · `██████░░░░` · 60 %

![Ein beleuchtetes Telegraphenrelais am nebligen Hafen.](./assets/0204-04-hafenrelais.webp)

Der Prüfdienst antwortet innerhalb der Nachtstation. Morgan möchte allerdings wissen, ob er auch vom Hafenrelais aus erreichbar ist.

Der Dienst aus dem vorherigen Schritt muss noch laufen.

## Was vermutest du?

Probiere gedanklich drei Anfragen aus. Der Server läuft weiterhin auf `127.0.0.1:4280`. Welche Anfragen werden die Datei liefern?

| Ausgangsort des Clients | Zieladresse |
|---|---|
| Nachtstation | `127.0.0.1` |
| Nachtstation | `10.26.1.10` |
| Hafenrelais | `10.26.1.10` |

Überlege zuerst und überprüfe dann deine Vermutung.

## Ein anderer Client-Kontext

In einem isolierten Lab gibt es einen eigenen Netzwerkbereich für das Hafenrelais. Dort verweist `127.0.0.1` auf das Hafenrelais selbst, nicht auf die Nachtstation.

Das Übungswerkzeug **hafen-curl** führt eine echte `curl`-Anfrage im Netzwerk des Hafenrelais aus. Es ist kein allgemeiner Linux-Befehl. Die erlaubten Ziele sind auf die beiden HTTP-Prüfdienste dieses Labs beschränkt. Es verwendet bereits die notwendigen Timeouts und keinen HTTP-Proxy.

`hafen-curl http://10.26.1.10:4280/status.txt`{{exec}}

## Dein Auftrag

1. Prüfe den Listener des Prüfdienstes mit dem bekannten Befehl.
2. Sende von der Nachtstation selbst eine HTTP-Anfrage an ihre Netzwerkadresse, nicht an Loopback.
3. Vergleiche das Ergebnis mit der Anfrage vom Hafenrelais und mit der erfolgreichen Loopback-Anfrage aus Schritt 2.

Welche Adresse nimmt der Dienst an? Was hat sich am Netzwerkweg geändert?

<details>
<summary>Hinweis 1 – Konzept</summary>

Der Prozess läuft, aber der Listener nimmt möglicherweise nur Anfragen an eine bestimmte lokale Zieladresse an.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

`ss -ltnp`, `curl` und `hafen-curl`. Eine Anfrage aus Sicht des Hafenrelais benötigt `hafen-curl`.
</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Nutze denselben Port und dieselbe Ressource wie zuvor. Ersetze bei der lokalen `curl`-Anfrage nur die Zieladresse `127.0.0.1` durch `10.26.1.10`.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ss -ltnp
curl --max-time 3 http://127.0.0.1:4280/status.txt
curl --max-time 3 http://10.26.1.10:4280/status.txt
hafen-curl http://10.26.1.10:4280/status.txt
```

Die erste HTTP-Anfrage liefert den erwarteten Text. Die beiden Anfragen an `10.26.1.10` schlagen im vorbereiteten Netz fehl, typischerweise mit `Failed to connect` oder `Connection refused`. Der TCP-Listener steht weiterhin auf `127.0.0.1:4280`.
</details>

## Warum ist das so?

Die Nachtstation besitzt sowohl die Loopback-Adresse `127.0.0.1` als auch die Netzwerkadresse `10.26.1.10`. Der Dienst lauscht aber ausschließlich an Loopback.

Darum kann selbst ein Client innerhalb der Nachtstation diesen Listener nicht über `10.26.1.10` erreichen. Die Anfrage vom Hafenrelais ist aus demselben Grund nicht erfolgreich.

![Der HTTP-Dienst lauscht an 127.0.0.1:4280. Der lokale Client erreicht ihn über Loopback, die Anfrage des Hafenrelais an 10.26.1.10:4280 scheitert.](./assets/0204-03-loopback-bindung.webp)

Eine fehlgeschlagene Verbindung allein beweist diese Ursache nicht. Auch ein falscher Port, ein Filter oder ein nicht laufender Dienst können ähnliche Symptome erzeugen. In unserem Lab stützen der Listener-Befund und die erfolgreiche Loopback-Anfrage gemeinsam die Diagnose.

**Erkläre:** Warum erreicht das Hafenrelais den Prüfdienst nicht, obwohl der Netzwerkweg funktioniert und der Prozess läuft?
