# Meldung an Xebico

> **Fortschritt:** Abschnitt 5 von 5 · `██████████` · 100 % · Abschlussaufgabe: Der CHECK entscheidet

Die Prüfmeldung ist angekommen. Nun folgt Morgans eigentlicher Übermittlungsauftrag.

![Telegraphengerät und Telegrammstreifen auf einem Schreibtisch vor dem nebligen Hafen.](./assets/0205-07-meldung-an-xebico.webp)

## Dein Auftrag

Rufe die Übermittlungsanweisungen der Anwendung unter `/auftrag` ab. Sie enthalten die benötigte Methode, die Ressource, das Datenformat und den Text der Meldung.

| Anforderung | Vorgabe |
|---|---|
| Gegenstelle | `10.26.2.26` |
| TCP-Port | `4282` |
| Übermittlungsauftrag | `/auftrag` per GET abrufen |
| Eigentliche Meldung | Aus dem abgerufenen Auftrag ableiten |
| Ergebnis | HTTP 200 und eine ausdrückliche Bestätigung der Meldung |

Setze aus den Angaben selbstständig eine vollständige HTTP-Anfrage zusammen. Verwende `curl` und die bekannten Optionen. Achte auf die exakte Schreibweise und Leerzeichen der Meldung; ein einzelner abschließender Zeilenumbruch ist zulässig.

Prüfe den HTTP-Statuscode und lies die empfangene Antwort. Die Prüfmeldung von `/probe` genügt nicht.

Klicke anschließend auf **CHECK**. Die Prüfung kontrolliert, ob der Übermittlungsauftrag aus der Nachtstation abgerufen und die eigentliche Meldung erfolgreich von der Anwendung verarbeitet wurde. Sie verändert deinen Arbeitsstand nicht. Falls der CHECK nicht besteht, nutze den Hinweis, korrigiere die Anfrage und prüfe erneut.

Verändere keine Netzwerkeinstellungen, Dienste oder vorbereiteten Unterlagen. Sende die Anfragen nur an die Gegenstelle aus dem Auftrag.

<details>
<summary>Hinweis 1 – Konzept</summary>

Die Gegenstelle erwartet nicht nur eine Anfrage, sondern konkrete Daten in einem bestimmten Format. Lies zuerst den Übermittlungsauftrag.
</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

Verwende `curl` zum Abrufen des Auftrags. Mit `-H` legst du den Header fest und mit `-d` sendest du die Daten. `-i` zeigt die Antwort einschließlich Statuszeile.
</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Der GET-Aufruf von `/auftrag` liefert die Informationen. Setze danach die bekannte Zieladresse und den Port mit dem angegebenen Pfad zusammen. Ergänze den Header und den Meldungstext mit den Angaben aus der Antwort.
</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
curl -i --max-time 3 http://10.26.2.26:4282/auftrag
```

Lies Methode, Pfad, Datenformat und Meldung aus der Antwort. Sende anschließend:

```bash
curl -i --max-time 3 -H 'Content-Type: text/plain' -d 'NACHTSTATION EMPFAENGT.' http://10.26.2.26:4282/meldung
```

`curl` verwendet POST, weil du mit `-d` einen Body übermittelst. Der Header bezeichnet Klartext als Datenformat. Erwartet werden `HTTP/1.1 200 OK` und eine Bestätigung der Meldung. Lies die Antwort und starte den CHECK.
</details>

**Eine letzte Frage:** Was kannst du anhand einer erfolgreichen Antwort über die erreichte Anwendung feststellen – und was sagt die Antwort über die tatsächliche Identität des Absenders aus?
