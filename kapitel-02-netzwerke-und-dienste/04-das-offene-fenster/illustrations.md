# Illustrationen – 02.04 v1.0-rc2 (Planung, noch nicht generiert)

Technische Informationen bleiben vollständig im Text. Breite Bilder ungefähr 16:9, wie die Vorgänger. Narrative Motive: 1920er-Nachtstation, nebelverhangene Hafenstadt, Messing, gedämpftes Jadegrün, analoge Filmästhetik, keine Logos und keine Textanweisungen im Bild. Technische Schaubilder aufgeräumt, fachlich eindeutig beschriftet, klare Pfeile und zusätzlich Textsymbole statt ausschließlich Farben. Keine Lösung der Abschlussaufgabe vorwegnehmen.

| Datei | Platzierung | Motiv / Alt-Text |
|---|---|---|
| 0204-01-offenes-fenster.webp | intro.md nach Titel | Historische Telegraphenstation bei Nacht mit geöffnetem Fenster zum dicht verhüllten Hafen. |
| 0204-02-client-und-server.webp | Schritt 1 nach Client/Server-Begriff | Client sendet eine Anfrage an Server; Server liefert eine Antwort. |
| 0204-03-loopback-bindung.webp | Schritt 2 nach Bind-Adresse | HTTP-Dienst auf 127.0.0.1; lokaler Loopback-Client antwortet, Netzwerkadresse nicht gebunden. Beispielport 4280. |
| 0204-04-hafenrelais.webp | Schritt 3 nach Titel | Verlassen wirkendes, beleuchtetes Telegraphenrelais am nebligen Hafen. |
| 0204-05-bind-adressen.webp | Schritt 4 in aufklappbare Selbstkontrolle nach den Tests | Vergleich 127.0.0.1, 0.0.0.0 und 10.26.1.10 mit drei getrennten Zugriffstests; 0.0.0.0 nur serverseitige Bindung, kein Client-Ziel. |
| 0204-06-prozess-und-erreichbarkeit.webp | Schritt 4 nach Selbst-Erklärung | Prozess stellt Listener bereit; zur überprüften HTTP-Antwort müssen Zieladresse, Port und Netzwerkweg passen. |
| 0204-07-ausstehende-meldung.webp | finish.md vor Fortsetzung | Ein neuer Papierstreifen am Empfänger, im Fenster kaum sichtbare Hafenlichter. |

Alle sieben Bilder später als lokale WebP-Dateien unter assets/ ablegen. Markdown-Pfade zwingend mit führendem ./assets/ und nichtleeren deutschen Alt-Texten. Nur nach Stabilisierung des fachlichen RC2 integrieren. Die technische Matrix im Schaubild 05 muss die erwartete Tabelle aus Schritt 4 exakt abbilden. Die Illustration wird erst in der Selbstkontrolle gezeigt, damit sie Vorhersage und eigene Beobachtung nicht vorweg nimmt.

Der Validator akzeptiert in RC2 keine Bildreferenzen und keine WebP-Dateien als vollständigen bildlosen Modus. Sobald Bilder integriert werden, verlangt er alle sieben eindeutigen Namen, korrektes Pfadpräfix, WebP-Signatur mit Dateilänge, Alt-Texte und exakte Vollständigkeit. Tatsächliche visuelle Qualität, Dekodierung und Darstellung in Killercoda separat überprüfen. Keine Bilddateien in RC2.
