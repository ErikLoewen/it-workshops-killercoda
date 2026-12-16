# Das offene Fenster

![Historische Telegraphenstation bei Nacht mit Blick auf den nebligen Hafen.](./assets/0204-01-offenes-fenster.webp)

Der Papierstreifen liegt noch immer neben dem Empfänger.

```text
NACHTSTATION // MORGAN
BITTE PRUEFEN SIE LEITUNG ZWEI
VOM HAFENRELAIS AUS.
```

Draußen steht der Nebel so hoch zwischen den Häusern, dass selbst die Lichter des Dachrelais kaum noch zu erkennen sind. Du öffnest das Fenster einen Spalt. Kalte Luft dringt herein.

![Eine Hand öffnet das Fenster zum nebligen Industriehafen.](./assets/0204-08-blick-aus-dem-fenster.webp)

Im Dienstprotokoll der Nachtstation steht der Befund deiner letzten Untersuchung: Der TCP-Empfänger auf Port 4272 lauschte auf 127.0.0.1. Zu diesem Zeitpunkt bestand zu ihm keine aufgebaute TCP-Verbindung.

Morgan meldet sich erneut.

```text
NACHTSTATION // MORGAN
RICHTEN SIE BITTE EINEN SEPARATEN PRUEFDIENST EIN.
LEITUNG ZWEI UNVERAENDERT LASSEN.
```

## Dein Auftrag

Heute stellst du selbst einen einfachen HTTP-Dienst bereit. Du findest heraus, was seine lokale Bind-Adresse bestimmt und ob der Dienst tatsächlich aus dem Hafenrelais erreichbar ist.

Am Ende kannst du:

- die Rollen von Client und Server unterscheiden,
- einen einfachen HTTP-Dienst starten, überprüfen und beenden,
- eine Loopback-Adresse, eine konkrete IPv4-Adresse und die Wildcard-Bind-Adresse unterscheiden,
- die Erreichbarkeit eines Dienstes lokal und aus einem anderen Netzwerk prüfen.

Ein laufender Dienst ist noch lange kein erreichbarer Dienst. Das wirst du später auch bei Docker benötigen.

**Zeit:** ca. 30 Minuten. Sobald im Terminal `Nachtstation bereit` erscheint, kannst du beginnen.

Ändere keine Netzwerkeinstellungen und lass Leitung Zwei unverändert. Starte ausschließlich die in den Aufgaben beschriebenen HTTP-Dienste. Wenn die Vorbereitung ausdrücklich fehlschlägt, starte eine frische Sitzung; bei erneutem Fehler melde dich bei der Kursleitung.
