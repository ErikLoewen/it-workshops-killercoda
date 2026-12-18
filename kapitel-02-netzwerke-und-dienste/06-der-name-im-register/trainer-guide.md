# Trainerleitfaden – 02.06 v1.0-rc2

## Ausrichtung und Zeit

Voraussetzung: Linux-Grundlagen, Netzwerkidentität, Routing, Listener, Bind-Adressen und HTTP aus 02.01–02.05. Vier reduzierte Lernziele nach didaktischer RC2-Revision: Namen und IP-Adressen unterscheiden, lokale Namenszuordnung und DNS-Abfragen untersuchen, falsche Namenszuordnungen korrigieren, Zugriff per Name überprüfen. NSS ist ein erklärendes Konzept, keine Administration. 30 Minuten ab Sitzungsstart (2/4/4/5/7/6/2), plus 15 Minuten individuelle Reserve und 15 Minuten Puffer. Dauer noch nicht empirisch geprüft.

| Phase | Min. | Nachweis |
|---|---:|---|
| Intro | 2 | Bereitschaft, Auftrag |
| Schritt 1 | 4 | HTTP per IP erfolgreich; URL aus Namen, Port und Pfad bilden |
| Schritt 2 | 4 | Richtige lokale Namen nachtstation und localhost auflösen; Vorhersage prüfen |
| Schritt 3 | 5 | DNS-Serveradresse von der gesuchten Adresse unterscheiden; DNS-only-Name per dig und getent |
| Schritt 4 | 7 | Abweichende Ergebnisse vergleichen, NSS-Reihenfolge erklären, ersten Eintrag korrigieren und HTTP prüfen |
| Challenge | 6 | Zweite Namenszuordnung selbst diagnostiziert und korrigiert |
| Finish | 2 | Eigene Erklärung und unabhängiger narrativer Befund |

RC2 vermittelt zuerst den funktionierenden Normalfall. Direkte DNS-Abfragen starten mit +short; vollständige Antwort, TTL, NXDOMAIN und resolv.conf sind freiwillige Vertiefungen. Kein Pflichtwissen über DNS-Klassen, Caching-Details, Reverse-DNS oder DNS-Serveradministration. Der Name Service Switch (NSS) wird erst bei der beobachteten Abweichung erklärt. Der Teilnehmer soll nicht DNS oder die NSS-Konfiguration verändern.

Didaktik: Worked Example, Kontrastpaar, Hypothesentest, Hilfenabbau, Selbst-Erklärung und Abruf. Keine automatische Bewertung von Verständnissätzen. Hinweise sind freiwillig; nicht wegen Hilfenutzung sanktionieren.

## Technische Topologie

Nachtstation lf0206-nacht: dach0 10.26.1.10/24, Default via 10.26.1.1.
Dachrelais lf0206-dach: nacht0 10.26.1.1/24, hafen0 10.26.2.1/24, IPv4-Forwarding nur dort aktiv.
Hafenrelais lf0206-hafen: relais0 10.26.2.20/24 und 10.26.2.26/24, Rückroute via 10.26.2.1.
Leitung Zwei unverändert: TCP-Receiver an 127.0.0.1:4272 im Stations-Namespace.
DNS: 10.26.2.20:53 UDP/TCP, dnsmasq mit no-resolv/no-hosts, keine Host-Konfiguration, kein Upstream, lokale Zone example, kein DHCP. Eigener PID-Pfad.
HTTP: 10.26.2.26:4282, Python-Standardbibliothek, GET /status und GET /register. Read-only; kein Tracking. Andere Ressourcen 404, andere Methoden für bestehende Ressourcen 405. 02.05-Übermittlung reproduziert als fiktionaler Übergabevermerk, kein Laufzeitimport. Andere frühere HTTP-Endpunkte sind nicht Lernziel.
.20:4282 hat keinen Listener. Die zwei Namen stehen anfangs in hosts auf .20, DNS liefert .26. hafenrelais.example ist DNS-only und demonstriert Fallback.

## Betrieb und Rechte

Setup-Status /run/labforge-0206-rc2.status, Version /var/lib/labforge-0206/ready. Root legt neue Lab-Ressourcen an und startet die Dienste; xebico-svc und telegrafist haben getrennte UIDs. dnsmasq startet für Port 53 privilegiert und wechselt auf xebico-svc. Keine allgemeinen sudo-Rechte; Teilnehmer erhält nur Gruppenschreibrecht für die isolierte Hosts-Datei. /etc/netns/lf0206-nacht ist root-eigen. Die beiden weiteren Resolver-Dateien werden read-only für Teilnehmer eingebunden. Der Context-Guard vergleicht Geräte-/Inode-Identität aller drei Dateien, die Host-Originale, Netzwerk-Namespace, UID und Schutz der Konfiguration. Aktiver Host-nscd oder fehlendes Mount-Ziel führt zum Fail-Closed-Abbruch; keine globale Resolver-Reparatur.

