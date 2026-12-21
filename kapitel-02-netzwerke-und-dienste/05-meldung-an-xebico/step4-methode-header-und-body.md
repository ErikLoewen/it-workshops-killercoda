# Das richtige Format

> **Fortschritt:** Abschnitt 4 von 5 · `████████░░` · 80 %

Die Gegenstelle akzeptiert auf `/probe` ausschließlich POST. Nun möchtest du eine Prüfmeldung übermitteln, bevor du den eigentlichen Auftrag ausführst.

## Eine POST-Anfrage erzeugen

GET ruft eine Ressource ab. POST übergibt Daten zur Verarbeitung an eine Ressource. Die konkrete Verarbeitung bestimmt die Anwendung.

Mit `-d` (data) übergibst du `curl` Daten, die als Request-Body versendet werden sollen. Bei Verwendung von `-d` erzeugt `curl` ohne anderslautende Optionen eine POST-Anfrage.

`curl -i --max-time 3 -d 'PRUEFMELDUNG' http://10.26.2.26:4282/probe`{{exec}}

Die Antwort lautet `HTTP/1.1 415 Unsupported Media Type`. Die Anwendung unterstützt das angegebene Datenformat nicht. Bei `-d` verwendet `curl` standardmäßig `application/x-www-form-urlencoded` als `Content-Type`, also das Format typischer HTML-Formulardaten. Hier erwartet die Gegenstelle aber Klartext.

## Den richtigen Header setzen

Mit `-H` (header) setzt du einen HTTP-Request-Header. Der Header `Content-Type` beschreibt das Format des Request-Bodys.

Für Klartext verwenden wir `Content-Type: text/plain`.

`curl -i --max-time 3 -H 'Content-Type: text/plain' -d 'PRUEFMELDUNG' http://10.26.2.26:4282/probe`{{exec}}

| Bestandteil | Bedeutung |
|---|---|
| `-i` | Response-Header und Body anzeigen |
| `--max-time 3` | Wartezeit begrenzen |
| `-H 'Content-Type: text/plain'` | Format des Request-Bodys angeben |
| `-d 'PRUEFMELDUNG'` | Text im Request-Body senden; `curl` verwendet POST |
| URL | Gegenstelle, Port und Ressource |

Die einfachen Anführungszeichen sorgen dafür, dass die Shell den Text mit Leerzeichen als zusammengehöriges Argument übergibt. Sie werden nicht Teil des Nachrichteninhalts.

Gekürzte Darstellung der HTTP-Anfrage:

```text
POST /probe HTTP/1.1
Host: 10.26.2.26:4282
Content-Type: text/plain
Content-Length: 12

PRUEFMELDUNG
```

![POST /probe mit Host, Content-Type text/plain, Content-Length 12 und Body PRUEFMELDUNG.](./assets/0205-06-post-anfrage.webp)

`curl` erzeugt die Request-Zeile und die notwendigen Header wie `Content-Length` für dich. Die HTTP-Anwendung verarbeitet den Inhalt nach ihren eigenen Regeln.

Erwartete Antwort:

```text
HTTP/1.1 200 OK
...
XEBICO // PRUEFMELDUNG EMPFANGEN
```

## Dein Auftrag

Verändere die Prüfmeldung so, dass statt `PRUEFMELDUNG` der Text `TEST` gesendet wird. Lass Methode, Pfad und Format gleich.

Welche HTTP-Antwort erwartest du? Sende die Anfrage und korrigiere den Nachrichteninhalt danach selbstständig wieder.

<details>
<summary>Hinweis 1 – Konzept</summary>

Eine richtige Methode und ein passendes Datenformat reichen nicht aus, wenn die Anwendung einen anderen Inhalt erwartet.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

Ändere ausschließlich das Argument von `-d`.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Der Endpunkt ist `/probe`. Behalte den Header `Content-Type: text/plain` bei und ersetze die Meldung durch `TEST`.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
curl -i --max-time 3 -H 'Content-Type: text/plain' -d 'TEST' http://10.26.2.26:4282/probe
curl -i --max-time 3 -H 'Content-Type: text/plain' -d 'PRUEFMELDUNG' http://10.26.2.26:4282/probe
```

Erwartet: HTTP 400 Bad Request bei falschen Daten, danach HTTP 200 OK mit der erwarteten Prüfbestätigung. Auch ein leerer Body bei passendem Content-Type führt hier zu 400.
</details>

**Erkläre:** Was ist der Unterschied zwischen `Content-Type` und dem eigentlichen Nachrichteninhalt? Warum bestätigt die erfolgreiche Prüfmeldung noch nicht die erfolgreiche Übermittlung des eigentlichen Auftrags?
