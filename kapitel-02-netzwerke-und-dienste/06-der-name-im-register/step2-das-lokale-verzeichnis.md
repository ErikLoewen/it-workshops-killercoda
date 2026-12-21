# Das lokale Verzeichnis

> **Fortschritt:** Abschnitt 2 von 5 · `████░░░░░░` · 40 %

Die Nachtstation besitzt ein eigenes kleines Verzeichnis für Namenszuordnungen: die Datei `/etc/hosts`.

`cat /etc/hosts`{{exec}}

Betrachte zunächst die ersten beiden Einträge:

```text
127.0.0.1 localhost
10.26.1.10 nachtstation
```

Links steht die IP-Adresse, rechts der zugeordnete Name. Weitere Namen können durch Leerzeichen getrennt folgen. Ab `#` beginnt ein Kommentar.

## Einen Namen auflösen

Mit `getent hosts` kannst du nachsehen, welche Adresse das System für einen Namen ermittelt.

`getent hosts nachtstation`{{exec}}

Erwartet:

```text
10.26.1.10 nachtstation
```

Linux hat hier die Zuordnung aus seiner lokalen Datei verwendet. Die erste Spalte der Ausgabe enthält die ermittelte Adresse.

![Linux liest /etc/hosts: localhost gehört zu 127.0.0.1, nachtstation zu 10.26.1.10.](./assets/0206-03-lokale-namensaufloesung.webp)

## Dein Auftrag

Welche Adresse erwartest du für `localhost`? Lies den Eintrag und überprüfe deine Vermutung mit `getent hosts`.

<details>
<summary>Hinweis 1 – Konzept</summary>

Der Eintrag steht bereits in der lokalen Hosts-Datei.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

Benutze `getent hosts`.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Ersetze `nachtstation` im vorherigen Befehl durch `localhost`.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
getent hosts localhost
```

Erwartet: `127.0.0.1 localhost`.
</details>

**Überlege:** Was passiert, wenn der gesuchte Name in der lokalen Datei nicht steht?

In großen Netzwerken wäre es aufwendig, sämtliche Namen auf jedem einzelnen Rechner einzutragen. Deshalb gibt es zusätzlich DNS.
