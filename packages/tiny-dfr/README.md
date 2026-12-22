# tiny-dfr 0.3.5-2+rekindle4

Debians `rust-tiny-dfr` 0.3.5-2 (trixie) mit einem Zusatzpatch für T1-MacBooks:
`rekindle-t1-ibridge.diff` erkennt den Digitizer „Apple Inc. iBridge Touchpad“ und ergänzt die udev-Regeln
(Sitz `seat-touchbar`, Start von `tiny-dfr.service`). Lizenz von tiny-dfr: MIT (Debian-copyright im Paket).

Bauen (in einer trixie-Umgebung):

```sh
apt-get source tiny-dfr && cd rust-tiny-dfr-0.3.5
cp /pfad/zu/rekindle-t1-ibridge.diff debian/patches/ && echo rekindle-t1-ibridge.diff >> debian/patches/series
dch -v 0.3.5-2+rekindle1 -D trixie "Rekindle OS: T1-Touch-Bar (iBridge) erkennen."
apt-get build-dep -y . && dpkg-buildpackage -us -uc -b
```

`rekindle-keyd-fn.diff` (ab +rekindle2): Mit den Mac-Tastenkürzeln greift keyd die Tastatur exklusiv und
gibt Fn als Code 254 (KEYD_FN) aus statt KEY_FN. tiny-dfr nimmt beide, sonst erscheinen F1–F12 nie.
Das allein reicht aber nicht: libinput verwirft Codes oberhalb von KEY_MICMUTE (248), Code 254 kommt also nie an.

`rekindle-keyd-fn-evdev.diff` (ab +rekindle3; Ursache auf dem 13,2 mit `keyd.rvaiya monitor` gefunden, Fix dort am 11.12.2026 bestätigt, ⌘-Kürzel unverändert): tiny-dfr öffnet
„keyd virtual keyboard“ zusätzlich direkt (nur lesen, kein Grab, Gruppe `input` reicht nach dem Rechteabbau),
sobald libinput das Gerät meldet, und schaltet bei Code 254 auf die F-Tasten-Ebene.

In die Bauanleitung oben gehört dann auch:
`printf 'rekindle-keyd-fn.diff\nrekindle-keyd-fn-evdev.diff\n' >> debian/patches/series`.

`rekindle-touchid-hint.diff` (ab +rekindle4): Touch-ID-Hinweis wie unter macOS. Solange
`/run/rekindle-touchbar/touchid` existiert, zeigt die Touch Bar deren Text (z. B. „Mit Touch ID bestätigen“)
und einen Pfeil nach rechts zum Sensor; Berührungen werden dann ignoriert, die Touch Bar wird aufgeweckt.
Die Datei legt `rekindle-touchid-hint.service` aus `rekindle-mac-t2` an (liest das Protokoll von t2-touchid).
Patch-Reihenfolge in `debian/patches/series`: `rekindle-t1-ibridge.diff`, `rekindle-keyd-fn.diff`,
`rekindle-keyd-fn-evdev.diff`, `rekindle-touchid-hint.diff`.
