# Wer wartet auf eine Verbindung?

> **Fortschritt:** Abschnitt 2 von 5 · `████░░░░░░` · 40 %

Ein TCP-Dienst kann einen **Listener** einrichten: einen Kommunikationsendpunkt, der auf eingehende TCP-Verbindungen wartet. Er kann warten, auch wenn gerade niemand verbunden ist.

Mit `ss` untersuchst du solche Endpunkte und Verbindungszustände. Der Befehl verändert nichts.

`ss -ltn`{{exec}}

| Option | Bedeutung |
|---|---|
| `-l` | Lauschende TCP-Endpunkte anzeigen |
| `-t` | TCP auswählen |
| `-n` | Adressen und Ports numerisch anzeigen |

Eine gekürzte Beispielzeile (nicht die Ausgabe deiner Sitzung):

```text
State     Local Address:Port
LISTEN    10.26.1.10:4000
```

`LISTEN` bedeutet hier, dass der Endpunkt auf Verbindungen wartet. In `Local Address:Port` steht vor dem Doppelpunkt die lokale IPv4-Adresse und dahinter die Portnummer. Die anderen Spalten brauchst du noch nicht.

## Dein Auftrag

Führe den Befehl diesmal selbst aus. Zähle die TCP-Listener in deiner Ausgabe und finde den Listener auf Port 4101. Welche lokale Adresse gehört dazu?

<details>
<summary>Hinweis 1 – Was suche ich?</summary>

Den lokalen Endpunkt, an dem der Archivdienst auf TCP-Verbindungen wartet.
</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

Verwende `ss -ltn`.
</details>

<details>
<summary>Hinweis 3 – Auswertung</summary>

Suche in `Local Address:Port` die Zeile mit Port `4101` und lies dort den Teil vor dem Doppelpunkt ab.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ss -ltn
```

Drei TCP-Listener sollten angezeigt werden. Port `4101` gehört zum Endpunkt `10.26.1.10:4101`. Falls keine Listener erscheinen, kontrolliere die Optionen und ob du im vorbereiteten Teilnehmerterminal arbeitest. Ändere keine Einstellungen.
</details>

**Kurz nachgedacht:** Könnte die Station weiterhin auf Ping antworten, wenn dieser Listener nicht mehr vorhanden wäre?

<details>
<summary>Selbstkontrolle</summary>

Ja. ICMP-Echo-Antworten sind unabhängig davon, ob dieser TCP-Dienst lauscht.
</details>
