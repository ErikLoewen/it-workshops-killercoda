# Trainerleitfaden – 02.04

Stand: 16.12.2026 | Implementierungsentwurf v1.0-rc3 | FREE-Praxistest ausstehend.

## Anschluss und Zeit

Vorausgesetzt: Kapitel 01 (Terminal, Dateien, Prozesse, Strg+C), 02.01 (ip address, IPv4, Loopback), 02.02 (Route, Gateway, ping/ICMP), 02.03 (TCP-Listener, ss -ltnp, PID, ESTAB). Nicht vorausgesetzt: Python-Programmierung, sudo, ip netns, HTTP-Methoden, Header, Statuscodes, Firewalls oder Docker.

| Phase | Min. | Lernhandlung |
|---|---:|---|
| Intro und Setup | 2 | Auftrag verstehen |
| 1 Client/Server | 4 | Retrieval, Netz und Listener prüfen, Vorhersage |
| 2 HTTP-Dienst | 6 | Worked Example, Start/Stop, Prozess/Listener/Antwort |
| 3 Hafenrelais | 5 | Kontrast, Vorhersage aus anderem Client-Kontext |
| 4 Bind-Adressen | 5 | Wildcard und konkrete Bindung im Vergleich |
| 5 Challenge | 6 | eigenständig geeigneten Dienst bereitstellen |
| CHECK und Finish | 2 | technische Prüfung, Abruf und Transfer |
| Pflichtpfad | 30 | Planungswert, keine Messung |
| Individuelle Reserve | 15 | Hilfen, Tippfehler, Korrekturen |
| Technischer Puffer | 15 | Setup-/Verzögerungen |
| FREE-Grenze | 60 | keine künstliche Zeitnot |

## Lernziele, Nachweise

| Lernziel | Nachweis |
|---|---|
| Client und Server unterscheiden | Rolle von curl/HTTP-Dienst zuordnen |
| Drei IPv4-Bindungen vergleichen | Vorhersage, tatsächlich beobachtete 3x3-Matrix, Erklärung |
| Einfachen HTTP-Server starten und beenden | Geübte Jobs, Challenge-Listener läuft |
| Listener, Bind-Adresse, Port und Prozess verknüpfen | ss-Ausgabe und tatsächliche PID |
| Erreichbarkeit aus zwei Netzwerkkontexten prüfen | curl/hafen-curl, technische HTTP-Prüfung |
| Geeignete Bindung gezielt wählen | Challenge auf 4281, kein Loopback/Wildcard |

PRIMM-Analogietransfer (Referenz 01 E07): Vorhersage, ausführen, untersuchen, verändern, selbstständig bereitstellen. Worked Examples (van Gog et al.), cognitive load (Sweller): Nur notwendige neue Syntax am Beispiel; keine Python-Programmierung oder neue Netzwerkverwaltung. Retrieval (Roediger & Karpicke): IP/Route/Listener aus Gedächtnis. Scaffolding/Fading: erste Befehle anklickbar, dann Parameter selbst ableiten, Challenge eigenständig. Kontrastpaar (Referenz 03 P03): gleicher Dienst, gleicher Port, drei Bindungen. Formative Assessment: diagnostisches Feedback statt Flag. Technische Tests messen keine empirische Lernwirksamkeit.

Kurzreflexion 0 = falsch/fehlend, 1 = passende Beobachtung, 2 = richtige Beobachtung und kausal passende Erklärung. Selbst-Erklärung getrennt vom CHECK bewerten.

## Technische Topologie und Sicherheit

