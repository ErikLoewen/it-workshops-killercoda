# Zwei Namen, eine Gegenstelle

> **Fortschritt:** Abschnitt 2 von 4 · `█████░░░░░` · 50 %

Im Stationsregister stehen zwei Namen für dieselbe HTTP-Gegenstelle. Einer davon scheint weiterhin zu funktionieren.

![Vergleich direkter DNS-Abfrage mit der Systemauflösung über Hosts-Datei und DNS.](./assets/0208-03-dns-und-nss.webp)

## Dein Auftrag

Untersuche beide Namen und stelle sicher, dass sie über die Systemauflösung auf die richtige HTTP-Anwendung führen.

| Angabe | Wert |
|---|---|
| Statusname | `status.xebico.example` |
| Nachrichtenname | `xebico.example` |
| DNS-Server | `10.26.2.20` |
| TCP-Port | `4282` |
| Ressource | `/status` |

Vergleiche die DNS-Antworten mit der Systemauflösung. Korrigiere ausschließlich eine tatsächlich fehlerhafte lokale Zuordnung. Prüfe danach beide Namen und ihre HTTP-Antworten. Erwarte jeweils `10.26.2.26`, HTTP 200 und `XEBICO // LEITUNG BEREIT`.

**Wichtig:** Nur die vorbereitete, isolierte Lab-Kopie von `/etc/hosts` ist bearbeitbar. Arbeite als `telegrafist` im vorgesehenen Terminal, niemals als `root`. DNS, `/etc/nsswitch.conf`, `/etc/resolv.conf` und alle anderen Hosts-Einträge bleiben unverändert.

<details>
<summary>Hinweis 1 – Denkansatz</summary>

DNS kennt einen Eintrag. Linux kann dennoch zuerst eine andere lokale Zuordnung verwenden.
</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

`dig` fragt DNS ab. `getent hosts` verwendet die Systemauflösung. `cat` und `nano` helfen dir, die lokale Datei zu untersuchen und zu berichtigen.
</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Vergleiche für beide Namen die A-Antwort des DNS-Servers mit `getent hosts`. In `/etc/hosts` darfst du ausschließlich den veralteten Eintrag für den betroffenen Namen korrigieren oder entfernen.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
dig @10.26.2.20 status.xebico.example A +short
getent hosts status.xebico.example
dig @10.26.2.20 xebico.example A +short
getent hosts xebico.example
cat /etc/hosts
```

DNS meldet für beide Namen `10.26.2.26`. Die Systemauflösung für `xebico.example` zeigt hingegen `10.26.2.20`.

```bash
whoami
cp /etc/hosts ~/hosts-ausgang.txt
nano /etc/hosts
```

Bewahre eine bereits vorhandene ursprüngliche Sicherung unverändert auf. Ersetze nur die Zeile für `xebico.example` durch:

```text
10.26.2.26 xebico.example
```

Alternativ entferne nur die veraltete Zeile; DNS liefert die richtige Adresse. Die übrigen Einträge bleiben erhalten.

```bash
getent hosts xebico.example
getent hosts status.xebico.example
curl -i --max-time 3 http://xebico.example:4282/status
curl -i --max-time 3 http://status.xebico.example:4282/status
```

Erwartet: Beide Namen zeigen auf `10.26.2.26`; beide HTTP-Antworten enthalten HTTP 200 und `XEBICO // LEITUNG BEREIT`.
</details>

<details>
<summary>Falls Nano die Datei nicht speichern kann</summary>

Wie in 02.06: Bearbeite eine Kopie und schreibe sie kontrolliert in die bereits eingebundene Lab-Datei zurück. Nur als `telegrafist` im vorbereiteten Terminal.

```bash
cp /etc/hosts ~/hosts-entwurf.txt
nano ~/hosts-entwurf.txt
cat ~/hosts-entwurf.txt
```

Prüfe die Kopie vollständig. Der folgende bekannte Befehl überschreibt nur den Inhalt der vorbereiteten Lab-Datei:

```bash
cat ~/hosts-entwurf.txt > /etc/hosts
```

Bei wiederholten Fehlern melde dich bei der Kursleitung. Kein `sudo`, keine Änderungen außerhalb des Labs.
</details>

**Erkläre:** Warum hat die Korrektur der lokalen Zuordnung den DNS-Eintrag nicht verändert?
