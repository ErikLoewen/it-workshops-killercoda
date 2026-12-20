# Kapitel 02 – Workshop 02.01: Das Rufzeichen der Nachtstation

- **Paketversion:** v1.0-rc3
- **Laufzeitversion:** v1.0-rc2
- **Abnahme:** Praktische Killercoda-Abnahme und Teilnehmerpilot ausstehend; keine Produktionsfreigabe.

Der Workshop ist einschließlich sieben Illustrationen in die Kapitelstruktur
eingebunden. Die [kapitelweite Versionsübersicht](../README.md#versionsübersicht-und-abnahmestatus)
trennt Paketstand, Laufzeitstand und Abnahme.

**Stand der ursprünglichen Paketdokumentation:** 15.12.2026.
**Konzept:** B, freigegebene narrative/didaktische Spezifikation v0.2.
Die folgenden Angaben dokumentieren das gelieferte ZIP-Paket.

## Paketumfang

Das ZIP enthält einen eigenständigen Szenarioordner `01-rufzeichen-der-nachtstation/`. Entpacken ergibt den vollständigen Workshop, einschließlich `index.json`, Teilnehmertexten, Setup/Verify, Musterlösung, Trainerleitfaden, Testplan, Testergebnissen und wiederholbaren Prüfungen. Es enthält sieben freigegebene bzw. zur Sichtprüfung integrierte WebP-Illustrationen in `assets/`, keinen Flag-Watcher, keine Kapitel-01-Dateien, keine Repository-Root-Dateien und keine Kapitel-`structure.json`.

## Lokale Prüfung

```bash
cd 01-rufzeichen-der-nachtstation
./validate-package.sh
```

Falls das Archiv mit einem Programm ohne Unix-Dateirechte entpackt wurde, zunächst gezielt `chmod +x setup.sh verify.sh validate-package.sh` setzen. Die Prüfung setzt Linux, Bash, Python 3 und iproute2 mit einer normalen IPv4-Netzwerkumgebung voraus. Sie startet das Setup nicht und verändert keine Netzwerkeinstellungen. Die optionale Root-Integration nur nach `test-plan.md` in einer entbehrlichen Umgebung ausführen.

## Historische Integrationsanweisung des ZIP-Pakets

Die folgende Anweisung stammt aus der Übergabe vor der Repository-Integration.
Der Workshop ist inzwischen eingebunden. Sie ist keine aktuelle Aufforderung,
den Szenarioordner erneut zu ersetzen oder die Integration zu wiederholen.

Zielpfad im Repository: `kapitel-02-netzwerke-und-dienste/01-rufzeichen-der-nachtstation/`.

1. OpenCode soll den aktuellen Branch, `AGENTS.md`, die Skills und den Zielpfad lesen. Der bei der Konzeption abgerufene Stand von `main` enthielt entgegen der beschriebenen Entfernung noch die historische Fassung; nicht davon ausgehen, dass der Zielpfad leer ist.
2. Bei vorhandenem historischem Szenario nur den freigegebenen 02.01-Ordner vollständig durch dieses Paket ersetzen; keine alten Restdateien beibehalten, keine Änderungen an Kapitel 01, keine anderen Workshops anlegen.
3. Kapitel-`structure.json` prüfen. Eintrag `01-rufzeichen-der-nachtstation` genau einmal aufnehmen, falls noch nicht vorhanden; vorhandene andere Einträge nicht ändern. Falls die Kapitel-README noch historische Aussagen enthält, nur betroffene Angaben nach Freigabe anpassen.
4. Die sieben eingebundenen Illustrationen samt relativen Pfaden und Alt-Texten übernehmen. Browserdarstellung, Lesbarkeit in der schmalen Seitenleiste und Reihenfolge im Finish prüfen.
5. Reale Killercoda-FREE-Sitzung nach Testplan prüfen. Danach statische Prüfungen, `git diff --check`, Dateireferenzen und Kapitel-01-Diff kontrollieren. Keine Veröffentlichung ungeprüfter Inhalte, kein nächster Workshop ohne Freigabe.

## Technische Entscheidungen

- Ein Ubuntu-Backend (`ubuntu`), keine parallelen Szenarien, kein Docker, keine zusätzlichen Dienste.
- `setup.sh` läuft im Intro als Foreground. Es prüft Werkzeuge und einen geeigneten realen IPv4-Zustand, legt ein normales Konto an und startet eine echte interaktive Bash mit definiertem Arbeitsverzeichnis. Kein Teilnehmerpasswort erforderlich, keine sudo-Gruppe vergeben.
- Vorgesehener Laufzeit-Hostname `nachtstation`; falls Plattformrechte das Setzen verhindern, verständlicher Hinweis und Prüfung des tatsächlichen Hostnamens. Keine Änderung von `/etc/hosts`, `/etc/hostname`, Schnittstellen oder Routen.
- Nur falls Tools fehlen: nichtinteraktive Paketinstallation über die Ubuntu-Paketverwaltung mit 90 Sekunden Gesamtlimit (+ maximal 5 Sekunden Kill-After). Teilnehmer führen keine Installation aus. Diese Fallback-Strecke ist lokal nicht praktisch getestet.
- Die Teilnehmer-Shell leert das Terminal vor der Begrüßung. Arbeitsdateien und eigene Setup-/CHECK-Ausgaben sind ASCII; keine erzwungene UTF-8-Locale. Markdown-Texte bleiben UTF-8.
- Bei wiederholtem Setup wird bestehender Fortschritt erhalten, bei frischer Plattform-Sitzung neu aufgebaut. Bei unvollständiger/anderweitig vorhandener Identität kontrolliert abbrechen statt ein vorhandenes Konto übernehmen.
- CHECK arbeitet mit der JSON-Sicht von `ip -j -4 address show`, nicht mit der formatierten Terminalausgabe oder einer vorausgesetzten Route. Er prüft die tatsächlichen Beziehungen, verwendet den echten Benutzernamen/Hostname und akzeptiert jede gültige alternative Nicht-Loopback-Interface-IP-Kombination. Die für Lernende neuen Befehle bleiben `hostname` und `ip address`. Der Checker verändert nichts und liest unter dem Teilnehmerkonto.
- Die Challenge definiert ausdrücklich alle sechs Feldnamen, Format, 32-KiB-Schutzgrenze für die kurze Textdatei und zugelassene alternative Lösungen. Geführtes Protokoll und Challenge sind getrennt. Das Register ist der maschinenprüfbare Endzustand; Verständnis und Arbeitsweg werden separat reflektiert.
- Xebico erscheint erst als fiktionaler Finish-Text. Keine tatsächlich empfangene Netzwerkantwort behaupten. Keine zusätzliche Flag.

## Quellen und Grenzen

Projektdateien 00–10; freigegebene Spezifikation v0.2. Repository [AGENTS.md](https://github.com/ErikLoewen/it-workshops-killercoda/blob/main/AGENTS.md) und Skills, untersucht bei der Konzeption. Offizielle Beispiele für [Ubuntu](https://github.com/killercoda/scenario-examples/tree/main/ubuntu-simple), [Foreground/Background](https://github.com/killercoda/scenario-examples/tree/main/foreground-background-scripts) und [Verify](https://github.com/killercoda/scenario-examples/tree/main/verification) am 15.12.2026 erneut abgefragt. CLI: [ip(8)](https://man7.org/linux/man-pages/man8/ip.8.html), [ip-address(8)](https://man7.org/linux/man-pages/man8/ip-address.8.html). Die Creator-Seite erfordert JavaScript, die FAQ war bei dieser Abfrage nicht erreichbar; die 60-Minuten-Grenze wird gemäß Projektvorgabe verwendet. Realer FREE-Test und Zeitmessung offen (siehe `test-results.md`).