Der Guard läuft beim Setup, vor der interaktiven Shell und bei CHECK. ip netns exec erzeugt für jeden Aufruf den Mount-Kontext neu; derselbe hosts-Inode wird eingebunden, damit alle Aufrufe die bearbeitete Datei sehen. Bei Nano-Speicherfehlern ist die im Teilnehmertext beschriebene Kopie und In-place-Rückschreibung ohne privilegierten Helper zulässig. Arbeitsverzeichnis ist geschützt; Entwurf daher im Teilnehmer-Home.

Setup validiert DNS über UDP/TCP, NSS-Fallback, Route und Listener, HTTP per IP und den erwarteten Fehler vor der Korrektur. Das Skript vergleicht Host-Konfiguration vor/nach der Vorbereitung. Nur neu angelegte Lab-Ressourcen werden nach Setup-Fehlern entfernt. Wiederholung bei intakter Umgebung validiert Dienstbereitschaft und erhält Lösungen; kein automatischer Reset. Die Paketinstallation erfolgt nur bei Bedarf vor Aufbau der isolierten Übungsumgebung, nicht als Lernhandlung. Ein frischer Workshop darf nie Startdaten von 02.05 benötigen.

Bei Fehlern: Status und Creator Debug lesen, /var/lib/labforge-0206/{dnsmasq,xebico-server,leitung-zwei}.log in der Creator-VM prüfen. Niemals Host-Resolver umstellen. Fehlende Namespace-Fähigkeit oder unpassende Ubuntu-Resolver-Symlinks als Plattformblocker behandeln; keine unsicheren Fallbacks.

## Prüfung und Transfer

CHECK prüft DNS-Antworten, lokale widerspruchsfreie Einträge, NSS-Auflösung (hosts und ahostsv4), HTTP-Status, Body und remote_ip für beide Namen. Kein vorgeschriebener Editor und keine History- oder Marker-Prüfung. Das Programm startet ohne Proxy/Benutzer-curlrc, mit festen Timeouts, direkt im Teilnehmerkontext. Die HTTP-Anfragen sind lesend. Bei CHECK als Root wird zuerst der neue Mount-/Netzwerkkontext betreten und auf telegrafist gewechselt. Bei CHECK bereits als Teilnehmer muss der erwartete Kontext vorliegen. Falscher Kontext führt zum Abbruch.

Das Ausführen von CHECK kann die Registerantwort abfragen; es wird kein Teilnehmer-Abruf als eigener Nachweis simuliert. Die Teilnehmer sollen die Antwort selbst lesen. Akten sind normale vorbereitete fiktive Dateien, keine technische Zugriffssperre. Der CHECK prüft nicht das Lesen der Akten oder das Verständnis.

Typische Fehlvorstellungen: DNS gleich Systemauflösung; DNS-Name gleich Rechnername; DNS-Treffer gleich HTTP-Erfolg; HTTP-Host-Header/Signatur gleich Identität; .20 und .26 als zwei physische Hosts. Letzteres korrigieren: beide Adressen liegen im selben Hafenrelais-Namespace.

## Referenzen

- Projektdateien 00–09 und Story Bible v1.1; freigegebene Konzeption vom 17.12.2026.
- Vorgängerszenario 02.05 v1.0-rc2 und Repository-Referenzen: https://github.com/ErikLoewen/it-workshops-killercoda
- https://killercoda.com/creators und https://github.com/killercoda/scenario-examples (ubuntu-simple, foreground-background-scripts, verification, code-actions)
- https://man7.org/linux/man-pages/man8/ip-netns.8.html
- https://man7.org/linux/man-pages/man1/getent.1.html
- https://man7.org/linux/man-pages/man5/nsswitch.conf.5.html
- https://man7.org/linux/man-pages/man5/hosts.5.html
- https://man7.org/linux/man-pages/man5/resolv.conf.5.html
- https://thekelleys.org.uk/dnsmasq/docs/dnsmasq-man.html
- https://bind9.readthedocs.io/en/latest/manpages.html
- https://www.rfc-editor.org/rfc/rfc2606

Keine Produktionsfreigabe ohne praktischen FREE-Test. Keine Änderungen an früheren Workshops.