- Ubuntu-Backend, drei Netz-Namespace-Instanzen pro eigenständiger Sitzung: lf0204-nacht (dach0, 10.26.1.10/24, default via 10.26.1.1), lf0204-dach (nacht0 10.26.1.1/24 und hafen0 10.26.2.1/24), lf0204-hafen (relais0 10.26.2.20/24 und 10.26.2.26/24, Rückroute zu 10.26.1.0/24 via 10.26.2.1). Gateway hat keinen externen Anschluss. IPv4-Forwarding nur im Gateway, Ping-Berechtigung nur in den Lab-Namespaces.
- Leitung Zwei: exakt derselbe eingebettete Dienstcode wie 02.03 RC3; ausschließlich Rolle leitung-zwei.py gestartet. Keine HTTP-Umwandlung, keine Story-Nachrichten durch den TCP-Empfänger.
- Keine Archiv-/Stationsdienste aus 02.03, diese sind für die Aufgabe nicht erforderlich. Netzwerkarchitektur bleibt unverändert.
- Teilnehmer-Konto telegrafist, keine allgemeine Adminberechtigung. hafen-curl akzeptiert genau zwei URL-Argumente über den root-eigenen Helper und zwei entsprechende sudoers-Kommandos. Ein drittes exaktes Kommando mit --check für den Verifier auf 4281. Root-Helper validiert unabhängig davon die Argumente, wechselt in den Hafen-Namespace und führt curl dort mit Teilnehmerrechten, leerer Umgebung, expliziter Quelladresse 10.26.2.20 und Timeouts aus. Kein allgemeiner Root-Shellzugriff. sudoers-Regel und tatsächliche Eingrenzung im VM-Test prüfen.
- Lokale Anfragen: Shell entfernt geerbte HTTP-Proxy-Variablen. Verifier und Hafen-Client verwenden zusätzlich -q, --noproxy '*', begrenzte Dauer und Größe.
- 0.0.0.0 betrifft nur die lokalen IPv4-Adressen im isolierten Stations-Namespace; kein Traffic-Link und keine Veröffentlichung auf der Host-Plattform. Keine personenbezogenen Daten, Secrets oder Produktivdaten in Python bereitstellen; http.server ist kein Produktionsserver und selbst kein Zugriffsschutz (u.a. Symlinks beachten). Die dokumentierten Verzeichnisse enthalten nur vorbereitetes Material.
- Keine systemweiten Änderungen an Host-Interfaces, Routen, Firewall oder Forwarding. Die gezielt installierte sudo-Regel ist Bestandteil des entbehrlichen VM-Labs. Keine neuen Netzwerkrechte an Teilnehmer.

## Typische Missverständnisse

| Beobachtung | Intervention |
|---|---|
| Server = separate Hardware | Zwei Rollen auf einer VM zeigen. |
| Ping erfolgreich = Anwendung funktioniert | ICMP, Listener und tatsächliche HTTP-Antwort auseinanderhalten. |
| 127.0.0.1 sei die Nachtstation überall | Loopback verweist auf den jeweils eigenen Netzwerkkontext. |
| 0.0.0.0 als Client-Ziel | Konkrete Zieladresse verwenden; Wildcard ist Bindungsangabe. |
| Konkrete Bind-Adresse = Zugriff nur von Hafenrelais | Zieladresse ist keine Quelladressfilterung. |
| Keine HTTP-Antwort = Host aus | Mehrere mögliche Ursachen nennen; ss und Routing kontrollieren. |
| HTTP 404 = TCP-Verbindung scheitert | HTTP-Antwort liegt vor; Ressource falsch. Statuscode-Details erst 02.05. |
| Serverstart blockiert | & wurde vergessen; Strg+C, dann erneut mit &. |
| Address already in use | jobs, ss, den eigenen Job beenden; nicht Leitung Zwei. |
| Serverlog | Serverausgaben bleiben in pruefdienst.log oder freigabedienst.log; nur Tab 1 verwenden, kein Kontextwechsel über neue Tabs. |
| Dienst beenden | jobs, kill %+ nur beim aktuellen eigenen Serverjob, ss zur Kontrolle des freien Ports. |

## Didaktische und narrative Grenzen

Die Morgan-Meldungen sind fiktionale Arbeitsanlässe, keine behaupteten Netzwerkantworten. status.txt dient nur dem HTTP-Experiment. Keine Aussage über die Identität des Senders. Der Empfängerbefund lässt mehrere mögliche Ursachen offen, Morgan bleibt gewöhnlicher Telegraphist. Kein Watcher, keine Flag. Der CHECK fragt tatsächliche Anwendung und Listener ab; keine Behauptung über die Arbeitsschritte oder Qualität einer Erklärung.

## Referenzen

Projektdateien 00–10 und README; Story Bible v1.1; Repository AGENTS.md und Skills 01–03; 02.01/02.02 und vollständige 02.03 RC3 ZIP mit GitHub-Abgleich. Offizielle technische Quellen (zuletzt abgefragt 16.12.2026):

- https://docs.python.org/3/library/http.server.html
- https://curl.se/docs/manpage.html
- https://man7.org/linux/man-pages/man8/ss.8.html
- https://man7.org/linux/man-pages/man8/ip-netns.8.html
- https://man7.org/linux/man-pages/man5/sudoers.5.html
- https://www.gnu.org/software/bash/manual/html_node/Job-Control-Basics.html
- https://killercoda.com/creators
- https://github.com/killercoda/scenario-examples

Keine neue Backend-ID bzw. neue Markdown-Funktion. Die FREE-Sitzung und reale sudo-Policy-Grenze sind noch zu testen.
