# Die eigene Station

> **Fortschritt:** Abschnitt 1 von 5 · `██░░░░░░░░` · 20 %

## Was ist ein Netzwerk?

Ein Netzwerk besteht aus Geräten, die Daten miteinander austauschen können. So bilden beispielsweise dein Computer und andere Geräte im Heimnetz ein Netzwerk.

Eine IPv4-Adresse hilft dabei, Geräte bzw. ihre Netzwerkanschlüsse zu adressieren. Den Netzwerkanschluss (die **Schnittstelle**) und seine Adresse hast du bereits in 02.01 kennengelernt.

## Dein Auftrag

Du arbeitest in einem abgeschlossenen Linux-Übungsnetz. Verwende nur die
angegebenen Testadressen. Untersuche die vorhandenen Verbindungen, aber
ändere keine Netzwerkeinstellungen.

Finde heraus, unter welchem Benutzerkonto du arbeitest und in welchem Ordner du dich befindest. Lies den vorbereiteten Leitungsplan `leitungsplan.txt` und ermittle mit den bekannten Linux-Befehlen deine IPv4-Adresse außerhalb von Loopback. Lies diesmal auch die Zahl hinter dem Schrägstrich ab. Falls ein Schnittstellenname einen Zusatz mit `@` enthält, ist der Teil davor der Name des Anschlusses.

<details>
<summary>Hinweis 1 – Was suche ich?</summary>

Deinen Benutzernamen, den Arbeitsordner, den Inhalt des Leitungsplans und die Adresse des Anschlusses, über den die Nachtstation mit dem Übungsnetz verbunden ist.

</details>

<details>
<summary>Hinweis 2 – Welche Befehle helfen?</summary>

`whoami`, `pwd`, `cat` und `ip address`.

</details>

<details>
<summary>Hinweis 3 – Wo steht die Adresse?</summary>

Suche in der Ausgabe von `ip address` den Anschluss außerhalb von Loopback und dort die Zeile mit `inet`.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
whoami
pwd
cat leitungsplan.txt
ip address
```

Du arbeitest als `telegrafist` in `/home/telegrafist/nachtstation`. Der Anschluss `dach0` hat die IPv4-Adresse `10.26.1.10/24`. Loopback ist weiterhin der Weg zurück zur eigenen Netzwerkumgebung.

</details>

## Was bedeutet die 24?

Schau dir deine Adresse genauer an:

```text
10.26.1     .10          /24
Netzanteil  Hostanteil   Präfixlänge
```

Ein größeres Netzwerk lässt sich in kleinere Bereiche unterteilen. Einen solchen Bereich nennen wir **Subnetz**.

Die Zahl hinter dem Schrägstrich heißt **Präfixlänge**. Sie gibt an, wie viele Bits (binäre Stellen) der IP-Adresse zum Netzwerkanteil gehören. Die Bits musst du jetzt nicht berechnen. Bei `/24` gehören die ersten drei Zahlenblöcke zum Netzwerk; der letzte unterscheidet die Adressen innerhalb dieses Netzes.

| Adresse | Subnetz |
|---|---|
| 10.26.1.10/24 | 10.26.1.0/24 |
| 10.26.1.1/24 | 10.26.1.0/24 |
| 10.26.2.20/24 | 10.26.2.0/24 |

Die ersten beiden Adressen liegen im gleichen Subnetz. Die dritte liegt in einem anderen. Die Adresse `10.26.1.0/24` bezeichnet hier das ganze Subnetz, nicht eine einzelne Station. Andere Präfixlängen betrachten wir heute nicht.

![Im Netz A 10.26.1.0/24 liegen die Adressen 10.26.1.10 und 10.26.1.1; im Netz B 10.26.2.0/24 liegen 10.26.2.1 und 10.26.2.20.](./assets/0202-03-subnetze.webp)

Das Schaubild zeigt zunächst nur, welche Adressen zu welchem Subnetz gehören. Die zwei Adressen mit der Endung .1 gehören tatsächlich zu zwei Anschlüssen desselben Dachrelais, wie du im nächsten Schritt siehst.

## Was vermutest du?

Das Hafenrelais hat die Adresse `10.26.2.20/24`. Liegt es im selben Subnetz wie deine Nachtstation? Welche Zahlen musst du vergleichen?

<details>
<summary>Selbstkontrolle</summary>

Nein. Bei /24 vergleichen wir die ersten drei Zahlenblöcke: 10.26.1 und 10.26.2 sind unterschiedlich.

</details>

Wie erreichen wir nun eine Station in einem anderen Netzwerk?
