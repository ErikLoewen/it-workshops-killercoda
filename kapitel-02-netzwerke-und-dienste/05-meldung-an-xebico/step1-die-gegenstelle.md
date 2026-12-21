# Die Gegenstelle

> **Fortschritt:** Abschnitt 1 von 5 · `██░░░░░░░░` · 20 %

Morgans Übermittlungsauftrag liegt bereit. Bevor du eine Meldung verschickst, prüfst du den bekannten Leitungsweg.

Die Gegenstelle ist bereits vorbereitet. Verändere weder die
Netzwerkeinstellungen noch den Empfänger von Leitung Zwei.

`cat uebermittlungsauftrag.txt`{{exec}}

Für die HTTP-Kommunikation ist eine Adresse des Hafenrelais vorgesehen. Die Nachtstation und das Hafenrelais liegen weiterhin in zwei unterschiedlichen /24-Netzen:

```text
Nachtstation        Dachrelais           Hafenrelais
dach0               nacht0
10.26.1.10/24 ----- 10.26.1.1/24
                    hafen0               relais0
                    10.26.2.1/24 ------- 10.26.2.20/24
                                         10.26.2.26/24
```

![Nachtstation 10.26.1.10 über Dachrelais 10.26.1.1 und 10.26.2.1 zum HTTP-Endpunkt 10.26.2.26:4282 in zwei Subnetzen.](./assets/0205-02-kommunikationsweg.webp)

Die Anwendung für Xebico wartet unter `10.26.2.26` auf TCP-Port `4282`. Leitung Zwei bleibt ein separater TCP-Empfänger an `127.0.0.1:4272`. Er ist kein HTTP-Server.

## Dein Auftrag

Ermittle die Zieladresse aus dem Auftrag. Prüfe, welche Route Linux wählt und ob das Ziel drei ICMP-Echo-Anfragen beantwortet.

Welche IPv4-Adresse verwendet deine Nachtstation als Quelle, und über welches Gateway führt der Weg?

<details>
<summary>Hinweis 1 – Konzept</summary>

Du suchst den ausgewählten Leitungsweg und eine tatsächliche ICMP-Antwort.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

Verwende `ip route get` und `ping`.
</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Ergänze die Zieladresse aus dem Übermittlungsauftrag. Begrenze `ping` wie gewohnt auf drei Versuche mit kurzer Wartezeit.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ip route get 10.26.2.26
ping -n -c 3 -W 1 10.26.2.26
```

Erwartet: `via 10.26.1.1 dev dach0 src 10.26.1.10`. Die Gegenstelle sollte drei ICMP-Echo-Antworten liefern. Falls nicht, prüfe die Zieladresse; bei erneutem Fehlschlag melde dich bei der Kursleitung.
</details>

**Was vermutest du?** Beweist ein erfolgreicher Ping bereits, dass du eine Meldung über HTTP senden kannst?

<details>
<summary>Selbstkontrolle</summary>

Nein. Ping prüft ICMP. Ob der TCP-Port erreichbar ist und die richtige Anwendung antwortet, kannst du erst durch eine passende Anfrage feststellen.
</details>
