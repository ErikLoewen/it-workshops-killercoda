# Wer hat hier eigentlich Dienst?

> **Fortschritt:** Abschnitt 1 von 5 · `██░░░░░░░░` · 20 %

Der Arbeitsplatz ist vorbereitet. Neben dem Terminal liegen die Unterlagen der vorherigen Schicht.

![Der Telegraphist hält die Schichtübergabe am Schreibtisch mit grüner Lampe und Morsetaste.](./assets/0201-schichtuebergabe.webp)

*Die abgebildete Checkliste gehört zur Geschichte. Maßgeblich ist der folgende Arbeitsauftrag.*

Bevor du irgendetwas änderst, verschaffst du dir einen Überblick. Kennst du ja schon.

## Dein Auftrag

Du nutzt deine Linux-Kenntnisse aus Kapitel 01. Die Bereitschaft erkennst du
an der Meldung `Nachtstation bereit` und dem anschließenden Prompt des
Kontos `telegrafist`. Verändere nur die Unterlagen, keine Netzwerkeinstellungen.

Finde selbstständig heraus:

- Unter welchem Benutzerkonto arbeitest du?
- In welchem Verzeichnis befindest du dich?
- Welche Dateien liegen dort?

Lies anschließend `dienstanweisung.txt` und `uebergabeprotokoll.txt`. Das Übergabeprotokoll ist deine Arbeitsunterlage; das Stationsregister kommt erst später dran.

## Was vermutest du?

Im Übergabeprotokoll steht `telegrafist` als Rechnername. Ist das wirklich der Name des Rechners oder könnte etwas anderes damit gemeint sein? Merke dir deine Vermutung. Im nächsten Schritt überprüfen wir sie.

<details>
<summary>Hinweis 1 – Orientierung</summary>

Du hast im Leuchtturm gelernt, deine Identität und deinen Standort zu überprüfen.

</details>

<details>
<summary>Hinweis 2 – Werkzeuge</summary>

`whoami` zeigt dein Benutzerkonto, `pwd` deinen Standort und `ls` den Inhalt des aktuellen Verzeichnisses.

</details>

<details>
<summary>Hinweis 3 – Unterlagen lesen</summary>

Verwende `cat` mit dem jeweiligen Dateinamen. Du solltest in `~/nachtstation` arbeiten. Falls nicht, wechsle dorthin.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
whoami
pwd
ls
cat dienstanweisung.txt
cat uebergabeprotokoll.txt
```

Erwartet werden `telegrafist` und `/home/telegrafist/nachtstation`. Falls du in einem anderen Ordner bist, wechsle mit `cd ~/nachtstation` dorthin und lies die Dateien erneut. Der Eintrag im Protokoll könnte das Benutzerkonto mit dem Rechnernamen verwechseln.

</details>
