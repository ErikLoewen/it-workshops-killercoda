# Der Mann im Register

> **Navigation:** 5 von 5 Abschnitten. Der Workshop ist erst nach bestandenem Abschluss-CHECK abgeschlossen.

Die Namensauflösung ist berichtigt. Beide Namen führen zur vorgesehenen HTTP-Anwendung.

## Was ist hängen geblieben?

Beantworte zuerst aus dem Gedächtnis:

1. Was ist der Unterschied zwischen einem DNS-Namen und einer IP-Adresse?
2. Warum können `dig` und `getent hosts` unterschiedliche Adressen anzeigen?
3. Was prüfst du, wenn eine Anwendung per IP funktioniert, per Name aber nicht?
4. Kann eine richtige Namenszuordnung die Identität eines Absenders beweisen?

<details>
<summary>Antworten zur Selbstkontrolle</summary>

1. Ein Name ist eine Bezeichnung. Eine IP-Adresse wird für die Netzwerkkommunikation verwendet; mehrere Namen können auf dieselbe Adresse zeigen.
2. `dig` fragt DNS direkt ab. `getent` verwendet die Systemauflösung, die hier zuerst die Hosts-Datei berücksichtigt.
3. Vergleiche DNS-Abfrage und Systemauflösung, untersuche die lokale Zuordnung und prüfe danach die wirkliche HTTP-Antwort.
4. Nein. Eine Namenszuordnung bezeichnet eine Adresse, nicht die tatsächliche Person hinter einer Antwort.
</details>

Der CHECK weist den funktionierenden Endzustand nach. Deine Erklärung zeigt zusätzlich, ob du den Zusammenhang verstanden hast.

---

Auf dem Schreibtisch liegt noch das Stationsregister. Die Antwort der Gegenstelle enthält eine Personalreferenz. Du vergleichst sie mit den Unterlagen.

`cat stationsregister.txt`{{exec}}

Die Referenz verweist auf einen archivierten Vorfallbericht.

`cat archiv/vorfall-H-26.txt`{{exec}}

![Geöffnete Archivschublade mit altem Vorfallbericht und Personalportrait.](./assets/0206-07-archivierter-vorfallbericht.webp)

Du legst den Vorfallbericht neben die letzte empfangene Meldung.

Noch einmal vergleichst du den Namen.

John Morgan.

Vier Tage zuvor wurde sein Tod bestätigt. Seitdem steht sein Name nicht mehr im Dienstregister.

Dennoch trägt die Nachricht auf deinem Schreibtisch seine Signatur.

![Ein archivierter Vorfallbericht mit Personalportrait liegt neben einem frisch empfangenen Papierstreifen, der den Namen JOHN MORGAN trägt.](./assets/0206-08-morgans-signatur.webp)

Die Adresse stimmt. Die Leitung funktioniert. Wer tatsächlich geantwortet hat, weißt du nicht.

**Fortsetzung: 02.07 – Störung in der Nachtzentrale**
