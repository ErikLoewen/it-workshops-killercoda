# Das Verzeichnis der Namen

> **Fortschritt:** Abschnitt 3 von 5 · `██████░░░░` · 60 %

DNS steht für Domain Name System. Es ist ein System, in dem Namensinformationen über DNS-Server bereitgestellt werden.

Ein DNS-Server kann einem Client beispielsweise mitteilen, welche IPv4-Adresse zu einem Namen gehört. Ein solcher IPv4-Adressdatensatz heißt A-Record.

In unserer Übung gibt es zwei unterschiedliche Aufgaben:

| Adresse | Aufgabe |
|---|---|
| `10.26.2.20` | DNS-Server: beantwortet Fragen zu Namen |
| `10.26.2.26` | HTTP-Dienst: stellt Inhalte bereit |

Beide Adressen gehören zum Hafenrelais, aber die Dienste haben unterschiedliche Aufgaben. Der DNS-Server ist also die Stelle, die du fragst. Die Adresse der HTTP-Anwendung ist die Information, die du erhalten möchtest.

![Die Nachtstation fragt den DNS-Server 10.26.2.20 nach status.xebico.example, erhält 10.26.2.26 und sendet ihre HTTP-Anfrage direkt an diese Adresse auf Port 4282.](./assets/0206-04-dns-namensaufloesung.webp)

## Einen DNS-Server befragen

Mit `dig` kannst du direkt eine DNS-Abfrage durchführen.

`dig @10.26.2.20 status.xebico.example A +short`{{exec}}

| Bestandteil | Bedeutung |
|---|---|
| `dig` | DNS-Abfrage starten |
| `@10.26.2.20` | Diesen DNS-Server befragen |
| `status.xebico.example` | Gesuchter Name |
| `A` | IPv4-Adresse abfragen |
| `+short` | Nur die kurzen Antwortdaten anzeigen |

Erwartet:

```text
10.26.2.26
```

Der DNS-Server liefert die Adresse unserer HTTP-Gegenstelle. Er prüft dabei nicht, ob die HTTP-Anwendung läuft.

## Dein Auftrag

Frage den DNS-Server jetzt nach `hafenrelais.example`. Vergleiche seine Antwort mit der Ausgabe von `getent hosts` für denselben Namen.

<details>
<summary>Hinweis 1 – Konzept</summary>

Der Name fehlt in der lokalen Hosts-Datei. In unserer Nachtstation kann Linux dann DNS verwenden.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

Nutze `dig` für die direkte Serverabfrage und `getent hosts` für die Systemauflösung.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Ersetze den gesuchten Namen in der `dig`-Abfrage durch `hafenrelais.example`. Frage anschließend denselben Namen mit `getent hosts` ab.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
dig @10.26.2.20 hafenrelais.example A +short
getent hosts hafenrelais.example
```

Beide Befehle liefern `10.26.2.20`; `getent` zeigt zusätzlich den Namen. In diesem Fall ist die DNS-Antwort zugleich die Adresse des DNS-Servers selbst. Es handelt sich nicht um die Adresse der HTTP-Anwendung.
</details>

**Erkläre:** Warum kann `getent` einen Namen auflösen, obwohl dieser nicht in `/etc/hosts` steht?

<details>
<summary>Selbstkontrolle</summary>

Die Nachtstation verwendet bei einem fehlenden lokalen Treffer DNS. `dig` fragt dagegen direkt den DNS-Server ab.
</details>

<details>
<summary>Freiwillig: Die ausführliche DNS-Antwort</summary>

Lass `+short` bei der `dig`-Abfrage weg. Unter `ANSWER SECTION` siehst du die vollständigen Antwortdaten. Dazu gehören Typ `A`, die IPv4-Adresse und die TTL (Zeit in Sekunden, für die ein DNS-Cache den Datensatz verwenden darf). Im Lab ist die TTL `0`.

Frage optional nach `unbekannt.example`. Die ausführliche Antwort zeigt `NXDOMAIN`: Der befragte DNS-Server meldet, dass der Name nicht vorhanden ist. Eine leere Kurzantwort allein zeigt den Grund nicht.
</details>
