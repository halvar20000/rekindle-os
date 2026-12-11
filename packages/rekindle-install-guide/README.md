# rekindle-install-guide

Schützt auf Macs mit T1/T2 die Apple-Daten auf der EFI-Partition und führt vor dem Installer durch die
richtige Installationsart. Anleitung für Nutzer: [`docs/installation-mac.md`](../../docs/installation-mac.md).

| Teil | Was |
|---|---|
| `rekindle-efi-apple-guard.service` (nur Live-System, `boot=live`) | `efi-apple-guard start`: interne Festplatte (nicht wechselbar, nicht der Live-Stick) prüfen, Befund nach `/run/rekindle/install-status.json`, `EFI/APPLE` nach `/run/rekindle/efi-apple` (0700) sichern. Beim Stoppen (Herunterfahren, Neustart, auch „Jetzt neu starten“ im Installer) `restore`: in jede EFI-Partition derselben Festplatte, der `EFI/APPLE` fehlt, zurückspielen. |
| `rekindle-install` | Ersetzt per `dpkg-divert` den Startmenü-Eintrag des Installers; den Autostart im Live-System übernimmt ein gleichnamiger Eintrag in `/etc/skel/.config/autostart` (Benutzer-Einträge haben Vorrang, die `/etc/xdg`-Datei ist eine Konfigurationsdatei). Kein Mac → Installer sofort. Mac ohne T1/T2 → kurzer Hinweis. T1/T2: macOS da → „macOS behalten“ mit Anleitung (Platz frei: manuelle Partitionierung; sonst erst in macOS verkleinern); nur `EFI/APPLE` da → „gesichert“; nichts da → Internet-Wiederherstellung. Nach dem Installer `pkexec efi-apple-restore` (Polkit: aktive Sitzung ohne Passwort, darf nur zurückspielen). |

Warum: Auf T1-Macs liegen in `EFI/APPLE/EMBEDDEDOS/FDRData` die Gerätedaten, ohne die Touch ID nicht
eingerichtet werden kann (`rekindle-t1-import.service`). „Festplatte löschen und installieren“ formatiert
die EFI-Partition. APFS lässt sich unter Linux nicht verkleinern, darum geht „neben macOS“ nur mit
vorher in macOS freigegebenem Platz.

Test: `REKINDLE_INSTALL_PAGE=keep|saved|gone|plain rekindle-install` zeigt die Seiten ohne Befund.
Die Sicherungslogik ist mit simulierten Befehlen getestet, auf echter Hardware noch nicht.
