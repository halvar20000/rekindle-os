# owntone

OwnTone 29.4 (GPL-2.0+, github.com/owntone/owntone-server) als Debian-Paket für Rekindle.
Debian trixie enthält OwnTone nicht.

Wofür: PipeWire kann nur AirPlay 1. HomePods (auch mini) nehmen dessen Verbindung an, antworten aber nicht
(`mod.raop-sink: error -32`). OwnTone spricht AirPlay 2 mit der Kopplung, die HomePods verlangen.
Eingebunden wird es durch `rekindle-airplay`.

Bauen im trixie-chroot:

```
bash build.sh /build/owntone-pkg
```

`build.sh` lädt den Release-Tarball und prüft die SHA-256-Summe. Gebaut wird ohne Spotify, Last.fm,
Systemdienst und Konfigurationsdatei.
