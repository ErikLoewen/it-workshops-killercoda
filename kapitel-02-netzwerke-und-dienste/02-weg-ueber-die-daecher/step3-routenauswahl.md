# Wohin geht die Nachricht?

Wir kennen jetzt die Routingtabelle. Doch welche Route wählt Linux für eine bestimmte Adresse?

## Neuer Befehl: ip route get

`ip route get 10.26.2.20`{{exec}}

Der Befehl fragt den Kernel nach der Routenauswahl zu genau diesem Ziel. Er sendet dabei kein Testpaket.

Beispiel für die erwartete Ausgabe (weitere Angaben können hinzukommen):

```text
10.26.2.20 via 10.26.1.1 dev dach0 src 10.26.1.10
```

- 10.26.2.20 ist das Ziel.
- via 10.26.1.1 bezeichnet den nächsten Hop, nicht die Zieladresse.
- dev dach0 bezeichnet die Ausgangsschnittstelle.
- src 10.26.1.10 bezeichnet die gewählte Quelladresse.

Das Gateway entscheidet anschließend anhand seiner eigenen Routingtabelle über die Weiterleitung. Wir können aus dieser Ausgabe nicht sämtliche Stationen des Weges ablesen.

## Dein Auftrag

Sage voraus, ob bei einer Anfrage zur Adresse des Dachrelais (10.26.1.1) ebenfalls ein via erscheint. Passe danach den neuen Befehl selbstständig an.

Vergleiche beide Ausgaben. Was unterscheidet den direkten Weg zum Dachrelais von der Route zum Hafenrelais?

<details>
<summary>Hinweis 1 – Vorhersage</summary>

Liegt das Ziel im Netz der Nachtstation?

</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

Verwende ip route get.

</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Ersetze nur die Zieladresse im Beispiel. Suche nach via, dev und src.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ip route get 10.26.2.20
ip route get 10.26.1.1
```

Die Route zum Hafenrelais enthält via 10.26.1.1. Beim direkten Ziel 10.26.1.1 steht kein via. Beide Wege nutzen dach0, aber nur der erste übergibt das Paket an einen Router zur Weiterleitung.

</details>

## Kurz nachgedacht

Beweist eine Ausgabe von ip route get, dass die Gegenstation tatsächlich antwortet?

<details>
<summary>Selbstkontrolle</summary>

Nein. Sie beschreibt die gewählte Route, nicht den erfolgreichen Transport oder die Antwort eines Empfängers. Dafür benötigen wir einen tatsächlichen Test.

</details>
