# Eine alte Abschrift entfernen

> **Fortschritt:** Abschnitt 2 von 6 · `███░░░░░░░` · 33 %

`rm` entfernt hier eine einzelne, eindeutig entbehrliche Datei. Es gibt in
diesem Ablauf keinen Papierkorb.

Für jede Löschung gilt die kurze Routine:

```text
Standort prüfen → Ziel prüfen → Wirkung vorhersagen
        → Befehl selbst tippen → Ergebnis kontrollieren
```

Passende Folge: `pwd` → `ls ZIEL` → Befehl → `ls`.

Prüfe vor dem Löschen Standort und Ziel:

```bash
pwd
ls arbeitstisch/alte-abschrift.txt
```

Sage voraus, was fehlen und was erhalten bleiben soll. Tippe dann selbst:

`rm arbeitstisch/alte-abschrift.txt`{{}}

Kontrolliere das Ergebnis mit `ls arbeitstisch`. Das Original, die Sicherung,
die volle Kiste und die eingestürzte Ecke dürfen dadurch nicht betroffen sein.
