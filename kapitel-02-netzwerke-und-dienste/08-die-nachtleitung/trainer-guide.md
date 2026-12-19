# Trainerleitfaden – 02.08 Die Nachtleitung

## Ziel und Rahmen

Integrativer Praxistransfer, keine Einführung neuer Pflichtbefehle. Voraussetzungen: Kapitel 01 und 02.01–07. Regulär 30 Minuten ab Sitzungsstart; 15 Minuten individuelle Reserve, 15 Minuten weiterer Puffer. Kein künstlicher Story-Zeitdruck. Alle Hilfen freiwillig und aufklappbar.

| Phase | Min. | Beobachtbare Leistung |
|---|---:|---|
| Setup/Intro | 3 | Arbeitsplatz und Auftrag verstanden |
| Netzwerkweg | 4 | Richtiger Weg, Quelladresse, ICMP und HTTP getrennt |
| Namensauflösung | 6 | Vergleich DNS/NSS, minimaler Eingriff, erneuter Test |
| Prüfdienst | 4 | Gültige Datei, kontrolliert gestoppt, starten und prüfen |
| Challenge | 9 | Portfehler begründen, sichern, korrigieren, validieren und anwenden |
| CHECK/Finish | 4 | Gesamtzustand prüfen, Nachricht tatsächlich abrufen, Reflexion |
| Summe | 30 | Planungswert, nicht gemessene Zeit |

## Didaktische Führung

- Einstieg: Vorwissen aus 02.01–05 ohne erneute Theorie abrufen.
- Vorhersage: Direkte HTTP-Antwort funktioniert, Name nicht – welche Hypothese?
- Diagnose: unterschiedliche reale Symptome (curl-Verbindungsfehler, erfolgreicher DNS-Lookup, fehlender Listener, HTTP 502). Keine Fehlermeldung allein als eindeutiger Ursachenbeweis.
- Anwendung: bekannter sicherer Konfigurationszyklus aus 01.07/02.07.
- Challenge: keine neuen Befehle und keine vollständig sichtbare Befehlsfolge. Hinweise nach Konzept, Werkzeug, Struktur, vollständigem Lösungsweg.
- Transfer: Erklärung des realen Endpunkts und der Grenze des Befunds; Docker als Ausblick (kein Docker-Befehl).

Die Arbeitsstrategie folgt den Projektpatterns P03 (Kontrast), P04 (Hypothesentest), P05 (sicherer Zyklus), P06 (Hilfeleiter), P08 (Integration). Die Studienreferenzen in 01 und 06 begründen das Design, nicht eine gemessene Wirksamkeit.

## Typische Schwierigkeiten

| Befund | Trainerimpuls |
|---|---|
| Ping erfolgreich, trotzdem HTTP-Fehler | Teste denselben HTTP-Pfad direkt, über den Namen und lokal. |
| dig richtig, getent falsch | Welche Quelle verwendet Linux in diesem Lab zuerst? |
| Nano kann Mount-Datei nicht ersetzen | Ausschließlich bekannte Kopie-in-place-Methode aus 02.06. Kein sudo, kein sed -i auf Mountpunkt. |
| Prüfdienst liefert nach start 502 | Ist die Datei wirklich falsch oder ist die Namensauflösung noch falsch? |
| Dienst aktiv, Nachtzentrale 502 | Logziel und vorgesehene Gegenstelle vergleichen. |
| Datei korrekt, HTTP 502 | Wurde der gespeicherte Zustand angewendet? |
| Kein Listener auf 4272 / Kontextfehler | Technische Störung, keine Aufgabe für Teilnehmer. Frische Sitzung. |

## Nachweis

Verify prüft Netzwerkweg, ICMP, DNS über UDP/TCP, korrekte lokale Zuordnungen und NSS, echte direkte HTTP-Antwort, Listener 4272, gültige Konfigurationen, Prozessidentität und Listener beider Dienste sowie echte Status-/Nachrichtenantwort. Normale GETs können Logmeldungen erzeugen; keine Reparatur und keine Änderungen am Lernzustand. Ein Fehler benennt den frühesten fehlenden Teilzustand. Wiederholung ist erlaubt; kein Flag-Bypass. CHECK beweist weder selbstständige Bearbeitung noch Verständnis.

Bewertung der kurzen Erklärung (optional durch Trainer): 0 = keine/technisch falsche Erklärung; 1 = passende Beobachtung; 2 = Beobachtung plus begründete kausale Einordnung. Kein automatischer Nachweis.

## Story-Spoiler nur intern

Xebico bezeichnet im Schlussdatensatz SOL-III. 10.26.1.10 stammt aus dem tatsächlichen TCP-Peer der Hafenanwendung. Die IP sagt nichts über eine außerirdische Herkunft aus. Die HTTP-Anwendung und der Datensatz gehören zum kontrollierten Lab. Der Teilnehmer soll nicht die Identität des Senders behaupten; Morgan bleibt unerklärt. Vorfallbericht wird nicht übertragen.

## Pilotprotokoll

Datum, Version, Backend, FREE-Session, anonyme Vorwissen-Einschätzung. Je Teilnehmer Setupzeit, Pflichtbearbeitung, Gesamtzeit, höchste Hilfestufe, CHECK-Fehlversuche, Erklärung, Abbruchgrund. Median und Spannweite getrennt berichten. Bei Zeitüberschreitung erst Texte/Hilfen und Umfang reduzieren. Keine Lernwirkung aus technischen Tests ableiten.
