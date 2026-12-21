# Das Fenster ist offen

> **Navigation:** 5 von 5 Abschnitten. Der Workshop ist erst nach bestandenem Abschluss-CHECK abgeschlossen.

Der Freigabedienst antwortet vom Hafenrelais aus. Du hast selbst einen Netzwerkdienst eingerichtet, den tatsächlichen Listener untersucht und die gewünschte Erreichbarkeit geprüft.

## Was ist hängen geblieben?

Beantworte zuerst aus dem Gedächtnis:

1. Warum ist ein TCP-Listener noch kein vollständiger Nachweis für eine funktionierende Anwendung?
2. Warum verwendet ein entfernter Client die Netzwerkadresse des Servers statt `127.0.0.1`?
3. Was unterscheidet `0.0.0.0` von einer konkreten IPv4-Bindung?
4. Ein Programm läuft später in einer eigenen Container-Netzwerkumgebung und lauscht ausschließlich auf `127.0.0.1`. Weshalb könnte ein Zugriff von außerhalb trotzdem fehlschlagen?

<details>
<summary>Antworten zur Selbstkontrolle</summary>

1. `LISTEN` zeigt die Empfangsbereitschaft; ein Anwendungstest bestätigt etwa eine tatsächlich erwartete HTTP-Antwort.
2. `127.0.0.1` verweist auf die eigene Loopback-Umgebung des Clients.
3. `0.0.0.0` umfasst die lokalen IPv4-Adressen, die konkrete Adresse nur diese eine. Das ist keine clientbezogene Zugriffskontrollliste.
4. Loopback bezieht sich auf die Netzwerkumgebung des Containers. Eine geeignete Bind-Adresse im Container und die spätere Portfreigabe nach außen sind getrennte Dinge. Routing und Filter können den Zugriff ebenfalls beeinflussen.
</details>

Der CHECK weist den technischen Endzustand nach. Deine eigenen Erklärungen zeigen zusätzlich, ob du den Zusammenhang verstanden hast.

---

Du schließt das Fenster. Auf dem Tisch liegt der Papierstreifen, der die Untersuchung ausgelöst hat.

Der Prüfdienst funktioniert wie erwartet. Doch die frühere Nachricht der Leitung Zwei bleibt unerklärt. Der lokale TCP-Listener allein verrät nicht, auf welchem Weg eine Meldung entstanden ist.

Der Empfänger setzt erneut ein.

```text
NACHTSTATION // MORGAN
PRUEFUNG ABGESCHLOSSEN.

LEITUNG ZWEI EMPFAENGT WEITERHIN.
BITTE SENDEN SIE EINE MELDUNG AN XEBICO.
```

![Ein neuer Papierstreifen am Empfänger, dahinter der neblige Hafen.](./assets/0204-07-ausstehende-meldung.webp)

**Fortsetzung: 02.05 – Meldung an Xebico**
