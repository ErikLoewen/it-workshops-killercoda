# Wer fragt, wer antwortet?

> **Fortschritt:** Abschnitt 1 von 5 · `██░░░░░░░░` · 20 %

Das Hafenrelais soll den neuen Prüfdienst später erreichen können. Zunächst kontrollierst du, ob das bekannte Netzwerk noch funktioniert.

## Dein erster Auftrag

Ermittle die IPv4-Adresse der Nachtstation außerhalb von Loopback, den Weg zum Hafenrelais `10.26.2.20` und prüfe mit drei ICMP-Echo-Anfragen, ob das Hafenrelais antwortet. Suche außerdem den TCP-Listener von Leitung Zwei auf Port `4272`.

Nutze dafür deine Kenntnisse aus den letzten Workshops. Ändere keine
Netzwerkeinstellungen und lass Leitung Zwei unverändert.

<details>
<summary>Hinweis 1 – Konzept</summary>

Du suchst die eigene Adresse, die ausgewählte Route, eine mögliche ICMP-Antwort und einen wartenden TCP-Endpunkt.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

`ip address`, `ip route get`, `ping` und `ss` helfen dir.
</details>

<details>
<summary>Hinweis 3 – Auswertung</summary>

Suche `inet` bei `dach0`, `via` und `dev` in der Route sowie die empfangenen Echo-Antworten. Lies beim TCP-Listener die lokale Adresse und den Port ab.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ip address
ip route get 10.26.2.20
ping -n -c 3 -W 1 10.26.2.20
ss -ltnp
```

`dach0` hat die Adresse `10.26.1.10/24`. Linux wählt das Dachrelais `10.26.1.1` als nächsten Hop. Der Ping sollte Antworten liefern. Leitung Zwei lauscht auf `127.0.0.1:4272`; die PID kann variieren. Melde einen fehlenden vorbereiteten Dienst oder Netzwerkfehler der Kursleitung.
</details>

## Client und Server

Ein **Server** stellt eine Funktion bereit, zum Beispiel den Abruf einer Datei. Ein **Client** verwendet diese Funktion, indem er eine Anfrage sendet. Der Server verarbeitet die Anfrage und liefert gegebenenfalls eine Antwort.

![Ein Client sendet eine Anfrage an den Server, der eine Antwort zurücksendet.](./assets/0204-02-client-und-server.webp)

```text
Client              Server
   | ---- Anfrage ----> |
   | <---- Antwort ---- |
```

Das sind Rollen von Programmen, nicht zwingend verschiedene Computer. Ein Client und ein Server können auf demselben Rechner laufen. Sie können aber auch in unterschiedlichen Netzwerken stehen.

Hier laufen beide später zunächst in der Nachtstation. Anschließend wechseln wir mit dem Client ins Hafenrelais.

```text
Nachtstation        Dachrelais           Hafenrelais
dach0               nacht0
10.26.1.10/24 ----- 10.26.1.1/24
                    hafen0               relais0
                    10.26.2.1/24 ------- 10.26.2.20/24
                                         10.26.2.26/24
```

In dieser Übung sind das drei isolierte Netzwerkumgebungen auf einer VM. Das Hafenrelais besitzt eine zweite Adresse; für unsere Client-Anfragen verwenden wir `10.26.2.20` als Ausgangsadresse.

**Was vermutest du?** Beweist die erfolgreiche ICMP-Antwort bereits, dass du vom Hafenrelais aus eine Datei eines bestimmten HTTP-Dienstes abrufen könntest?

<details>
<summary>Selbstkontrolle</summary>

Nein. Ping prüft ICMP, nicht den gewünschten TCP-Listener oder die Funktion eines HTTP-Dienstes. Dazu müssen wir den Dienst selbst anfragen.
</details>
