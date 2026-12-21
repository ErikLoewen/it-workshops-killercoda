# Der Dienst läuft. Warum kommt nichts an?

> **Fortschritt:** Abschnitt 4 von 5 · `████████░░` · 80 %

Der Prüfdienst liefert wieder eine Antwort. Aus der Nachtzentrale kommt noch immer keine Meldung.

Beide Dienste arbeiten nach demselben Prinzip: Das Programm in der Nachtstation nimmt deine HTTP-Anfrage entgegen. Es fragt selbst die Gegenstelle an und gibt deren Antwort an dich weiter. Eine solche Anwendung kann also zugleich Server und Client sein.

## Der Unterschied

`curl -i --max-time 3 http://127.0.0.1:4281/status`{{exec}}

Die Nachtzentrale antwortet mit HTTP **502 Bad Gateway**. Sie hat deine Anfrage erhalten, konnte aber keine erfolgreiche Antwort von ihrer Gegenstelle beschaffen.

![Schematische HTTP-502-Antwort der aktiven Nachtzentrale an den Client. Rechts steht der vorgesehene HTTP-Endpunkt 10.26.2.26:4282, nicht das nachgewiesene Ziel des fehlgeschlagenen Verbindungsversuchs.](./assets/0207-06-http-bad-gateway.webp)

*Die Grafik nennt rechts den vorgesehenen HTTP-Endpunkt `10.26.2.26:4282`. Der rote Pfeil zeigt schematisch eine gescheiterte Weiterleitung, keinen nachgewiesenen Verbindungsversuch an diesen Port. Welches Ziel tatsächlich konfiguriert ist, untersuchst du in der Abschlussaufgabe.*

Sie ist also nicht einfach aus. Prüfe selbst, ob der Prozess läuft und am vorgesehenen Port lauscht. Ermittele bei Bedarf seine PID aus `ss` und untersuche sie mit `ps -fp`.

## Was bedeutet das?

Auch eine gültige Dienstkonfiguration kann einen fachlich falschen Wert enthalten. Ein erfolgreiches `check-config` prüft deshalb nicht, ob die Gegenstelle wirklich antwortet.

Welche Hypothese würdest du nun untersuchen? Nutze den Befund aus Schritt 1: Die vorgesehene Gegenstelle antwortete direkt bereits erfolgreich.

<details>
<summary>Hinweis – Diagnose statt Neustart</summary>

Prüfe den lokalen Prozess, dann die Weiterleitung. Eine empfangene HTTP-Fehlermeldung bedeutet, dass die lokale Anwendung geantwortet hat. Sie beweist allein weder einen Netzwerkausfall noch eine bestimmte Fehlkonfiguration.

</details>

<details>
<summary>Erwarteter Befund</summary>

```bash
dienstctl nachtzentrale status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4281/status
```

Der Prozess ist aktiv, Port 4281 lauscht und trotzdem kommt HTTP 502 zurück. Untersuche daher als Nächstes, welches Ziel die Nachtzentrale tatsächlich verwendet. Die Reparatur ist dein Abschlussauftrag.

</details>

**Erkläre in eigenen Worten:** Warum wäre es nicht sinnvoll, jetzt einfach die Nachtzentrale neu zu starten, ohne vorher das Betriebsprotokoll zu lesen?
