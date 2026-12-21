# Die Empfänger der Nachtstation

> **Fortschritt:** Abschnitt 1 von 5 · `██░░░░░░░░` · 20 %

## Wo kommen die Daten an?

Untersuche die vorbereiteten Dienste nur lesend. Ändere keine
Netzwerkeinstellungen und beende keine Dienste.

Im vorherigen Workshop hast du den Weg zum Hafenrelais ermittelt und getestet, ob es auf Ping antwortet. Weißt du dadurch, welches Programm dort Daten entgegennimmt?

Ermittle zunächst mit einem bekannten Befehl die IPv4-Adresse deiner Nachtstation außerhalb von Loopback.

<details>
<summary>Hinweis 1 – Wissen abrufen</summary>

Du suchst die Adresse eines Netzwerkanschlusses.
</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

Verwende `ip address`.
</details>

<details>
<summary>Hinweis 3 – Auswertung</summary>

Suche die Zeile mit `inet` im Abschnitt von `dach0`.
</details>

<details>
<summary>Lösungsweg</summary>

```bash
ip address
```

Die Nachtstation besitzt an der Schnittstelle `dach0` die Adresse `10.26.1.10/24`. Ein Ping kann eine ICMP-Echo-Antwort nachweisen, aber nicht die Funktion einer bestimmten Anwendung.
</details>

## Eine Adresse, mehrere Programme

Ein **Netzwerkdienst** ist eine Funktion, die ein Programm über ein Netzwerk bereitstellt. Ein Webserver stellt beispielsweise Webseiten bereit; ein anderer Dienst könnte Nachrichten empfangen.

Eine IP-Adresse hilft dabei, einen Netzwerkanschluss zu adressieren. Ein **Port** ist eine logische Nummer, mit der Netzwerkkommunikation innerhalb eines Transportprotokolls zugeordnet wird. Ein Port ist keine physische Buchse am Computer.

Vereinfachtes Beispiel (keine Werte deiner Sitzung):

```text
                  192.0.2.10
                       |
        +--------------+--------------+
   TCP-Port 8080  TCP-Port 9000  TCP-Port 9100
     Webdienst    Nachrichtendienst  Statusdienst
```

Die Programme können über dieselbe Adresse unterschiedliche Dienste anbieten. Ein Rechner kann auch mehrere IP-Adressen besitzen.

![Beispiel: Ein Rechner mit IP-Adresse 192.0.2.10 bietet Webdienst auf TCP-Port 8080, Nachrichtendienst auf 9000 und Statusdienst auf 9100 an.](./assets/0203-02-ip-und-ports.webp)

## Zwei Arten der Kommunikation

Ein **Protokoll** legt Regeln fest, nach denen Systeme miteinander kommunizieren. TCP und UDP sind zwei Transportprotokolle.

| TCP | UDP |
|---|---|
| Baut eine Verbindung auf. | Sendet einzelne Datengramme ohne vorherigen TCP-artigen Verbindungsaufbau. |
| Überträgt einen geordneten, zuverlässigen Datenstrom oder meldet einen Verbindungsfehler. | Garantiert selbst weder Zustellung noch Reihenfolge. |

![TCP baut eine Verbindung auf und bestätigt Datenempfang. UDP sendet einzelne Datengramme ohne vorherigen Verbindungsaufbau und ohne eigene Empfangsbestätigung.](./assets/0203-03-tcp-und-udp.webp)

Das Schaubild vereinfacht die TCP-Empfangsbestätigungen; sie müssen nicht für jedes einzelne Segment separat erfolgen.

TCP und UDP besitzen getrennte Portnummernbereiche. Ein TCP- und ein UDP-Endpunkt können daher dieselbe Nummer an derselben IP-Adresse verwenden.

**Was vermutest du?** Kann die Nachtstation mehrere TCP-Dienste unter derselben IP-Adresse bereitstellen? Begründe deine Antwort, bevor du weitergehst.

<details>
<summary>Selbstkontrolle</summary>

Ja. Unterschiedliche TCP-Ports an derselben Adresse können unterschiedlichen Diensten zugeordnet werden. Die IP-Adresse allein bezeichnet nicht einen bestimmten Dienst.
</details>
