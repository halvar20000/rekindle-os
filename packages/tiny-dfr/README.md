# tiny-dfr 0.3.5-2+rekindle2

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
In die Bauanleitung oben gehört dann auch: `echo rekindle-keyd-fn.diff >> debian/patches/series`.
