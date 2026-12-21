# Die Leitung ist wieder frei

> **Navigation:** 5 von 5 Abschnitten. Der Workshop ist erst nach bestandenem Abschluss-CHECK abgeschlossen.

Die Nachtzentrale arbeitet wieder. Der Zielport ist korrekt, die Gegenstelle antwortet.

## Was ist hängen geblieben?

Beantworte kurz aus dem Gedächtnis:

- Warum beweist ein laufender Prozess noch keinen funktionierenden Dienst?
- Was unterscheidet eine gültige Konfiguration von einer funktionierenden Konfiguration?
- Was prüfst du nach einem Neustart?

<details>
<summary>Antworten zur Selbstkontrolle</summary>

Ein Prozess kann auf Verbindungen warten, aber seine eigentliche Aufgabe nicht erfüllen. Eine syntaktisch und formal gültige Einstellung kann auf einen nicht verfügbaren Endpunkt verweisen. Nach einem Neustart prüfen wir deshalb Prozess, Listener und die tatsächliche Anwendungsantwort.

</details>

---

Du willst die Schicht im Betriebsbuch abschließen, als die Nachtzentrale eine neue Meldung anbietet.

Rufe sie über den gerade reparierten Dienst ab:

`curl -i --max-time 3 http://127.0.0.1:4281/nachricht`{{exec}}

Du liest die Zeilen ein zweites Mal. Dann siehst du auf den Vorfallbericht.

![Ein Vorfallbericht mit Personalportrait liegt neben der frisch empfangenen Nachricht mit dem Namen JOHN MORGAN.](./assets/0207-08-morgans-nachricht.webp)

Du hast den Bericht nicht übermittelt. Nur den Zielport berichtigt.

Die Nachtzentrale funktioniert.

Zum ersten Mal in dieser Schicht wünschst du dir, sie würde es nicht.

**Fortsetzung: 02.08 – Die Nachtleitung**
