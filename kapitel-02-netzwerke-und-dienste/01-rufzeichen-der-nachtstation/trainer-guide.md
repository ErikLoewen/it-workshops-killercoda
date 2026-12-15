# Trainerleitfaden – 02.01

Stand: 15.12.2026 | Spezifikation v0.2 freigegeben, Implementierung v1.0-rc1 | FREE-Praxistest ausstehend.

## Zielgruppe und Kompetenzanschluss

Erwachsene mit abgeschlossenen Linux-Grundlagen. Tatsächlich in Kapitel 01 vermittelt: `whoami`, `pwd`, `ls`, `cd`, `cat`, Textdateien, Ausgabeumleitung, Nano, sichere Konfigurationsarbeit und grundlegende Diagnose. `hostname` ist als Rechnername im Prompt bereits konzeptionell bekannt, wird hier als Teilnehmerbefehl eingeführt; `ip address` ist neu. Keine Voraussetzung: Subnetting, Routing, DNS, Ports, Docker, `sudo`, `systemctl`.

## Zeitplanung (ab Sitzungsstart)

| Phase | Min. | Lernhandlung |
|---|---:|---|
| Intro + Setup | 2 | Auftrag und Ziel verstehen |
| 1 Orientierung | 3 | Bekannte Befehle abrufen, Unterlagen lesen, Hypothese |
| 2 Hostname | 4 | Beispiel, Ist-Zustand, Protokollkorrektur, Erklärung |
| 3 Interfaces/IPv4 | 6 | Vorhersage, Ausgabe analysieren, Zuordnungen bilden |
| 4 Loopback | 5 | Kontrast, Fehler erkennen, korrigieren, erklären |
| 5 Challenge | 7 | Eigenständig sechs Registerwerte prüfen und korrigieren |
| CHECK, Reflexion, Finish | 3 | Technische Prüfung, Abruf, Transfer, Story |
| Pflichtpfad | 30 | Planungswert, nicht gemessene Lernzeit |
| Individuelle Reserve | 15 | Hinweise, Tippfehler, Korrekturen |
| Technischer/weiterer Puffer | 15 | Verzögerung, Fragen, zusätzlicher Puffer |
| FREE-Grenze | 60 | Kein reguläres Bearbeitungsziel |

## Constructive Alignment

| Lernziel | Lernhandlung | Nachweis |
|---|---|---|
| L01 Benutzer und Hostname ermitteln/unterscheiden | 1–2: Vergleich und Korrektur | Register, Selbst-Erklärung |
| L02 Schnittstellen identifizieren | 3: Abschnitte zählen und lesen | Interface-Felder im Register |
| L03 IPv4 zuordnen | 3: inet-Zeilen zu Interface verbinden | Reale Interface-IP-Beziehung im CHECK |
| L04 Loopback unterscheiden und erklären | 4: Gegenstationsbehauptung widerlegen | Register, Transferfrage im Finish |
| L05 Falsche Identitätsangaben korrigieren | 5: verändertes Dokument ohne offenen Lösungsweg | Korrekter Endzustand, beobachtete Arbeitsweise |

## Wissenschaftliche Designbegründung

- Retrieval Practice (Roediger & Karpicke): vertraute Befehle zu Beginn ohne offene Befehlsliste abrufen.
- Worked Examples (van Gog et al.) und Cognitive Load (Sweller): zwei neue Pflichtbefehle; gekürzte, realistische Ausgabe mit unmittelbar zugeordneten Erklärungen; kein Subnetting oder Routing.
- ICAP (Chi & Wylie) und Self-Explanation (Bisra et al.): Vorhersagen und eigene Begründungen, nicht nur Adressen abschreiben.
- Scaffolding/Fading: erste Befehle anklickbar, dann selbst ausführen, anschließend eigenständige Korrektur eines separaten Registers; drei Hinweise plus vollständiger Lösungsweg, in der Challenge ein zusätzlicher Zwischenhinweis.
- Formative Assessment (Black & Wiliam; Hattie & Timperley): konkret rückmelden, korrigieren und erneut prüfen, ohne das Register durch CHECK zu verändern.
- Constructive Alignment (Biggs): tatsächliche Schnittstellen-Adress-Beziehung als Prüfkonstrukt; keine Prüfung des gewählten Editors oder einer Befehlsreihenfolge.

