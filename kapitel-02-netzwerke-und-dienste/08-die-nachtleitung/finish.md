# Die letzte Übertragung

> **Navigation:** 4 von 4 Abschnitten. Der Workshop ist erst nach bestandenem Abschluss-CHECK abgeschlossen.

Die Prüfleuchte bleibt grün. Die Nachtzentrale erhält wieder Antworten.

Im Betriebsbuch steht eine letzte Nachricht aus. Rufe sie über den gerade reparierten Dienst im Terminal ab:

`curl -i --max-time 3 http://127.0.0.1:4281/nachricht`{{exec}}

Lies die vollständige Antwort. Öffne erst dann die letzte Eintragung.

<details>
<summary>Nach dem Abruf – die letzte Eintragung im Betriebsbuch</summary>

Du überprüfst die Kontaktadresse ein letztes Mal. `10.26.1.10`.

Deine eigene Station.

Dein Blick bleibt an der Objektbezeichnung hängen. `SOL-III`. Der dritte Planet unseres Sonnensystems.

Sieben Untersuchungen lang hast du versucht, die Herkunft der Nachrichten zu bestimmen. Vielleicht war Xebico niemals der Name einer Stadt, sondern die Bezeichnung des Ortes, über den berichtet wurde.

Du blickst auf den Vorfallbericht. Morgans Name steht immer noch dort.

![Frisch gedruckte Nachricht mit XEBICO und OBJECT: SOL-III neben Morgans Personalakte.](./assets/0208-05-letzte-uebertragung.webp)

Der Telegraph kommt zum Stillstand.

Draußen regnet es weiter.

![Leere Nachtstation mit stillstehendem Telegraphen und regennassen Fenstern.](./assets/0208-06-nachtstation.webp)

![Nebelverhangene Hafenstadt mit einem beleuchteten Fenster der Nachtstation auf dem Hügel.](./assets/0208-07-hafenstadt.webp)

![Die teilweise beleuchtete Erde in der Dunkelheit des Weltalls.](./assets/0208-08-sol-iii.webp)

![Winzige Erde im Zentrum einer gewaltigen augenförmigen kosmischen Nebelstruktur.](./assets/0208-09-beobachtung.webp)

</details>

---

## Was wissen wir tatsächlich?

Die Gegenstelle im isolierten Lab hat die Kontaktadresse aus der tatsächlichen TCP-Verbindung ermittelt. Die lokale Nachtzentrale hat den Antwortinhalt weitergereicht. Die Adresse beweist weder einen astronomischen Ursprung der Übertragung noch eine menschliche Identität. Die astronomische Zuordnung im Nachrichtentext gehört zur Geschichte.

Beantworte kurz aus dem Gedächtnis:

- Wie hast du Namensauflösung, Dienstzustand und Zielport voneinander abgegrenzt?
- Warum reicht ein laufender Prozess oder erfolgreicher Ping nicht als Funktionsnachweis?
- Welche Aussage über die Gegenstelle ist technisch belastbar, welche nicht?
- Wie würdest du später überprüfen, ob eine Anwendung in einem Docker-Container wirklich funktioniert?

<details>
<summary>Antworten zur Selbstkontrolle</summary>

Direkte HTTP-Anfrage, `dig` und `getent`, Listener, Dienststatus, Logs und die tatsächlich angewendete Konfiguration liefern unterschiedliche Befunde. Eine erfolgreiche Status- und Nachrichtenantwort weist die konkrete Anwendungsfunktion nach. Eine Netzwerkadresse bezeichnet einen beobachteten Kommunikationsendpunkt, nicht automatisch dessen Betreiber, Standort oder Identität.

Auch in Container-Netzwerken müssen Adressierung, Namensauflösung, Ports, Bind-Adressen, Dienstzustände und Anwendungsantworten gemeinsam untersucht werden. Docker selbst wird erst im nächsten Kapitel eingeführt.
</details>

Der CHECK weist den technischen Endzustand nach, nicht die Qualität deiner eigenen Begründung.

**Ende von Kapitel 02 – Die Nachtleitung**
