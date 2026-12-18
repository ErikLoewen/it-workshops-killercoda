# Der Name im Register

Der Statusdienst ist unter seinem Namen wieder erreichbar. Im zweiten Übertragungsvermerk steht der eigentliche Name der Gegenstelle, zu der du deine Meldung gesendet hast.

## Dein Auftrag

Stelle auch für diesen Namen die korrekte Verbindung wieder her und rufe die Registerreferenz ab.

| Anforderung | Vorgabe |
|---|---|
| Gesuchter Name | xebico.example |
| DNS-Server | 10.26.2.20 |
| TCP-Port | 4282 |
| HTTP-Ressource | /register per GET |
| Ergebnis | HTTP 200 mit gültiger Stations- und Personalreferenz |

Untersuche den DNS-Eintrag und die systemweite Namensauflösung. Ermittle die Ursache, korrigiere den fehlerhaften lokalen Eintrag oder entferne ihn, wenn DNS die richtige Adresse liefert. Prüfe anschließend die Namensauflösung und rufe die Ressource **über den Namen** ab.

Die bereits korrigierte Statuszuordnung muss weiterhin funktionieren. Bewahre die anderen Einträge und ändere weder DNS-Server noch NSS-Konfiguration, Resolver, Netzwerk oder HTTP-Anwendung.

Klicke anschließend auf **CHECK**. Die Prüfung kontrolliert die beiden Namenszuordnungen und die tatsächlichen HTTP-Antworten. Sie ändert deine Konfiguration nicht. Wenn etwas noch nicht stimmt, nutze den Hinweis und prüfe erneut.

<details>
<summary>Hinweis 1 – Konzept</summary>

Überprüfe, welche Adresse DNS liefert und welche Adresse das System für den gleichen Namen verwendet.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

Nutze dig, getent hosts, cat, den bekannten Editor und curl.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Vergleiche die DNS- und NSS-Ergebnisse für xebico.example. Ändere nur den dazugehörigen lokalen Eintrag. Bilde anschließend die URL mit dem Namen, Port 4282 und /register.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
dig @10.26.2.20 xebico.example A +short
getent hosts xebico.example
cat /etc/hosts
nano /etc/hosts
```

Korrigiere die Zeile auf:

```text
10.26.2.26 xebico.example
```

Oder entferne ausschließlich die veraltete Zuordnung für diesen Namen, damit DNS verwendet wird. Die Statuszuordnung aus Schritt 4 bleibt korrekt.

```bash
getent hosts xebico.example
curl -i --max-time 3 http://xebico.example:4282/register
```

Erwartet: 10.26.2.26, HTTP 200 und die Registerreferenz. Lies die Antwort und starte CHECK.
</details>

**Eine letzte Frage:** Was genau ist durch den erfolgreichen Zugriff über den Namen nachgewiesen? Was ist weiterhin unbekannt?
