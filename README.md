# Rekindle OS

Ein Linux für **alte Intel-Macs**, das aussieht und sich bedient wie macOS – und auf dem die
Mac-Hardware ohne Bastelei funktioniert. Für Macs, die Apple nicht mehr mit Updates versorgt.

> Rekindle OS ist ein unabhängiges Projekt und steht in keiner Verbindung zu Apple Inc.
> Es enthält keine Apple-Logos, -Schriften, -Hintergrundbilder oder sonstigen Apple-Assets.

## Ziele

1. **Mac-Hardware funktioniert ab Installation**: WLAN (Broadcom), Ton (auch Cirrus CS8409),
   FaceTime-Kamera, Lüftersteuerung, Tastaturbeleuchtung, Hybrid-Grafik, Touch Bar (T1).
2. **Bedienung wie auf dem Mac**: Menüleiste oben mit App-Menüs, Dock, ⌘-Tastenkürzel,
   Trackpad-Gesten, Finder-artiger Dateimanager.
3. **Sicher neben macOS**: Der Installer löscht nie die Mac-Firmware-Dateien auf der
   EFI-Partition (`EFI/APPLE`, auf T1-Macs nötig für Touch Bar und Kamera), prüft vorher und
   sichert sie auf Wunsch.
4. **Extras per Klick**: Das Willkommensfenster bietet Firefox, Brave, Signal, Zoom, Jitsi Meet,
   LibreOffice, Steam, Bottles (Windows-Apps), RetroArch und mehr aus Flathub an. Der ArtCraft
   Launcher für die Craft-Apps ist vorinstalliert, die Apps selbst wählt man darin aus.

## Stand

Basis ist **Cutefish auf Debian 13 (trixie)**, eingefroren auf einen geprüften Stand
([`packages/cutefish-freeze`](packages/cutefish-freeze)). Das Installations-ISO entsteht mit
[`tools/build-iso.sh`](tools/build-iso.sh); nach der Installation erkennt `rekindle-hwsetup` das
Mac-Modell und richtet die passende Hardware-Unterstützung ein.

| Bereich | Stand |
|---|---|
| Bedienung | ⌘-Tastenkürzel (keyd), ⌘Leertaste-Suche (Ulauncher), Dock mit Discover, Willkommensfenster |
| Datensicherung | Stündlich auf USB-Platte oder Netzwerkordner (BorgBackup, optional verschlüsselt), ältere Stände im Dateimanager öffnen ([`rekindle-backup`](packages/rekindle-backup)) |
| Handy | App „Handy“: Android-Handy koppeln, Dateien in beide Richtungen, Zwischenablage, Mitteilungen am Mac, Akku, Klingeln (KDE Connect unsichtbar im Hintergrund, [`rekindle-phone`](packages/rekindle-phone)) |
| Apps | Discover mit Flathub, Chromium als Standardbrowser, WhatsApp Web als App, Quick Share und LocalSend |
| MacBook Pro mit T1 (2016/17) | Touch Bar mit Fn → F1–F12, Touch ID (sudo, Sperrbildschirm, Admin-Dialoge; App zum Anlernen), Ton (CS8409), WLAN im Mesh-Netz, Ruhezustand mit Sperre |
| Ältere Intel-Macs | WLAN (Broadcom), FaceTime-HD-Kamera, Bluetooth-Workarounds |
| T2-Macs (2018–2020, Beta) | Kernel von [t2linux](https://wiki.t2linux.org) (Tastatur, Trackpad, Touch Bar, Ton, Kamera), WLAN-Firmware aus macOS, eigener Boot-Eintrag im ISO ([`rekindle-mac-t2`](packages/rekindle-mac-t2)) |

Getestet auf MacBookPro11,2 (15" 2013/2014), MacBookPro11,5 (15" 2015) MacBookPro13,2 (13" 2016, Touch Bar/T1) und MacBookPro16,2 (13" 2020, Touch Bar/T2: Tastatur, Trackpad, Touch Bar, WLAN, Ton, Ruhezustand).
Hardware-Bestandsaufnahme mit [`testing/mac-hw-check.sh`](testing/mac-hw-check.sh)
(nur lesend, Bericht ohne Seriennummer).

Installation auf dem Mac (macOS behalten, Touch-ID-Daten schützen): [`docs/installation-mac.md`](docs/installation-mac.md).

Die erste öffentliche Beta **Rekindle OS 0.1** ist erschienen: [Download](https://github.com/halvar20000/rekindle-os/releases/latest)
bzw. [rekindleos.org](https://rekindleos.org/download.html). Ablauf für neue Versionen:
[`docs/release-checkliste.md`](docs/release-checkliste.md).

## Lizenz

Der eigene Code von Rekindle OS (Skripte, Installer-Logik, Konfiguration, Themes) steht unter der
[GNU General Public License v3.0](LICENSE). Mitgelieferte Pakete Dritter behalten ihre eigenen Lizenzen.
