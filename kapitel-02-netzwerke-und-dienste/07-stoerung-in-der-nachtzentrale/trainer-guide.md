# Trainerleitfaden – 02.07: Störung in der Nachtzentrale

Version v1.0-rc3 | geplante Dauer 30 Minuten | illustrierter Release Candidate.

## Zielgruppe und Vorwissen

Linux-Grundlagen aus Kapitel 01; insbesondere 01.07 (Betriebsprotokoll, cp, Nano, Validieren, Anwenden). 02.01–06 vermitteln Identität/Loopback, Route/Ping, ss und ps, lokaler HTTP-Server, HTTP-Fehler und DNS/NSS. Nichts davon erneut ausführlich unterrichten.

## Beobachtbare Ziele und Nachweise

| Ziel | Lernhandlung / Nachweis |
|---|---|
| Dienstzustand bestimmen | Status, ss, PID bei Bedarf ps; aktiver Prozess vs. fehlgeschlagener Start |
| Logs auswerten | Reale Meldung zum ungültigen Port bzw. Verbindungsfehler finden |
| Hypothesen testen | Vorhersage, direkter Test, Vergleich von lokalem HTTP 502 und funktionierender Gegenstelle |
| Konfiguration sicher anwenden | Original sichern, einen Wert ändern, check-config, start/restart |
| Funktion prüfen | HTTP 200 mit fachlich passendem Body, CHECK der Nachtzentrale |
| Transfer | Fehlerhafter, aber formal gültiger Port im Hauptdienst selbstständig diagnostiziert |

CHECK bestätigt den Endzustand, nicht Denkprozess oder eigenständige Bearbeitung. Keine Flag.

## Zeitplanung (Hypothese, keine gemessene Pilotzeit)

| Abschnitt | min | Trainerfokus |
|---|---:|---|
| Intro/Setup | 2 | Sicherer Teilnehmerkontext, Anschluss an Morgan |
| 1 Verbindung | 4 | Vorhersage und Abruf früherer Werkzeuge |
| 2 Dienststatus | 5 | Status vs. realer Listener, Startlog lesen |
| 3 Reparatur | 5 | Modellierter Konfigurationszyklus, Datei vs. laufender Dienst |
| 4 Dienstfunktion | 4 | Lokaler 502 ist eine HTTP-Antwort; Hypothese bilden |
| Challenge | 8 | Hilfe abbauen, selbstständig reparieren |
| CHECK und Finish | 2 | Nachricht abrufen, Reflexion |
| Summe | 30 | 15 min individuelle und 15 min technische Reserve |

Setup kann bei fehlenden Paketen mehr Zeit benötigen. Wartezeit getrennt erfassen. Bei Überschreitung zuerst optionale PID- und stop/start-Vertiefung sowie Story-Lesezeit reduzieren.

## Didaktische Leitentscheidungen

- P04 systematische Hypothesenprüfung und P05 Konfigurationszyklus (Projektdatei 03); kurze Vorhersage und Selbst-Erklärung nach realen Ausgaben.
- Vollständiges Beispiel am Prüfdienst, Transfer im Hauptdienst. Drei Hinweise und vollständige Lösung für die Challenge; Hilfe ohne Sanktion.
- Kontrastpaar: fehlgeschlagener Start ohne Listener vs. aktiver Listener mit HTTP 502. Beide Fehler haben unterschiedliche Ursachen, liegen in getrennten Diensten. DNS, Routing und Leitung Zwei sind bereits stabil.
- 02.08 bleibt die kombinierte Diagnose mehrerer Netzwerkprobleme vorbehalten.
- Echte Prozess- und HTTP-Mechanik; keine gefälschten systemd-Ausgaben. dienstctl ist ein Lab-Werkzeug. Die Befehle sind nicht als allgemeingültige Linux-CLI zu vermitteln.
- Für Docker anschlussfähig: laufender Prozess ≠ funktionierende Anwendung, Logs lesen, Konfiguration erst beim neuen Prozess übernehmen, direkte Anwendungsprüfung.

## Erwartete Beobachtungen und häufige Fehlvorstellungen

| Beobachtung | Interpretation |
|---|---|
| Ping funktioniert | ICMP erreichbar, kein Beweis für HTTP |
| Prüfdienst nicht aktiv, kein 4280-Listener | Startfehler anhand Log belegt; gestoppte Dienste können gleich aussehen |
| check-config gültig | Eingaben akzeptiert; keine Netzwerkprüfung |
| Lokaler Dienst antwortet mit 502 | HTTP-Verbindung zum lokalen Dienst steht; Weiterleitung liefert keine erfolgreiche Antwort |
| Direkt per Name auf 4282 HTTP 200 | Der vorgesehene Dienst und seine Auflösung funktionieren |
| Gespeicherter Port korrigiert, weiterhin 502 | Laufende Anwendung hat alte Konfiguration; restart erforderlich |
| Nachricht nach CHECK | Echter Lab-Abruf, keine verifizierte menschliche Identität |

Bei Fehlversuchen zunächst nach dem Befund fragen, nicht Lösung vorlesen: Was erwartest du? Welcher Test unterscheidet deine Hypothesen? Welcher konkrete Logeintrag passt zum beobachteten Fehler?

## Technik und Rechte

Ubuntu-Backend, drei Netz-Namespace-Topologie entsprechend 02.06. Alle Resolver-Dateien werden im Teilnehmer-Mountkontext read-only vorbereitet. Dienste laufen als telegrafist, Gegenstelle und DNS nach Privilegienabgabe als xebico-svc. Keine sudo-Freigabe, keine Host-Dienständerung, keine Host-veth/NAT. Das Lab-Werkzeug verwaltet nur zwei fest definierte Namen und lokale Endpunkte. Die Statusermittlung kontrolliert PID, Startzeit, Prozesskommando, UID, Namespace und Resolver-Ansicht. Start/Neustart verwendet echte Kindprozesse und begrenzte Wartezeiten; Prozesssignale sind durch pidfd abgesichert. Das ist keine zusätzliche Sicherheitsgrenze gegenüber der übergeordneten Creator-VM.

Der Prozess lädt nur beim Start die Datei; check-config prüft Format, Pflichtschlüssel und im Lab zugelassene Zielports, nicht Erreichbarkeit. Die HTTP-Anwendung leitet ausschließlich begrenzte GETs zu festem Lab-Namen weiter; Port 4283 ist absichtlich unbelegt. /health zeigt nur lokale Bereitschaft; fachlich relevant sind /status und /nachricht.

## Narrative Führung

Schriftstücke aus 02.06 bleiben unverändert. Die persönliche Spannung steigt, wenn Morgan über Dinge zu wissen scheint, die nicht Teil der technischen Anfrage waren. Die Fehlkonfiguration wird vollständig technisch aufgelöst. Die Signatur authentifiziert keine Person; die Geschichte erklärt nicht, wer antwortet oder was Xebico ist.

## Pilot und Abnahme

Zeit ab Sitzungsstart messen, Hint-Nutzung, CHECK-Fehlversuche, technische Abbrüche und Transferantwort erfassen. Reale FREE-Sitzung, frischer Start, Wiederholung, Reset und Reconnect separat dokumentieren. Lokale Tests sind keine Live- oder Lernwirksamkeitsmessung. Siehe test-plan.md und TEST-RESULTS.md.
