# Störung in der Nachtzentrale

> **Fortschritt:** Abschnitt 5 von 5 · `██████████` · 100 % · Abschlussaufgabe: Der CHECK entscheidet

Der Schalter steht auf Empfang. Kein neues Telegramm.

Die Gegenstelle ist erreichbar, aber die Nachtzentrale kann ihre Aufgabe noch nicht erfüllen. Finde den Grund.

![Empfangsbereiter Telegraph mit leerem Papierstreifen auf einem dunklen Schreibtisch.](./assets/0207-07-vor-dem-empfang.webp)

## Dein Auftrag

Setze den bekannten Wartungsablauf nun selbstständig um.

- Prüfe den tatsächlichen Dienstzustand und das Betriebsprotokoll.
- Vergleiche die aktuelle Konfiguration mit der Wartungsanleitung.
- Sichere die Konfigurationsdatei vor der Änderung. Korrigiere nur den fehlerhaften Wert.
- Validiere die Datei und wende die Änderung an.
- Prüfe mit `curl` im Terminal, ob die Nachtzentrale wieder HTTP 200 und `XEBICO // LEITUNG BEREIT` liefert. Verwende die Adresse `127.0.0.1`, den Port `4281` und die Ressource `/status`.

Die Datei für diesen Dienst heißt `dienste/nachtzentrale.conf`. Du darfst einen beliebigen Editor verwenden. DNS, Routing, der Empfänger von Leitung Zwei und die Programme bleiben unverändert.

Der CHECK prüft außerdem, ob der Nachrichtenabruf der Nachtzentrale funktioniert. Die Nachricht selbst rufst du danach im Abschluss ab.

<details>
<summary>Hinweis 1 – Denkansatz</summary>

Ein laufender Dienst kann eine falsche Gegenstelle verwenden. Welchen Unterschied gibt es zwischen dem vorgesehenen Ziel und dem tatsächlichen Verbindungsversuch?

</details>
<details>
<summary>Hinweis 2 – Werkzeuge</summary>

`dienstctl NAME status`, `ss -ltnp` und `tail -n 20` helfen bei der Untersuchung. `curl` prüft eine echte Antwort. Nutze anschließend `cat`, `cp`, `nano` und die bekannten Dienstaktionen.

</details>
<details>
<summary>Hinweis 3 – Relevante Stellen</summary>

Lies `protokolle/nachtzentrale.log` und `dienste/nachtzentrale.conf`. Vergleiche den dort verwendeten Zielport mit `wartungsanleitung.txt`. Stelle durch eine direkte Anfrage fest, dass die vorgesehene Gegenstelle funktioniert.

</details>
<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
dienstctl nachtzentrale status
ss -ltnp
tail -n 20 protokolle/nachtzentrale.log
cat wartungsanleitung.txt
cat dienste/nachtzentrale.conf
curl -i --max-time 3 http://status.xebico.example:4282/status
```

Das Protokoll nennt einen fehlgeschlagenen Abruf über Port `4283`. Die direkte Anfrage über `4282` ist erfolgreich. Die Konfiguration ist formal gültig, verweist aber auf den falschen TCP-Port.

```bash
cp dienste/nachtzentrale.conf dienste/nachtzentrale.conf.bak
nano dienste/nachtzentrale.conf
```

Nur `UPSTREAM_PORT=4283` durch `UPSTREAM_PORT=4282` ersetzen. Strg+O, Enter, Strg+X. Eine vorhandene ursprüngliche Sicherung nicht überschreiben.

```bash
cat dienste/nachtzentrale.conf
dienstctl nachtzentrale check-config
dienstctl nachtzentrale restart
dienstctl nachtzentrale status
ss -ltnp
curl -i --max-time 3 http://127.0.0.1:4281/status
```

Erwartet: HTTP 200 und `XEBICO // LEITUNG BEREIT`. Lass den Dienst laufen und starte dann den CHECK.

</details>

## Eine letzte Frage

Welche Beobachtung hat deine Fehlerhypothese am stärksten gestützt? Warum hätte ein Neustart mit der ursprünglichen Konfiguration nicht geholfen?

Starte den CHECK, wenn die Nachtzentrale wieder funktioniert. Er prüft den Endzustand, nicht deinen Editor oder deine Befehlsreihenfolge.
