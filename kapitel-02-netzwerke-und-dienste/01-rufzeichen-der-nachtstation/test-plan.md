# Testplan – 02.01

Version v1.0-rc3 | Keine Produktionsfreigabe ohne realen FREE-Praxistest und Projektentscheidung.

## 1. Lokale statische Prüfung und Regression

Im Szenarioordner `./validate-package.sh` ausführen (Linux mit Bash, Python 3, iproute2 sowie mindestens einer IPv4-Schnittstelle zusätzlich zu Loopback). Das Skript kontrolliert JSON, referenzierte Dateien, ausführbare Rechte, Schrittfolge, CHECK-Zuordnung, Markdown-Grundstruktur und führt die Tests des in `verify.sh` eingebetteten Python-Codes aus. Die Tests verwenden kontrollierte Netzwerk-Fixtures sowie eine lesende Abfrage des lokalen Netzzustands.

Optional: `python3 tests/integration-local.py --disposable` ausschließlich auf einer frischen, ausdrücklich entbehrlichen Linux-VM oder in einem geeigneten Container mit root und installiertem pexpect. Erstellt und entfernt das Konto `telegrafist`, sein Home und den Workshop-Statusordner; versucht, den temporären Hostnamen zu ändern und stellt ihn am Ende wieder her. Nicht auf produktiven oder persönlichen Systemen ausführen. Wenn Nano lokal fehlt, ist `--allow-editor-shim` ausschließlich für begrenzte lokale Integrationsprüfungen zulässig; dies testet keine Nano-Bedienung. Keine dieser Optionen ist Teil des Teilnehmer-Workflows.

## 2. Fachliche Testmatrix

| ID | Fall | Erwartung |
|---|---|---|
| T01 | Frischer Start | Setup bereit; normaler Benutzer; Arbeitsordner und drei Dateien vorhanden |
| T02 | Frisches Register | Drei korrekte, drei falsche Felder; CHECK exit != 0 |
| T03 | Nur Hostname korrigiert | CHECK scheitert gezielt an weiterer Schnittstelle/Adresse |
| T04 | Vollständige Musterlösung | CHECK exit 0 |
| T05 | Adresse gehört anderer Schnittstelle | CHECK scheitert mit Zuordnungshinweis |
| T06 | Andere gültige Interface-IP-Kombination | CHECK besteht, falls mehrere vorhanden; sonst Fixture-Test |
| T07 | Zweite IPv4 derselben Schnittstelle | CHECK akzeptiert sie; Fixture-Test falls nötig |
| T08 | Interface unbekannt oder ohne IPv4 | CHECK nennt konkreten Fehler |
| T09 | Loopback als weitere Schnittstelle | CHECK scheitert |
| T10 | Andere 127.x.x.x-Adresse als weitere IPv4 | CHECK scheitert |
| T11 | IPv6, ungültige IPv4, Präfix | CHECK scheitert mit Format-/Adresshinweis |
| T12 | Feld fehlt, doppelt, leer | CHECK nennt Feld und Art des Fehlers |
| T13 | Datei fehlt, falsches Encoding, Verzeichnis, FIFO | CHECK scheitert kontrolliert, blockiert nicht |
| T14 | Zulässige Feldreihenfolge, Leerzeichen, CRLF | CHECK besteht |
| T15 | Alternativer Editor | CHECK besteht; kein Editorzwang |
| T16 | CHECK wiederholen | Gleiches Ergebnis, Register unverändert |
| T17 | Setup erneut in derselben Sitzung | Arbeitsfortschritt bleibt erhalten |
| T18 | Neue FREE-Sitzung | Frischer Ausgangszustand; alte Daten fehlen |
| T19 | Laufzeit-Hostname nicht änderbar | Expliziter Hinweis, tatsächlicher Hostname korrekt prüfbar |
| T20 | Setup-Netz ohne erforderliche IPv4 | Kontrollierter Setup-Fehler, kein scheinbar lösbares Lab |
| T21 | Fehlendes Pflichtwerkzeug | Begrenzter Installationsversuch oder verständlicher Abbruch |
| T22 | Ausführung als root bzw. Teilnehmer | Verifier liest als Teilnehmer; keine Zustandsänderung |
| T23 | Netzwerkzustand vor/nach Lernweg | Interfaces, Adressen und Routen nicht absichtlich verändert |
| T24 | Start mit C-Locale | Arbeitsdateien und eigene CHECK-Meldungen ASCII; Terminal vor Begrüßung geleert |