Details und Literatur: Projektdateien 01, 03 und 06; Repository-Skill `skills/01-workshopdidaktik-evidenzbasiert.md`. Die Prinzipien sind empirisch begründete Designentscheidungen, keine gemessene Lernwirksamkeit dieses Workshops.

## Typische Fehlvorstellungen und Hilfen

| Beobachtung | Intervention |
|---|---|
| Prompt als vollständigen Hostnamen eingetragen | Welche einzelne Zeile liefert hostname? |
| Benutzername und Hostname verwechselt | Was beantwortet whoami, was hostname? |
| inet6 als IPv4 gelesen | Auf den Unterschied zwischen inet und inet6 lenken. |
| Präfix mit eingetragen | Aufgabenformat: Adresse vor dem Schrägstrich. Präfix in 02.02 vertiefen. |
| Adresswerte aus dem Beispiel kopiert | Reale Ausgabe der eigenen Sitzung erneut vergleichen. |
| Interface und Adresse verschiedener Abschnitte | Den gemeinsamen Abschnitt als Beleg suchen lassen. |
| Loopback als fremde Station oder Beweis eines Senders interpretiert | Zwei Rechner mit derselben Loopback-Adresse gedanklich vergleichen. |
| UNKNOWN bei lo als Defekt gewertet | UNKNOWN ist hier nicht automatisch ein Fehler; keine Netzwerkeinstellungen ändern. |
| IP vorhanden = von außen erreichbar | Zuordnung ist kein Erreichbarkeitstest; Folgeworkshop. |
| Verzeichnis oder Datei verwechselt | pwd, ls, cat; bekannten Nano-Speicherweg bei Bedarf abrufen. |

## Beobachtungs- und Transferfragen

Lass zunächst ohne Hinweis erklären, was die jeweilige Ausgabe beweist. Bei Bedarf Hinweise ohne Sanktion öffnen. Keine Geschwindigkeitspunkte. Kurze Abschlussbewertung pro Erklärung: 0 = falsch/fehlend, 1 = passende Beobachtung ohne nachvollziehbaren Schluss, 2 = richtige Beobachtung und kausal passende Erklärung. Technischen CHECK getrennt erfassen.

Optional für schnelle Teilnehmer nach Abschluss: Warum könnte eine Schnittstelle mehrere IPv4-Adressen haben? Nur auf Grundlage der bisher beobachteten Adresszuordnung erklären; keine zusätzlichen Pflichtbefehle. In 02.02 die erlernten Befehle ohne unmittelbar eingeblendete Lösung abrufen.

## Narrative Kontinuität

Alltägliche Nachtschicht, fehlerhafte Unterlagen, erste Nachricht auf Leitung Zwei. Kein John Morgan, keine konkrete Adresse Xebicos, keine Erklärung des Signals. Die Meldung ist ein fiktionaler Finish-Text, keine gemessene Netzwerkantwort. Kein Watcher, keine Flag, keine externe Pflichtkommunikation. Story und technische Fakten getrennt halten.

## Technische Begleitung

Vor dem Start: Bereitschaftsmeldung abwarten, Prompt und Teilnehmerkonto kontrollieren. Setup führt tatsächlich in eine unprivilegierte interaktive Bash. Falls das Backend den Hostnamen nicht ändern lässt, den tatsächlich gemeldeten Namen verwenden; das ist kein Lernfehler. Bei anhaltendem Setup-Fehler frische Sitzung; keine eigenmächtige Reparatur des Plattformnetzes. Die drei Arbeitsdateien entstehen pro Sitzung neu. Wiederholtes Setup in derselben vorbereiteten Sitzung erhält die Unterlagen. Keine Abhängigkeit von Kapitel 01 oder weiteren Sitzungen.

Die abschließende Prüfung ist lesend. Bei mehreren gültigen Adressen sind alle passenden Kombinationen erlaubt. Bei einem technischen Fehler (fehlende Netzwerkgrundlage/Werkzeug) nicht als fachlich falsche Teilnehmerantwort werten.
