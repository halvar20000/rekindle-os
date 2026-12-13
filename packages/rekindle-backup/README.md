# rekindle-backup

App **Datensicherung** / **Backups** (Apps → Datensicherung, auch aus dem Willkommensfenster): sichert den
Benutzerordner automatisch jede Stunde auf eine externe Platte oder einen Netzwerkordner. Technik: BorgBackup
(dedupliziert, komprimiert mit lz4, optional verschlüsselt mit `repokey-blake2`).

- **Einrichten mit einem Klick:** Platte wählen (USB-Platten erscheinen von selbst, die Systemplatte nie), optional
  Passwort, fertig. Mac-formatierte Platten (HFS+/APFS) werden angezeigt, aber gesperrt, mit Hinweis aufs Formatieren.
  „Netzwerkordner verwenden …“ nimmt jeden eingehängten Ordner (z. B. SMB-Freigabe des NAS).
- **Ablage:** `<Platte>/Rekindle Backups/<Rechnername>-<Benutzer>/` (Borg-Archiv), daneben eine `README.txt`.
  Mehrere Macs können dieselbe Platte nutzen. Liegt dort schon eine Sicherung (z. B. nach Neuinstallation), wird sie
  fortgesetzt; ist sie verschlüsselt, fragt die App nach dem Passwort.
- **Automatisch:** systemd-Benutzer-Timer `rekindle-backup.timer` (5 min nach der Anmeldung, dann stündlich, holt
  Verpasstes nach). Ist die Platte nicht eingesteckt, passiert nichts; ist sie angeschlossen, aber nicht eingehängt,
  hängt `udisksctl` sie ein. Nach 7 Tagen ohne Sicherung kommt einmal am Tag eine Erinnerung.
- **Aufbewahrung:** stündlich für 24 Stunden, täglich für 30 Tage, wöchentlich für 52 Wochen, danach monatlich
  (`borg prune` + `borg compact` nach jeder Sicherung).
- **Zurückholen:** „Sicherungen durchsuchen …“ listet die Stände; „Öffnen“ hängt den Stand per `borg mount` unter
  `$XDG_RUNTIME_DIR/rekindle-backup/` ein und öffnet den Benutzerordner darin im Dateimanager. Dateien einfach
  zurückziehen. Beim Schließen der App wird wieder ausgehängt.
- **Ausgelassen:** Caches, Papierkorb, Flatpak-Laufzeiten, Steam-Spiele u. a. (`/usr/share/rekindle/backup/exclude.txt`,
  Pfade relativ zum Benutzerordner). Eigene Ausnahme: leere Datei `.nobackup` in einen Ordner legen.

Dateien: Einstellungen `~/.config/rekindle/backup.json`, Passwort `~/.config/rekindle/backup.pass` (nur für den
Benutzer lesbar), Zustand und Protokoll `~/.local/state/rekindle/backup-state.json` und `backup.log`.

Kommandozeile: `rekindle-backup --run` (jetzt sichern), `--status`, `--list`, `--mount <Stand>`, `--unmount`,
`--disks`, `--setup-folder <Pfad> [--password <PW>]`. Seite zum Testen: `REKINDLE_BACKUP_PAGE=setup|status|browse`.

Noch offen: System-Schnappschüsse vor Updates (Timeshift) und Sicherung direkt auf einen eigenen Server per SSH
(Phase 3, Rekindle Connect).