## 3. Reale Killercoda-FREE-Abnahme (noch offen)

1. Szenario in einer frischen kostenlosen Sitzung über die vorgesehene Repository-Integration oder Testveröffentlichung öffnen. Zeitmessung sofort starten.
2. Leeres Terminal nach Setup, ASCII-Darstellung aller drei Arbeitsdateien und CHECK-Meldungen, Hostname, `whoami`, `pwd`, Prompt, Nano-Verfügbarkeit und `ip address` tatsächlich prüfen. Bei Setup-Fallback die Meldung kontrollieren. Prüfen, ob Foreground-Start und interaktive Bash sauber funktionieren, insbesondere Anklickbefehle und Terminal-Fokus.
3. Alle sichtbaren Schritte in Reihenfolge lesen und bearbeiten; Hilfen und Selbstkontrollen auf- und zuklappen. Ausgaben und Text vergleichen. Geführtes Protokoll mit Nano speichern und erneut lesen.
4. CHECK zuerst am unbearbeiteten Register, dann mit Teilzustand und falscher Zuordnung, schließlich mit vollständiger Lösung ausführen. Prüfe, dass die Dateien nicht verändert werden. Wenn möglich gültige Alternative testen.
5. Prüfen, ob Finish nach erfolgreichem CHECK sinnvoll erreicht wird und der Cliffhanger korrekt dargestellt ist; Verhalten bei übersprungenen Schritten dokumentieren.
6. Neue Sitzung: prüfen, ob alle ursprünglichen Fehler wieder vorhanden sind. Falls die Plattform denselben Setup-Aufruf wiederholt, darf die bestehende Arbeitsdatei nicht überschrieben werden.
7. Dauer inklusive Setup, Lesen, Bearbeiten, Fehlerkorrektur, CHECK erfassen. Kein Rückschluss aus einem reinen Speedrun auf Anfängerzeit. Offene Plattform-/UI-Befunde dokumentieren.

Es gibt keine Traffic-Links, Portfreigaben oder externen Dienste; diese Tests sind für 02.01 nicht anwendbar. Die sieben relativen WebP-Bildreferenzen müssen im realen Killercoda-Browser geladen werden. Lesbarkeit bei 300–400 Pixeln prüfen; Stationsregister vor den Abschlussfragen, Leitung Zwei unmittelbar vor der Xebico-Meldung.

## 4. Pilotprotokoll

Datum, Workshopversion/Commit, Backend, FREE-Konto, Browser und kurze Vorwissensdiagnose notieren. Keine personenbezogenen Daten unnötig erfassen.

| Anonymes Kürzel | Setup min | Pflichtbearbeitung min | Gesamt min | Höchste Hilfestufe | CHECK-Fehlversuche | Erklärung/Transfer (0–2) | Abbruchgrund |
|---|---:|---:|---:|---|---:|---:|---|
| P01 | | | | | | | |
| P02 | | | | | | | |

Planungsziel: ca. 30 min Pflichtpfad, individuelle Reserve bis 45 min und technischer/weiterer Puffer bis 60 min. Als vorläufiges Pilotziel sollen mindestens 90 % innerhalb 55 min abschließen, bei kleiner Gruppe absolute Häufigkeiten und individuelle Zeiten berichten. Technisch bedingte Abbrüche möglichst 0. Bei Zeitüberschreitung zuerst unnötigen Text und Pflichtumfang reduzieren, nicht stillschweigend 60 min als Sollzeit setzen.

## 5. Freigabekriterien

- Keine versteckten fachlichen Anforderungen; keine neue Pflichtsyntax in der Challenge.
- Positiv-, Negativ-, Wiederholungs- und Reset-Tests bestanden.
- Reale FREE-Sitzung und Bedienbarkeit mit tatsächlichen Tools geprüft.
- Zeitbudget anhand realer Bearbeitung überprüft; offene Einschränkungen dokumentiert.
- Projektleitung genehmigt den Workshop nach praktischer Nachkontrolle, Illustration und abschließender Repository-Prüfung.
