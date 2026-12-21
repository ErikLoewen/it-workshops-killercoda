# Die Leitung bleibt offen

> **Navigation:** 5 von 5 Abschnitten. Der Workshop ist erst nach bestandenem Abschluss-CHECK abgeschlossen.

Du hast die Übermittlungsanweisungen abgerufen und der Gegenstelle eine vollständige HTTP-Anfrage geschickt. Die erwartete Meldung wurde verarbeitet und bestätigt.

## Was ist hängen geblieben?

Beantworte zuerst aus dem Gedächtnis:

1. Warum kann ein Server mit HTTP 404 antworten, obwohl die Netzwerkverbindung funktioniert?
2. Was unterscheidet den Request-Header vom Request-Body?
3. Reicht HTTP 200 allein aus, um die fachliche Funktion einer Anwendung zu beurteilen?
4. Wie könntest du später bei einer Anwendung in einem Docker-Container prüfen, ob sie nicht nur läuft, sondern tatsächlich die erwartete Funktion erfüllt?

<details>
<summary>Antworten zur Selbstkontrolle</summary>

1. Der Client hat den HTTP-Dienst erreicht. Die Anwendung konnte jedoch die angeforderte Ressource nicht finden.
2. Header liefern Begleitinformationen, etwa das Datenformat. Der Body enthält die eigentlichen übermittelten Daten.
3. Nein. Ein erfolgreicher Statuscode bezieht sich auf die konkrete Anfrage. Auch die erwartete Ressource und der Antwortinhalt müssen stimmen.
4. Eine passende HTTP-Anfrage an die erreichbare Anwendung senden und neben dem Statuscode auch die erwartete fachliche Antwort kontrollieren. Prozessstatus oder Port allein reichen nicht aus.
</details>

Der CHECK weist die erfolgreiche Übermittlung nach. Deine eigenen Erklärungen zeigen zusätzlich, ob du den Zusammenhang verstanden hast.

---

Du notierst die Adresse der antwortenden Anwendung im Stationsprotokoll: `10.26.2.26`.

Auf dem Schreibtisch liegt der Papierstreifen neben den alten Unterlagen. Die Antwort trägt wieder Morgans Signatur.

```text
NACHTSTATION // MORGAN

MELDUNG EMPFANGEN.

BITTE BLEIBEN SIE AUF DER LEITUNG.
```

![Telegraphenempfänger mit Papierstreifen im nächtlichen Stationsbüro.](./assets/0205-08-morgans-antwort.webp)

Du weißt nun, welche Anwendung im Übungsnetz deine Meldung angenommen hat. Aber eine Adresse und eine Signatur allein verraten dir nicht, wer die Antwort verfasst hat.

**Fortsetzung: 02.06 – Der Name im Register**
