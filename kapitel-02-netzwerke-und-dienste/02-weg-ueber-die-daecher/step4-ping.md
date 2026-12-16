# Antwort vom Dachrelais

Der Leitungsplan sieht ordentlich aus. Aber Papier ist geduldig.

## Neuer Befehl: ping

Mit ping sendest du eine ICMP-Echo-Anfrage an eine Zieladresse. Wenn dort eine Echo-Antwort zurückkommt, weißt du, dass dieser Test erfolgreich war.

`ping -n -c 3 -W 1 10.26.1.1`{{exec}}

| Option | Bedeutung |
|---|---|
| -n | Numerische Ausgabe, keine Namensauflösung |
| -c 3 | Drei Anfragen senden |
| -W 1 | Bei ausbleibender Antwort begrenzt auf eine Sekunde warten |

Ohne eine Begrenzung läuft ping üblicherweise weiter. Du kannst einen laufenden Befehl wie gewohnt mit Strg+C beenden.

Beispiel einer gekürzten Erfolgsausgabe:

```text
64 bytes from 10.26.1.1: icmp_seq=1 ttl=64 time=0.052 ms
...
3 packets transmitted, 3 received, 0% packet loss
```

Die Antwortzeit enthält Hin- und Rückweg. Der Paketverlust bezeichnet den Anteil gesendeter Anfragen, für die keine Echo-Antwort eingegangen ist. Die konkreten Zeitwerte können abweichen.

## Dein Auftrag

Teste jetzt selbstständig die Adresse 10.26.2.20 des Hafenrelais mit drei Anfragen. Vergleiche die Routingausgabe aus Schritt 3 mit dem neuen Befund. Notiere dir, ob eine Echo-Antwort empfangen wurde.

<details>
<summary>Hinweis 1 – Welcher Test?</summary>

Wir brauchen diesmal einen tatsächlichen Netzwerktest, nicht nur den ausgewählten Weg.

</details>

<details>
<summary>Hinweis 2 – Werkzeug</summary>

Verwende ping mit einer begrenzten Anzahl von Anfragen.

</details>

<details>
<summary>Hinweis 3 – Struktur</summary>

Nutze die Optionen des Beispiels und ersetze die Zieladresse.

</details>

<details>
<summary>Vollständiger Lösungsweg</summary>

```bash
ping -n -c 3 -W 1 10.26.2.20
```

Mindestens eine Echo-Antwort sollte vom Hafenrelais zurückkommen. Damit ist die ICMP-Kommunikation zu dieser Adresse im Test nachgewiesen. Das ist mehr als die Routenauswahl, beweist aber noch nicht, dass dort ein bestimmter Dienst läuft.

</details>

## Wenn keine Antwort kommt

Mögliche Gründe sind eine nicht belegte Adresse, ein Leitungsproblem, eine fehlende Rückroute oder gefilterte ICMP-Pakete. Auch eine Fehlermeldung eines Routers ist noch keine Echo-Antwort der Zieladresse.

Du darfst also nicht allein aus einem erfolglosen Ping schließen, dass die Gegenstation ausgeschaltet ist. Und ein erfolgreicher Ping verrät dir nicht, wer eine Nachricht verfasst hat.

Sollte das vorbereitete Hafenrelais hier dauerhaft nicht antworten, obwohl du die korrekte Adresse verwendest, ist das ein möglicher Setup-Fehler. Prüfe einmal erneut; ändere keine Routen.
