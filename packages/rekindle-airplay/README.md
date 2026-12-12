# rekindle-airplay

Ton des Macs an AirPlay-Lautsprecher senden (HomePod, HomePod mini, Apple TV, AirPlay-Receiver), wie am Mac
über das AirPlay-Symbol in der Menüleiste.

Ablauf:

- PipeWire bekommt einen Lautsprecher „AirPlay“ (Null-Sink). `rekindle-airplay-feed.service` schreibt dessen Ton mit `pw-record`
  ohne Unterbrechung (auch Stille) in eine FIFO unter `~/.local/state/rekindle-airplay/pipe/`. Eine Pipe-Sink riss ab,
  sobald nichts spielte; dann pausierte OwnTone und die HomePods brachen ab. Der Aufnahme-Stream heißt
  `cutefish.internal.rekindle-airplay`, damit das Kontrollzentrum keine Aufnahme-Warnung zeigt.
- OwnTone (Paket `owntone`, läuft als User-Dienst `rekindle-airplay.service`) liest die FIFO (`pipe_autostart`) und
  sendet per AirPlay 1/2 an die gewählten Geräte. AirPlay hat etwa 2 s Verzögerung.
- `rekindle-airplay-menu` (Autostart) ist ein StatusNotifierItem mit eigenem dbusmenu (nur python3-gi):
  - Linksklick öffnet die Geräteliste zum Anhaken.
  - Ist ein Gerät gewählt, werden Standardausgabe und laufende Wiedergaben auf „AirPlay“ gelegt;
    ist keines gewählt, auf die vorherige Ausgabe.
  - Lautstärke in 10-%-Schritten.
  - Apple TV fragt beim ersten Mal einen PIN ab (zenity).

PipeWires eigenes AirPlay (RAOP) reicht nicht: HomePods antworten darauf nicht (nur AirPlay 2).
  - Bietet auf dem Session-Bus `org.rekindle.AirPlay` an (`Devices` → `a(ssb)`, `SetSelected(s, b)`, Signal `Changed`);
    damit zeigen Ton-Menü und Kontrollzentrum (cutefish-compositor +rekindle4) die Geräte direkt.
