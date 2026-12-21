# Ist die Leitung unterbrochen?

> **Fortschritt:** Abschnitt 1 von 5 · `██░░░░░░░░` · 20 %

Du arbeitest als `telegrafist` im Verzeichnis `~/nachtstation`. Beginne erst,
wenn das Terminal „Nachtstation bereit“ meldet. Bei einem Root-Prompt oder
verlassenem Teilnehmerkontext starte eine frische Sitzung.

Der Zustand aus der letzten Schicht ist bereits vorbereitet; du brauchst
keine Daten aus einem früheren Workshop. Arbeite nur im vorgesehenen Terminal.
Öffne keine weiteren Terminals und verwende kein sudo. Netzwerk, Resolver
und Leitung Zwei bleiben unverändert.

Vielleicht ist die Gegenstelle einfach ausgefallen. Bevor du an den Geräten etwas veränderst, prüfe, ob sie überhaupt erreichbar ist.

## Dein Auftrag

Lies die Schichtübergabe.

`cat uebergabe.txt`{{exec}}

Falls du den Vorfallbericht noch einmal sehen möchtest: Er liegt unter `archiv/vorfall-H-26.txt`.

**Was vermutest du?** Wenn die Gegenstelle nicht mehr erreichbar wäre, welche Antwort würdest du bei einer direkten HTTP-Anfrage erwarten?

Untersuche anschließend mit den bekannten Werkzeugen:

1. Antwortet die IP-Adresse der Gegenstelle?
2. Führt ihr Name zur vorgesehenen IP-Adresse?
3. Liefert der Statusdienst tatsächlich eine HTTP-Antwort?

Ändere dabei noch nichts.

![Drei Prüfebenen: ping zur Erreichbarkeit, getent hosts zur Namensauflösung und curl zur Anwendungsantwort.](./assets/0207-02-verbindungspruefung.webp)

<details>
<summary>Hinweis 1 – Was soll geprüft werden?</summary>

Unterscheide die Erreichbarkeit eines Hosts, die Auflösung seines Namens und die Antwort der Anwendung.

</details>
<details>
<summary>Hinweis 2 – Welche Werkzeuge helfen?</summary>

Verwende `ping`, `getent hosts` und `curl`.

</details>
<details>
<summary>Hinweis 3 – Welche Ziele?</summary>

Die Gegenstelle ist `10.26.2.26`, der Statusname `status.xebico.example`. Der HTTP-Dienst verwendet Port `4282` und die Ressource `/status`.

</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ping -n -c 3 -W 1 10.26.2.26
getent hosts status.xebico.example
curl -i --max-time 3 http://status.xebico.example:4282/status
```

Der Ping soll antworten, `getent` liefert `10.26.2.26`, und `curl` zeigt HTTP 200 mit `XEBICO // LEITUNG BEREIT`. Die Befunde zeigen, dass der vorgesehene Kommunikationsweg und die Statusanwendung funktionieren. Ein Ping allein hätte dafür nicht gereicht.

</details>

## Befund

Die Gegenstelle liefert weiterhin ihren normalen Status. Damit lässt sich die Störung der Nachtzentrale nicht einfach mit einem allgemeinen Ausfall der Leitung erklären.

Bleibt die vorgesehene direkte Antwort tatsächlich aus, informiere die Kursleitung; dieser Basiszustand soll im Lab funktionieren. Verändere weder Route noch DNS.
