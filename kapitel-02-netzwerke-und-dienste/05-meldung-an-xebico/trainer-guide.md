# Trainerleitfaden – 02.05

Stand: 16.12.2026 | v1.0-rc2 | FREE-Praxistest ausstehend.

## Anschluss, Zeit und Nachweise

Vorausgesetzt: Kapitel 01 (Terminal, Dateien), 02.01 (ip address, IPv4, Loopback), 02.02 (Route, Gateway, ping/ICMP), 02.03 (TCP-Listener), 02.04 (HTTP-URL, Client/Server, curl, --max-time, Bind-Adresse). Nicht vorausgesetzt: HTTP-Methoden, Header, Statuscodes, Python-Programmierung, sudo, ip netns, DNS, JSON oder Docker.

| Phase | Min. | Lernhandlung |
|---|---:|---|
| Intro und Setup | 2 | Auftrag und Ziel |
| 1 Die Gegenstelle | 3 | Retrieval, Route, Ping, Vorhersage |
| 2 Eine Anfrage, eine Antwort | 5 | Worked example, URL, Request/Response, -v, -i |
| 3 Wenn die Gegenstelle nicht antwortet | 6 | Vergleich Verbindungsfehler/404/405; eigene Hypothese |
| 4 Das richtige Format | 5 | POST, Header und Body; 415 und 400 korrigieren |
| 5 Challenge | 6 | Auftrag abrufen und daraus selbst Anfrage erstellen |
| CHECK und Finish | 3 | Diagnostisches Feedback, Abruf und Transfer |
| Pflichtpfad | 30 | Planungswert, keine Messung |
| Individuelle Reserve | 15 | Hilfe, Korrekturen |
| Technischer Puffer | 15 | Vorbereitung/Verzögerungen |
| FREE-Grenze | 60 | Keine künstliche Zeitnot |

| Lernziel | Nachweis |
|---|---|
| URL zerlegen | Protokoll, IP, Port, Pfad zuordnen |
| HTTP-Bestandteile erkennen | -v-Ausgabe lesen, -i anwenden, eigene Erklärung |
| GET und POST unterscheiden | Status abrufen und Prüfmeldung übermitteln |
| Header und Body verwenden | 415 und 400 diagnostizieren, korrigieren |
| Fehlerarten unterscheiden | Kontrollport 4283, 404, 405 und richtiger Inhalt vergleichen |
| Dokumentierten Endpunkt selbstständig verwenden | Challenge, serverseitig aufgezeichnete GET-/POST-Erfolge |

Didaktische Begründung: Abruf früherer Werkzeuge (Roediger & Karpicke), PRIMM-Adaption (Vorhersagen–Ausführen–Untersuchen–Verändern–Erstellen), Worked Examples (van Gog et al.), reduzierte Syntax (Sweller), Selbst-Erklärung nach Kontrastpaaren, Fading von anklickbaren Beispielen zu eigenständigen Parametern, formative Rückmeldung (Black & Wiliam; Hattie & Timperley). Technische Tests sind kein Nachweis empirischer Lernwirkung. Selbst-Erklärung getrennt vom CHECK bewerten: 0 falsch/fehlend, 1 passende Beobachtung, 2 passende Beobachtung und kausal richtige Erklärung.

## Technische Topologie

