# Wenn die Gegenstelle nicht antwortet

> **Fortschritt:** Abschnitt 3 von 5 · `██████░░░░` · 60 %

Die Statusmeldung ist angekommen. Allerdings muss nicht jede Anfrage an dieselbe Gegenstelle erfolgreich sein. Wir prüfen, was passiert, wenn sich jeweils ein Teil der Anfrage ändert.

## 1. Falscher TCP-Port

Was erwartest du, wenn die Adresse gleich bleibt, aber der TCP-Port 4283 verwendet wird? Dort lauscht kein Dienst.

Prüfe deine Vermutung:

`curl -i --max-time 3 http://10.26.2.26:4283/status`{{exec}}

Im vorgesehenen Lab meldet `curl`, dass die Verbindung nicht hergestellt werden konnte (typischerweise `curl: (7)`, `Failed to connect` oder `Connection refused`). Du erhältst keine HTTP-Statuszeile. Ein Verbindungsfehler kann unterschiedliche Ursachen haben; hier prüfen wir absichtlich einen Port ohne Listener.

## 2. Unbekannte Ressource

Verwende wieder Port `4282`, ändere aber den Ressourcenpfad von `/status` zu `/archiv`. Was erwartest du jetzt: einen Verbindungsfehler oder eine HTTP-Antwort?

Sende die Anfrage selbst und untersuche Statuszeile und Inhalt.

<details>
<summary>Hinweis 1 – Konzept</summary>

Die Zieladresse und der HTTP-Dienst sind unverändert. Jetzt wird eine andere Funktion der Anwendung angefragt.
</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

Verwende `curl -i` mit der bekannten Wartezeit.
</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Nutze Port `4282` und ersetze ausschließlich `/status` durch `/archiv`.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
curl -i --max-time 3 http://10.26.2.26:4282/archiv
```

Erwartet: `HTTP/1.1 404 Not Found` und ein Hinweis auf die unbekannte Ressource. Der HTTP-Dienst hat geantwortet; eine Verbindung zu ihm wurde hergestellt.
</details>

## 3. Falsche Methode

Für die eigentliche Übermittlung gibt es einen Trainingsendpunkt mit dem Pfad `/probe`.

Sende eine normale GET-Anfrage an `/probe` wie bei `/status`. Suche den Header, der dir verrät, welche HTTP-Methode die Ressource stattdessen akzeptiert.

<details>
<summary>Hinweis 1 – Konzept</summary>

Vielleicht gibt es die Ressource, sie ist aber nicht für GET vorgesehen.
</details>
<details>
<summary>Hinweis 2 – Werkzeug</summary>

`curl -i` zeigt auch die Header einer HTTP-Fehlerantwort.
</details>
<details>
<summary>Hinweis 3 – Struktur</summary>

Verwende die bekannte Zieladresse und den Port `4282`, ändere den Pfad zu `/probe`. Suche nach `Allow`.
</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
curl -i --max-time 3 http://10.26.2.26:4282/probe
```

Erwartet: `HTTP/1.1 405 Method Not Allowed` und `Allow: POST`. Die Ressource existiert, unterstützt aber die Methode GET nicht.
</details>

## Vergleiche die Befunde

| Befund | Bedeutung |
|---|---|
| Verbindungsfehler, kein HTTP-Status | Keine HTTP-Antwort erhalten |
| 404 Not Found | Anwendung antwortet; Ressource wurde nicht gefunden |
| 405 Method Not Allowed | Anwendung antwortet; Methode ist für diese Ressource nicht zugelassen |
| 200 OK und erwarteter Inhalt | Die konkrete Anfrage wurde erfolgreich verarbeitet |

![Verbindungsfehler ohne HTTP-Antwort im Vergleich zu empfangenen Antworten 404 Not Found und 200 OK.](./assets/0205-05-http-fehler.webp)

`curl` betrachtet HTTP-Fehlerstatuscodes standardmäßig nicht als eigene Übertragungsfehler. Eine empfangene Antwort kann also eine Fehlermeldung sein. Lies deshalb immer Status **und** Inhalt.

**Erkläre:** Warum ist eine HTTP-404-Antwort trotzdem ein Hinweis darauf, dass der HTTP-Dienst erreichbar ist?

<details>
<summary>Selbstkontrolle</summary>

Die Anwendung hat eine echte HTTP-Fehlerantwort geliefert. Anders als beim Verbindungsfehler wurde auf Anwendungsebene kommuniziert. 404 bedeutet aber nicht, dass die gewünschte Ressource verfügbar ist.
</details>
