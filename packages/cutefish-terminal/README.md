# cutefish-terminal (Rekindle-Fassung)

Cutefish Terminal (MIT, github.com/cutefishos/terminal) mit einem kleinen Patch: Strg+Einfg kopiert, Umschalt+Einfg fügt ein,
Umschalt+Entf kopiert (wie in xterm/Konsole). Diese Tasten sendet die Mac-Belegung von `rekindle-mac-keys` für ⌘C/⌘V/⌘X,
damit Kopieren und Einfügen auch im Terminal mit ⌘ klappt und Strg+C weiter „Abbrechen“ bleibt.

Wie bei `cutefish-settings`: apt-Pin (`/etc/apt/preferences.d/rekindle-cutefish-terminal.pref`) gegen die tägliche
Cutefish-Nightly; für neue Cutefish-Stände `build.sh` im Build-chroot ausführen.

Bekannte Grenze: ⌘T/⌘W/⌘N/⌘F/⌘A werden zu Strg+T/W/N/F/A und gehen im Terminal an die Shell (z. B. Strg+W = Wort löschen).
Die Terminal-eigenen Kürzel dafür bleiben Strg+Umschalt+T/W/N/F/A.
