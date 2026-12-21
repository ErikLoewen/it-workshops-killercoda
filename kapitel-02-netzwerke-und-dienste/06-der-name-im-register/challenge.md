# Der Name im Register

> **Fortschritt:** Abschnitt 5 von 5 · `██████████` · 100 % · Abschlussaufgabe: Der CHECK entscheidet

Der Statusname funktioniert wieder. In den Stationsunterlagen findest du einen zweiten Namen: `xebico.example`.

![Aufgeschlagenes Stationsregister auf dem Schreibtisch der Nachtstation.](./assets/0206-06-das-stationsregister.webp)

## Dein Auftrag

Stelle auch für diesen Namen die richtige Zuordnung wieder her und rufe das Register ab.

| Angabe | Wert |
|---|---|
| Name | `xebico.example` |
| DNS-Server | `10.26.2.20` |
| HTTP-Port | `4282` |
| Ressource | `/register` |

1. Ermittle die richtige IP-Adresse mit `dig`.
2. Vergleiche sie mit der Ausgabe von `getent hosts`.
3. Korrigiere den fehlerhaften Eintrag in `/etc/hosts`.
4. Überprüfe die Zuordnung mit `getent hosts` und rufe `/register` per `curl` über den Namen ab.

Erwartet werden HTTP 200 und eine Stations- und Personalreferenz. Die bereits korrigierte Statuszuordnung muss weiterhin funktionieren. Ändere nur die vorgesehene lokale Hosts-Zuordnung.

<details>
<summary>Hinweis 1 – Konzept</summary>

Vergleiche zunächst, was DNS meldet und was Linux tatsächlich für den Namen verwendet.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

Nutze `dig`, `getent hosts`, `nano` und `curl`.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Wiederhole den Ablauf aus Schritt 4 mit `xebico.example` statt `status.xebico.example`. Verwende diesmal die Ressource `/register`.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
dig @10.26.2.20 xebico.example A +short
getent hosts xebico.example
nano /etc/hosts
```

Korrigiere die Zeile auf:

```text
10.26.2.26 xebico.example
```

Du kannst alternativ nur die veraltete Zeile entfernen, sodass Linux den korrekten DNS-Eintrag nutzt. Erhalte sämtliche anderen Zuordnungen.

```bash
getent hosts xebico.example
curl -i --max-time 3 http://xebico.example:4282/register
```

Erwartet: `10.26.2.26`, HTTP 200 und die Registerreferenz.
</details>

Lies die erhaltene Antwort und klicke anschließend auf **CHECK**. Die Prüfung kontrolliert beide Namenszuordnungen und HTTP-Antworten; sie verändert deine Konfiguration nicht.
