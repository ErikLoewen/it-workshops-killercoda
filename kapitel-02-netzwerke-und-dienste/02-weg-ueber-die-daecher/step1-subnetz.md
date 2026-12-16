# Die eigene Station

Moin. Fangen wir mit dem an, was du schon kennst.

## Dein Auftrag

Finde selbstständig heraus, unter welchem Benutzerkonto du arbeitest und wo du dich befindest. Lies die vorbereitete Datei `leitungsplan.txt`. Untersuche anschließend die Netzwerkschnittstellen der Nachtstation und ermittle ihre IPv4-Adresse außerhalb von Loopback, diesmal **einschließlich** des Teils hinter dem Schrägstrich.

<details>
<summary>Hinweis 1 – Vorwissen</summary>

Du suchst die Identität des Benutzers, deinen Arbeitsordner sowie eine Adresse, die nicht zur Loopback-Schnittstelle gehört.

</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

Verwende `whoami`, `pwd`, `cat` und `ip address`.

</details>

<details>
<summary>Hinweis 3 – Ausgabestelle</summary>

Achte auf die Zeile mit inet innerhalb des Schnittstellenabschnitts, der nicht mit LOOPBACK gekennzeichnet ist.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
whoami
pwd
cat leitungsplan.txt
ip address
```

Du arbeitest als telegrafist in /home/telegrafist/nachtstation. Die Schnittstelle dach0 besitzt die Adresse 10.26.1.10/24. Loopback führt weiterhin zur eigenen Netzwerkumgebung.

</details>

## Was bedeutet /24?

Die Präfixlänge gibt an, wie viele führende Bits einer IPv4-Adresse den Netzwerkanteil bilden. Bei **/24** sind das die ersten drei Zahlen der Adresse. Die letzte Zahl gehört zum Hostanteil.

| Adresse | Zugehöriges IPv4-Netzwerk |
|---|---|
| 10.26.1.10/24 | 10.26.1.0/24 |
| 10.26.1.1/24 | 10.26.1.0/24 |
| 10.26.2.20/24 | 10.26.2.0/24 |

Die Netzwerkadresse bezeichnet das gesamte Netz, nicht einen einzelnen Rechner. Bei einem gewöhnlichen /24-Netz ist die Adresse mit .0 die Netzadresse und die mit .255 die Broadcastadresse. Heute berechnen wir keine anderen Präfixlängen.

## Was vermutest du?

Befinden sich die Nachtstation (10.26.1.10/24) und das Hafenrelais (10.26.2.20/24) im selben IPv4-Subnetz? Begründe, welche Teile der Adressen du verglichen hast.

<details>
<summary>Selbstkontrolle</summary>

Nein. Bei /24 müssen die ersten drei Zahlen für dasselbe Subnetz übereinstimmen. Hier unterscheiden sich 10.26.1 und 10.26.2.

</details>

Nun wissen wir, wo wir uns befinden. Aber wie erreicht eine Nachricht das andere Netzwerk?
