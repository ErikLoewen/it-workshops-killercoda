# Das Rufzeichen der Station

> **Fortschritt:** Abschnitt 2 von 5 · `████░░░░░░` · 40 %

`telegrafist` steht im Protokoll als Name der Station. Unter diesem Namen arbeitest allerdings auch du gerade am Rechner.

Das sind zwei verschiedene Dinge. Schauen wir uns an, wie der Rechner tatsächlich heißt.

## Benutzername und Hostname

Ein Linux-System kann verschiedene Benutzerkonten besitzen. `whoami` zeigt, unter welchem Konto du gerade arbeitest.

Der **Hostname** ist dagegen der lokale Name des Systems. Du hast ihn bereits im Prompt des Leuchtturms gesehen.

![Ein Host mit dem Namen nachtstation und drei beispielhaften Konten; whoami zeigt das aktuelle Konto telegrafist.](./assets/0201-benutzer-und-hostname.webp)

*`wartung` und `archiv` sind nur beispielhafte Benutzerkonten.*

## Neuer Befehl: hostname

`hostname`{{exec}}

Ohne Argument zeigt der Befehl den aktuellen Hostnamen an. Er verändert nichts. Wir brauchen die einzelne Ausgabezeile, nicht den ganzen Prompt.

Beispiel (deine Ausgabe ist maßgeblich):

```text
telegrafist@nachtstation:~/nachtstation$ whoami
telegrafist
telegrafist@nachtstation:~/nachtstation$ hostname
nachtstation
```

## Jetzt bist du dran

Vergleiche die beiden Ausgaben mit deiner Vermutung aus Schritt 1. Welcher Name gehört ins Feld `Rechnername`?

Korrigiere ausschließlich diesen Eintrag in `uebergabeprotokoll.txt` mit einem Editor deiner Wahl, beispielsweise Nano. Lies die gespeicherte Datei anschließend erneut. Den zweiten Eintrag lässt du vorerst stehen.

<details>
<summary>Hinweis 1 – Welcher Name?</summary>

Der Rechnername bezeichnet das System, nicht die Person oder das Benutzerkonto.

</details>

<details>
<summary>Hinweis 2 – Datei öffnen</summary>

Verwende den aus Kapitel 01 bekannten Editor `nano uebergabeprotokoll.txt`.

</details>

<details>
<summary>Hinweis 3 – Speichern und prüfen</summary>

In Nano speichert Strg+O, Enter bestätigt den Dateinamen und Strg+X beendet den Editor. Mit `cat` kontrollierst du anschließend den Inhalt.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
whoami
hostname
nano uebergabeprotokoll.txt
```

Ersetze nur den Wert hinter `Rechnername:` durch die einzelne Ausgabe von `hostname`. Speichere und verlasse Nano wie oben beschrieben.

```bash
cat uebergabeprotokoll.txt
```

Der Eintrag muss mit dem tatsächlich angezeigten Hostnamen übereinstimmen, normalerweise `nachtstation`.

</details>

## Kurz nachgedacht

Wenn sich ein anderer Benutzer an demselben Rechner anmeldet, muss sich dadurch auch der Hostname ändern? Begründe deine Antwort.

<details>
<summary>Erklärung zur Selbstkontrolle</summary>

Nein. Ein gewöhnlicher Benutzerwechsel ändert das Benutzerkonto, nicht den Hostnamen. Beide Namen beschreiben unterschiedliche Eigenschaften des Systems.

</details>
