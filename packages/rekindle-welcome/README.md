# rekindle-welcome

Willkommensfenster von Rekindle OS (Python, GTK 4). Startet einmal nach der ersten Anmeldung
(`/etc/xdg/autostart`, nicht im Live-System; Merker `~/.config/rekindle/welcome-done`) und jederzeit
über Apps → Willkommen.

1. Begrüßung
2. Tastenkürzel: Mac (⌘) oder Windows (Strg), schaltet `rekindle-keys` um (polkit `org.rekindle.keys`)
3. Apps: ArtCraft Launcher öffnen; Firefox, Thunderbird, LibreOffice, VLC, Steam, Bottles, RetroArch aus Flathub
   (systemweit; Mitglieder der Gruppe sudo brauchen dafür kein Passwort, Flatpak-polkit-Regel)
4. Datensicherung: öffnet `rekindle-backup` zum Einrichten (Seite nur, wenn das Paket installiert ist)
5. Tipps (⌘Leertaste, ⌘Tab, ⌘⌥Esc, Discover, Apps, Quick Share/LocalSend), passend zur gewählten Tastatur
6. Fertig

Sprache: Deutsch bei deutschem Gebietsschema, sonst Englisch. Testen einer Seite: `REKINDLE_WELCOME_PAGE=2 rekindle-welcome`.
