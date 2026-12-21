# Die Kopie bleibt

> **Fortschritt:** Abschnitt 1 von 6 · `██░░░░░░░░` · 17 %

Du arbeitest als `waerter` am Rechner `leuchtturm` und startest hier:

```text
waerter@leuchtturm:~/leuchtturm/obergeschoss/kartenraum$
```

Der Kartenraum ist so vorbereitet:

```text
kartenraum/
├── original/
│   └── erste-spur.txt
├── sicherung/
├── arbeitstisch/
│   ├── vorlage.txt
│   ├── alte-abschrift.txt
│   ├── leere-mappe/
│   └── volle-kiste/
│       └── inhalt.txt
└── eingestuerzte-ecke/
    ├── nasse-notiz.txt
    └── splitter/
        └── rest.txt
```

`original/erste-spur.txt` gehört `root` und ist nur lesbar. Du kannst sie
prüfen und kopieren, aber als `waerter` weder überschreiben noch entfernen.
Die übrigen Arbeitsbereiche gehören dir.

Neu sind `cp`, `rm`, `rmdir` und `rm -r`. `mv`, `pwd`, `ls` und `cat` kennst
du bereits.

`cp QUELLE ZIEL` erzeugt am Ziel eine zusätzliche Datei. Anders als bei
`mv` bleibt die Quelle an ihrem bisherigen Ort.

> `cp` → Quelle bleibt, Kopie entsteht
>
> `mv` → Objekt wechselt Namen oder Ort

Probiere es zunächst mit der Vorlage. Dieser erste neue Befehl ist anklickbar:

`cp arbeitstisch/vorlage.txt arbeitstisch/vorlage-kopie.txt`{{exec}}

Prüfe anschließend selbst:

```bash
ls arbeitstisch/vorlage.txt arbeitstisch/vorlage-kopie.txt
cat arbeitstisch/vorlage.txt
cat arbeitstisch/vorlage-kopie.txt
```

Welche zwei Pfade existieren jetzt? Was wäre nach einem entsprechenden `mv`
anders? Eine fehlende Erfolgsmeldung ist normal; der kontrollierte Zustand
entscheidet.

Die wichtige `erste-spur.txt` kopierst du erst in der Abschlussaufgabe.
