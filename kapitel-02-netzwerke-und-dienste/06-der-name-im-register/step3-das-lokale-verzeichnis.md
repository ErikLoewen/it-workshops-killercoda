# Das lokale Verzeichnis

DNS liefert die richtige Adresse. Trotzdem ist die Anfrage über den Namen fehlgeschlagen.

Linux kann Namensinformationen aus verschiedenen Quellen beziehen. Welche Quellen berücksichtigt werden, bestimmt unter anderem der Name Service Switch (NSS). getent fragt diese Systemauflösung ab.

`getent hosts status.xebico.example`{{exec}}

Erwartet:

```text
10.26.2.20 status.xebico.example
```

Die erste Spalte ist die ermittelte Adresse. Vergleiche sie mit dem DNS-Befund. Bei einem unbekannten Namen kann getent ohne Ausgabe enden.

## Woher kommt der andere Wert?

`cat /etc/hosts`{{exec}}

Die Hosts-Datei ist eine lokale Zuordnungstabelle. Jede Zuordnungszeile beginnt mit der IP-Adresse, gefolgt von einem oder mehreren Namen. Leerzeichen oder Tabulatoren trennen die Felder; # beginnt einen Kommentar.

`grep '^hosts:' /etc/nsswitch.conf`{{exec}}

Erwartet:

```text
hosts: files dns
```

Hier verwendet Linux zuerst lokale Dateien und bei einem fehlenden Treffer DNS. Andere Linux-Systeme können weitere Quellen oder eine andere Reihenfolge verwenden.

`cat /etc/resolv.conf`{{exec}}

Der Eintrag nameserver bezeichnet den DNS-Server für die DNS-Auflösung in dieser Umgebung. dig mit @ befragt ausdrücklich den angegebenen Server.

## Dein Auftrag

Finde in der Hosts-Datei den Eintrag für status.xebico.example. Erkläre, warum getent eine andere Adresse meldet als dig und warum curl in diesem Lab Port 4282 auf der falschen Adresse anspricht.

<details>
<summary>Hinweis 1 – Konzept</summary>

Eine erfolgreiche lokale Namenszuordnung hat in dieser Konfiguration Vorrang vor DNS.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

Vergleiche cat /etc/hosts, getent hosts und die vorige dig-Abfrage.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Vergleiche nur die IP-Adressen zu status.xebico.example. Die Reihenfolge steht in der Zeile hosts: von /etc/nsswitch.conf.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
dig @10.26.2.20 status.xebico.example A +short
getent hosts status.xebico.example
cat /etc/hosts
grep '^hosts:' /etc/nsswitch.conf
```

DNS meldet 10.26.2.26, NSS verwendet den lokalen Eintrag 10.26.2.20. Dort lauscht kein HTTP-Dienst auf 4282. Der Fehler liegt in der lokalen Zuordnung, nicht im DNS-Eintrag oder der HTTP-Anwendung.
</details>
