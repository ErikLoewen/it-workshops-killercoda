# Testplan – 02.03 v1.0-rc2

## Lokal

./validate-package.sh: JSON, Bash-Syntax, Rechte, Referenzen, Markdown, integrierter Python-Verifier mit kontrollierten Fixtures und echte TCP-/UDP-Loopback-Tests auf flüchtigen Ports. Fixture-Tests sind keine realen Netzwerkzustände. Die Loopback-Tests stellen nicht die gesamte Topologie her.

## Reale FREE-Sitzung

Nur in wegwerfbarer VM, nie auf produktivem Rechner. Vor/nach Setup Plattforminterfaces, Routen, Firewall und Forwarding vergleichen. Nur Lab-Namespaces dürfen verändert werden. Kein externer Zugriff.

| Fall | Soll |
|---|---|
| Frischer Start | Drei Namespaces isoliert, Konto telegrafist, Bereit-Meldung, leerer Dokumentvordruck |
| ip address / ip route get | Topologie wie 02.02 |
| ss -ltn | Drei TCP Listener |
| ss -ltnp und ps -fp | Alle drei Skripte eindeutig als Teilnehmer identifizierbar |
| ss -tan | genau eine ESTAB-Zeile am Archiv, Peer 10.26.2.20 |
| ss -lun | UDP 10.26.1.10:4101 UNCONN |
| Blanko-CHECK | gezielte Meldung, nicht erfolgreich |
| Falsches Feld / fehlendes Feld / Duplikat | Check verweigert, lesende Diagnose |
| Falsche Dateiart / Encoding | kein Blockieren, gezielte Meldung |
| Richtige Lösung | CHECK erfolgreich |
| Alternative Feldreihenfolge / anderer Editor | CHECK erfolgreich |
| Wiederholter CHECK | unverändert, Dokument bytegleich |
| Gestoppter Zielprozess (nur Trainer, separate Testsitzung) | technischer Fehler bei vollständigem Dokument |
| Falscher Namespace (nicht privilegierter Aufruf) | technischer Fehler |
| Wiederholtes Setup | bestehendes Protokoll bleibt erhalten |
| Neue Sitzung | frische Vorlage und reale neue PID |
| Paket fehlt / Namespace nicht erlaubt | begrenzter Installationsversuch oder verständlicher Abbruch |
| Terminal-Neuöffnung/Reconnect | Teilnehmerkontext bleibt erhalten oder klare Wiederherstellung vor Freigabe |
| Darstellungsprüfung | Markdown, Details, CHECK, Finish, schmale Ansicht |

Kein HTTP-/Proxy-Test erforderlich, da keine Traffic-Links Bestandteil des Szenarios sind. Prüfe, dass ss -p im echten unprivilegierten Teilnehmerkontext sichtbar ist. Bei Abweichung keine Plattformrechte öffnen, sondern Ursache klären.

## Zeit und Pilot

| Kürzel | Setup min | Pflichtbearbeitung min | Gesamt min | Höchste Hilfestufe | CHECK Fehlversuche | Transfer 0–2 | Abbruchgrund |
|---|---|---|---|---|---|---|---|
| P01 | | | | | | | |
| P02 | | | | | | | |

30 Minuten Planungsziel, 15 Minuten individuelle Reserve, 15 Minuten technischer Puffer. Tatsächlicher FREE-Test, Anfängerpilot und Kontrolle der Bilddarstellung vor finalem RC/Veröffentlichung. Keine Änderungen an anderen Workshops.
