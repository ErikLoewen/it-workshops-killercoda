# Eine Anfrage, eine Antwort

> **Fortschritt:** Abschnitt 2 von 5 · `████░░░░░░` · 40 %

Der Leitungsweg ist bekannt. Jetzt wollen wir herausfinden, ob die Gegenstelle tatsächlich über HTTP antwortet.

## Eine Ressource abrufen

`curl --max-time 3 http://10.26.2.26:4282/status`{{exec}}

Erwartete Antwort:

```text
XEBICO // LEITUNG BEREIT
```

Die vollständige Adresse heißt **URL**. Sie bezeichnet, wie und wo du die Ressource erreichst.

| Bestandteil | Bedeutung |
|---|---|
| `http://` | Protokoll |
| `10.26.2.26` | Zieladresse |
| `:4282` | TCP-Port |
| `/status` | Ressourcenpfad |

Der Pfad benennt hier eine Funktion der Anwendung. Er muss keine tatsächlich gespeicherte Datei sein.

## HTTP Request und HTTP Response

Ein HTTP-Client sendet einen **HTTP-Request** (eine Anfrage) an einen HTTP-Server. Der Server verarbeitet die Anfrage und liefert eine **HTTP-Response** (eine Antwort).

![Client sendet HTTP-Anfrage an Server; Server sendet HTTP-Antwort zurück.](./assets/0205-03-request-response.webp)

`curl` zeigt normalerweise nur den Inhalt der Antwort. Mit `-v` (verbose, ausführlich) siehst du zusätzlich Informationen über die Verbindung und die ausgetauschten HTTP-Header.

`curl -v --max-time 3 http://10.26.2.26:4282/status`{{exec}}

Die Ausgabe enthält unter anderem diese Zeilen:

```text
> GET /status HTTP/1.1
> Host: 10.26.2.26:4282
> User-Agent: curl/...
> Accept: */*
>
< HTTP/1.1 200 OK
< Content-Type: text/plain; charset=utf-8
< Content-Length: ...
<
XEBICO // LEITUNG BEREIT
```

Die mit `>` gekennzeichneten HTTP-Zeilen gehören zur Anfrage; die mit `<` gekennzeichneten HTTP-Zeilen zur Antwort. Weitere Diagnosezeilen sind möglich. Versionsnummer und Länge können von der gekürzten Darstellung abweichen.

| Teil der HTTP-Kommunikation | Bedeutung |
|---|---|
| `GET /status HTTP/1.1` | Request-Zeile: Methode, Pfad, HTTP-Version |
| `Host: ...` | Request-Header: Informationen zur angesprochenen Gegenstelle |
| `HTTP/1.1 200 OK` | Statuszeile: Ergebnis der Verarbeitung |
| `Content-Type: ...` | Response-Header: Format des Antwortinhalts |
| `XEBICO // LEITUNG BEREIT` | Response-Body: eigentlicher Antwortinhalt |

Header enthalten zusätzliche Angaben zur Anfrage oder Antwort. Eine Leerzeile trennt in HTTP/1.1 den Headerbereich von einem eventuell folgenden Body.

Bei dieser GET-Anfrage wird kein Request-Body gesendet. GET dient dem Abruf einer Ressource. Der Body der Antwort enthält hier die Statusmeldung.

Das Schaubild zeigt nur ausgewählte Header; die tatsächliche Antwort enthält weitere Angaben, darunter `Content-Length` und die Zeichencodierung.

![GET-Anfrage an /status ohne Body und HTTP-200-Antwort mit ausgewählten Headern und Statusmeldung.](./assets/0205-04-http-aufbau.webp)

## Dein Auftrag

Finde in deiner eigenen Ausgabe die Methode, den Ressourcenpfad, den Statuscode und den Response-Body.

Verwende anschließend `-i` (Response-Header mit ausgeben), um die Statuszeile und Header zusammen mit dem Antwortinhalt zu sehen, ohne die ausführliche Verbindungsdiagnose von `-v`.

Sende dazu selbst dieselbe Anfrage an `/status`, ersetze aber `-v` durch `-i`.

<details>
<summary>Hinweis 1 – Konzept</summary>

Du möchtest die Antwort untersuchen, ohne die zusätzliche Verbindungsdiagnose.
</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

`curl` mit `-i` zeigt Statuszeile, Header und Body der Antwort.
</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Die bekannte URL und die Wartezeit bleiben unverändert. Tausche nur die Option aus.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
curl -i --max-time 3 http://10.26.2.26:4282/status
```

Du solltest `HTTP/1.1 200 OK`, die Antwort-Header und `XEBICO // LEITUNG BEREIT` sehen. Die Anfrage verwendet GET.
</details>

**Erkläre:** Welche Information über die Verarbeitung bekommst du durch die Statuszeile, die dir ein erfolgreicher Ping nicht liefern kann?