- Backend ubuntu, drei isolierte Namespaces: lf0205-nacht (dach0 10.26.1.10/24, default via 10.26.1.1), lf0205-dach (nacht0 10.26.1.1/24 und hafen0 10.26.2.1/24), lf0205-hafen (relais0 10.26.2.20/24 und 10.26.2.26/24, Rückroute 10.26.1.0/24 via 10.26.2.1).
- Kein Anschluss an das Plattformnetz; IPv4-Forwarding nur im Lab-Gateway. Ping-Freigabe nur in Lab-Namespaces. Keine Host-Routen oder Firewall verändert.
- Teilnehmerkontext telegrafist; keine zusätzliche sudo-Regel oder allgemeine Netns-Rechte. Die Shell entfernt geerbte Proxy-Variablen. Kein Traffic-Link nötig.
- Der TCP-Empfänger auf 127.0.0.1:4272 bleibt erhalten (Quellcode aus 02.04 unverändert). Keine HTTP-Umwandlung, keine Nachrichten aus seinem Socket ableiten.
- Xebico-HTTP-Anwendung bindet ausschließlich 10.26.2.26:4282, lauscht als separates Systemkonto xebico-svc. Die Anwendung ist ausschließlich für das isolierte Lab vorgesehen. 4283 ist absichtlich unbesetzt.
- Python ThreadingHTTPServer und BaseHTTPRequestHandler aus Standardbibliothek; HTTP/1.1 mit Content-Length der Antwort, Connection: close, kurzen Socket-Timeouts, maximal 1024 Bytes pro Request-Body. Teilnehmer verwenden weder Python noch interne Skripte. Normale erwartete Fehlerstatus: 400/404/405/415; zusätzliche Protokoll-/Größen- und interne Fehlerantworten sind keine Pflichtinhalte.
- /status liefert 200 ohne Lernnachweis. /probe prüft die Trainingsmeldung. /auftrag liefert 200 mit Schnittstellenauftrag; /meldung nimmt korrekte Meldung an. 405 enthält Allow. Falsche Daten oder Format erzeugen verständliche Body-Texte.
- Content-Type-Validierung ohne Groß-/Kleinschreibung beim Medientyp; optional charset UTF-8/US-ASCII. Der Body ist UTF-8 mit exakter Schreibweise, optional ein abschließendes LF/CRLF. Keine URL-Kodierung, JSON oder Authentifizierung. POST per -d reicht.
- Das serverseitige JSON hält monotone boolesche Erfolgsnachweise für /auftrag und /meldung, optionalen Trainingsnachweis, letzten Fehler, Sitzungs-ID und Versionskennung. Es wird nur bei echten HTTP-Anfragen des erwarteten TCP-Peers 10.26.1.10 aktualisiert (keine Trust-Header). Lock + atomarer Dateiaustausch; root-eigene Programm-/Sitzungsdateien, getrennte Service-UID für Evidenzverzeichnis. Teilnehmer darf die Evidenz lesen, nicht schreiben oder ersetzen. Keine privaten Daten oder Secrets.
- CHECK liest Sitzungskennung, Rechte und Nachweis. Keine Anfrage durch CHECK, kein automatisches Erzeugen der Lernhandlung, keine Prüfung der Befehlsreihenfolge. Ein erfolgreicher historischer Zustellnachweis bleibt nach späterem Fehlversuch bestehen. Aufbau der Antwort und Lernerklärung sind Gegenstand der Aufgabe, nicht einer behaupteten automatischen Verständnisprüfung.

## Typische Missverständnisse

| Beobachtung | Intervention |
|---|---|
| Ping funktioniert = API bereit | Route, TCP-Verbindung und HTTP-Ergebnis trennen |
| ss im Stationskontext zeigt den entfernten Server nicht | ss zeigt lokale Sockets; Remote-HTTP über echte Anfrage prüfen |
| 404 bedeutet Host nicht erreichbar | Eine HTTP-Antwort liegt vor; Pfad untersuchen |
| GET ist immer richtig für eine URL | Allow aus 405 lesen, dokumentierte Methode verwenden |
| Content-Type ist die Meldung | Header beschreibt Format, Body enthält Daten |
| -d benötigt zwingend -X POST | -d wählt ohne andere Optionen POST; explizites POST zulässig |
| curl meldet keinen Fehler, also Erfolg | HTTP-Status und fachlichen Body lesen; reguläres curl ohne -f wertet 4xx nicht als Übertragungsfehler |
| 200 auf /probe erfüllt Challenge | Andere Ressource und anderes fachliches Ziel |
| Signatur bestätigt Identität | Die Anwendung liefert einen Text, keine Authentifizierung |

## Narrative Grenzen

Morgan erteilt den bekannten Auftrag aus 02.04. Zum ersten Mal liefert die echte HTTP-Anwendung seine Signatur. Die IP ist nur der angesprochene Endpunkt im Hafenrelais, kein Beweis für Morgans Identität oder tatsächlichen Ursprungsort. Keine Enthüllung seines Todes und keine Arbeit an 02.06. Kein Watcher, keine Flag.

## Quellen

Projektdateien 00–10, Story Bible v1.1, Repository AGENTS.md und Skills 01–03, 02.01–02.04 (main 8da55ae). Technische Primärquellen bei der Konzeption am 16.12.2026 geprüft:

- https://killercoda.com/creators (Backend ubuntu, Background/Foreground, Verify)
- https://killercoda.com/faq/ (FREE-Sitzungsgrenze)
- https://github.com/killercoda/scenario-examples
- https://github.com/killercoda/scenario-examples-groups
- https://www.rfc-editor.org/rfc/rfc9110.html (Semantik/Methoden/Statuscodes/Content-Type/Allow)
- https://www.rfc-editor.org/rfc/rfc9112.html (HTTP/1.1-Nachrichtensyntax)
- https://curl.se/docs/manpage.html (curl -v, -i, -H, -d, Zeitlimit, Fehlerverhalten)
- https://everything.curl.dev/http/post/simple.html (POST mit -d)
- https://docs.python.org/3.12/library/http.server.html (nur Labor, kein Produktionsserver)
- https://man7.org/linux/man-pages/man8/ip-netns.8.html (Netzwerk-Namespace)

Der praktische Killercoda-Test einschließlich UI, Start, Namespace-Rechte und Zeitmessung steht noch aus.
