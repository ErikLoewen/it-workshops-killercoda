# Die Anschlüsse der Nachtstation

> **Fortschritt:** Abschnitt 3 von 5 · `██████░░░░` · 60 %

Gut. Das Rufzeichen stimmt wieder.

Eine Nachrichtenstation braucht allerdings mehr als einen Namen. Sie benötigt Anschlüsse, über die sie kommunizieren kann. Welche davon kennt unser Rechner eigentlich?

## Netzwerkschnittstelle und IP-Adresse

Eine **Netzwerkschnittstelle** ist ein vom Betriebssystem bereitgestellter Anschluss für Netzwerkdaten. Sie kann zu einem physischen Anschluss gehören oder vollständig durch Software bereitgestellt werden.

Einer Schnittstelle können keine, eine oder mehrere IP-Adressen zugeordnet sein. Eine IPv4-Adresse besteht aus vier durch Punkte getrennten Zahlen von 0 bis 255, zum Beispiel `10.0.2.15`.

## Was erwartest du?

Kann ein einzelner Rechner mehrere Schnittstellen und mehrere IP-Adressen besitzen? Überlege kurz, bevor du den neuen Befehl ausführst.

## Neuer Befehl: ip address

`ip address`{{exec}}

Der Befehl zeigt die Schnittstellen und ihre Adressen an. Ohne weitere Argumente verändert er keine Netzwerkeinstellungen. Die Ausgabe ist länger als bei `hostname`.

Hier eine gekürzte, realistische Beispielausgabe – **nicht die Werte deiner Sitzung**:

```text
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 state UNKNOWN
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
    inet6 ::1/128 scope host
2: ens3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 state UP
    link/ether 52:54:00:ab:12:34 brd ff:ff:ff:ff:ff:ff
    inet 10.0.2.15/24 brd 10.0.2.255 scope global ens3
```

| Bestandteil | Bedeutung |
|---|---|
| `lo`, `ens3` | Beginn der jeweiligen Schnittstellenabschnitte |
| `inet` | Kennzeichnet eine IPv4-Adresse |
| `inet6` | Kennzeichnet IPv6; heute nicht unser Thema |
| `10.0.2.15/24` | Adresse `10.0.2.15`, danach die Präfixlänge `/24` |

Die Präfixlänge gibt an, wie viele führende Bits zur Netzwerkkennung gehören. Wie man damit Netzwerke und Wege bestimmt, kommt in 02.02. Für unser Register zählt nur der Adressteil vor `/`.

![Beispielhost mit lo und 127.0.0.1/8 sowie ens3 und 10.0.2.15/24; die Adressen gehören zu unterschiedlichen Schnittstellen.](./assets/0201-netzwerkschnittstellen.webp)

*Schematische Darstellung mit Beispielwerten, keine wörtliche Ausgabe von `ip address`. Der Loopback-Pfeil symbolisiert einen internen Weg; der Pfeil am anderen Interface zeigt einen Netzwerkanschluss, keine nachgewiesene Erreichbarkeit.*

Andere Angaben in der Ausgabe musst du heute nicht auswerten. `UNKNOWN` bei `lo` bedeutet nicht automatisch einen Defekt.

## Deine Station untersuchen

Führe `ip address` diesmal selbst aus. Bestimme die Anzahl der angezeigten Schnittstellenabschnitte und ordne ihre IPv4-Adressen den jeweiligen Abschnitten zu. Nicht jede Schnittstelle muss eine IPv4-Adresse besitzen.

Steht hinter dem Namen ein Zusatz wie `@if12`, ist für das Register nur der Name vor `@` relevant. Die tatsächlichen Namen und Adressen können vom Beispiel abweichen.

Eine zugeordnete Adresse allein beweist noch nicht, dass die Station von außen erreichbar ist.

<details>
<summary>Hinweis 1 – Abschnitte</summary>

Jeder Schnittstellenabschnitt beginnt mit einer Nummer und einem Namen. Die darunter eingerückten Zeilen gehören zu diesem Abschnitt.

</details>

<details>
<summary>Hinweis 2 – IPv4</summary>

Suche die Zeilen mit `inet`, nicht `inet6`. Manche Schnittstellen haben mehrere solcher Zeilen, andere keine.

</details>

<details>
<summary>Hinweis 3 – Zuordnung</summary>

Gehe von einer `inet`-Zeile nach oben bis zum Anfang ihres Abschnitts. Dort steht der Schnittstellenname. Für die spätere Dokumentation nimm nur den Teil der Adresse vor `/`.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ip address
```

Zähle die nummerierten Schnittstellenabschnitte. Notiere gedanklich für jeden Abschnitt den Namen und alle IPv4-Adressen hinter `inet`. Im Beispiel gehört `127.0.0.1` zu `lo` und `10.0.2.15` zu `ens3`. Verwende für deine Station die tatsächlich angezeigten Werte. Das Stationsregister bearbeitest du noch nicht.

</details>

## Kurz nachgedacht

Woran erkennst du, zu welcher Schnittstelle eine IPv4-Adresse gehört?

<details>
<summary>Erklärung zur Selbstkontrolle</summary>

Die Adresse steht in einer `inet`-Zeile innerhalb des Abschnitts ihrer Schnittstelle. Entscheidend ist die Zuordnung, nicht nur die Adresse selbst.

</details>
