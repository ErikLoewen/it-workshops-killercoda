# Die Verbindung zum Hafen

Morgan meldet sich wieder. Neben der bereits geprüften Adresse besitzt das Hafenrelais noch eine zweite Prüfadresse. Ob über den vorgesehenen Weg eine Antwort eintrifft, sollst du im Stationsprotokoll festhalten.

## Deine Abschlussaufgabe

Untersuche die **Prüfadresse 10.26.2.26**. Ermittle die ausgewählte Route zu dieser Adresse und erfasse den nächsten Hop, die verwendete Schnittstelle und die Quelladresse. Teste die Erreichbarkeit mit drei ICMP-Echo-Anfragen.

Vergleiche das Ergebnis mit der **Kontrolladresse 10.26.2.99**: Ermittle auch dafür die Route und führe einen begrenzten Ping-Test aus.

Lies das vorbereitete Verbindungsprotokoll in `~/nachtstation/verbindungsprotokoll.txt`. Ergänze oder korrigiere alle sieben Pflichtfelder.

| Feldname | Einzutragender Befund |
|---|---|
| Zieladresse | Die Prüfadresse |
| Ausgangsschnittstelle | Name der ausgewählten Schnittstelle für das Ziel |
| Naechster Hop | Gateway-Adresse aus der ausgewählten Route |
| IPv4-Quelladresse | Gewählte Quelladresse |
| ICMP-Antwort | ja bei mindestens einer Echo-Antwort, sonst nein |
| Kontrolladresse | Die Kontrolladresse |
| ICMP-Kontrollantwort | ja bei mindestens einer Echo-Antwort, sonst nein |

**Randbedingungen:** Adressen ohne Präfix, Schnittstellenname ohne Zusatz hinter @, Antworten ausschließlich ja oder nein. Jedes Feld steht genau einmal im Format Feldname: Wert. Nutze beliebigen Editor und beliebige Reihenfolge. Die Datei bleibt eine normale UTF-8-Textdatei (maximal 32 KiB). Ändere ausschließlich das Protokoll, nicht die Netzwerkeinstellungen.

Lies die gespeicherte Datei zur Kontrolle und klicke anschließend auf **CHECK**. Ist etwas falsch, korrigiere den Befund.

## Hinweise

<details>
<summary>Hinweis 1 – Was soll ich unterscheiden?</summary>

Eine Route beschreibt, welchen Weg das Betriebssystem auswählt. Erst ein Netzwerktest zeigt, ob auf die Anfrage eine Echo-Antwort zurückkommt. Beides untersuchen.

</details>

<details>
<summary>Hinweis 2 – Welche Werkzeuge helfen?</summary>

ip route get für eine Zieladresse, ping für den begrenzten Erreichbarkeitstest, cat und ein Editor wie nano für das Protokoll.

</details>

<details>
<summary>Hinweis 3 – Wo finde ich die Werte?</summary>

In der Routenausgabe stehen das Gateway hinter via, die Schnittstelle hinter dev und die Quelladresse hinter src. Suche im Ping-Ergebnis die empfangenen Echo-Antworten (received).

</details>

<details>
<summary>Hinweis 4 – Fast vollständiger Arbeitsablauf</summary>

Lies das Protokoll. Ermittle nacheinander die Route und den Ping-Befund für beide vorgegebenen Adressen. Trage für die Prüfadresse die Route sowie den Ping-Befund und für die Kontrolladresse den Ping-Befund ein. Speichere und kontrolliere das Protokoll.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
cd ~/nachtstation
cat verbindungsprotokoll.txt
ip route get 10.26.2.26
ping -n -c 3 -W 1 10.26.2.26
ip route get 10.26.2.99
ping -n -c 3 -W 1 10.26.2.99
nano verbindungsprotokoll.txt
```

Übertrage die tatsächlichen Befunde: Ziel und Kontrolladresse wie im Auftrag, Ausgangsschnittstelle aus dev, Gateway aus via, Quelladresse aus src. In der vorgesehenen Topologie antwortet die Prüfadresse, die Kontrolladresse nicht. Auch für die Kontrolladresse existiert eine ausgewählte Route.

Speichere mit Strg+O, Enter und verlasse Nano mit Strg+X.

```bash
cat verbindungsprotokoll.txt
```

Vergleiche alle Angaben. Dann starte CHECK. Der Erfolg beruht auf einer korrekten Dokumentation des tatsächlichen Systemzustands, nicht auf einer bestimmten Befehlsreihenfolge.

</details>

## Eine letzte Frage

Beide Adressen nutzen den gleichen nächsten Hop. Weshalb empfängst du trotzdem nicht unbedingt von beiden eine Antwort? Erkläre das in eigenen Worten, bevor du den Workshop abschließt.
