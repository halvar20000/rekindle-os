# rekindle-desktop

Grundausstattung des Rekindle-Desktops.

| Was | Wie |
|---|---|
| Taskmanager / Systeminfo | `cutefish-system-monitor` (wie die Aktivitätsanzeige) und `kinfocenter` (wie der Systembericht); auf dem 11,5 getestet. kinfocenter erscheint als „System Information“ (`rekindle-systeminfo.desktop`), weil der KDE-Eintrag `OnlyShowIn=KDE` hat |
| Suche (wie Spotlight) | `Recommends: ulauncher` (Release-deb von github.com/Ulauncher/Ulauncher, GPL-3), Autostart `ulauncher.desktop`; ⌘Leertaste kommt aus `rekindle-mac-keys`. Eigene Erweiterung `/usr/share/ulauncher/extensions/rekindle-files` (API v3): `f <name>` sucht im plocate-Index unter `~`, `/media`, `/run/media`, ohne versteckte Ordner; Enter öffnet, zweite Aktion zeigt den Ordner. `plocate-updatedb.timer` läuft stündlich (Drop-in) |
| App Store | Discover + Flatpak-Backend; Flathub wird als System-Remote eingetragen (`flathub.flatpakrepo`, ohne Netz) |
| Browser | Chromium (Debian, Sicherheitsupdates über trixie-security) ist vorinstalliert und per `/etc/xdg/mimeapps.list` Standard; Erweiterungen (Bitwarden, NordVPN …) aus dem Chrome Web Store. Firefox und Brave bietet das Willkommensfenster an (volles uBlock Origin, Netflix) |
| Videoanrufe | `rekindle-whatsapp.desktop`: WhatsApp Web als Chromium-App-Fenster (`--app`, Anrufe im Browser werden seit 2026 pro Konto freigeschaltet, beim Testkonto am 11.12.2026 noch nicht), eigenes Symbol (kein WhatsApp-Logo), im Dock neben Chromium. Signal, Zoom, Jitsi Meet im Willkommensfenster |
| LocalSend (iPhone + Android, App auf dem Telefon nötig) | `rekindle-flatpak-apps.service` installiert alle IDs aus `flatpak-apps.list` aus Flathub, sobald Netz da ist, im Hintergrund mit stiller Wiederholung (1 min, verdoppelt bis 30 min), nicht im Live-System; Autostart `/etc/xdg/autostart/localsend.desktop` mit `--hidden` |
| Android Quick Share ohne App | `Recommends: open-quickshare` (Release-deb von github.com/ignotusbucius/open-quickshare, GPL-3); Autostart `/etc/xdg/autostart/rekindle-quickshare.desktop` → `quickshare-autostart` (startet nicht, wenn der Autostart in der App abgeschaltet ist; die App lässt nur eine Instanz zu, ihr eigener Eintrag stört also nicht) |
| Bluetooth-4.0-Workaround | `PACKET_BLE_ADVERT=header` in `/etc/environment` (postinst, mit Markierung; postrm entfernt nur die eigene Zeile). Grund: Ohne erweitertes BLE-Advertising (BCM20702 u. a.) schlägt die 60-Byte-Anzeige fehl, die Kopfanzeige verweist trotzdem darauf und das Telefon holt die Daten nie per GATT ab. Gemeldet als open-quickshare Issue #25 |
| Mac-Knöpfe in Craft-Apps | Die Craft-Apps (egui) schalten unter Linux den Systemrahmen ab und zeichnen eigene Windows-/GNOME-Knöpfe. `craft-titlebar.env` (Liste) kommt per postinst als markierter Block in `/etc/environment`: `CRAFT_TITLEBAR=system` (suite-weit, craft-window) und je App `<APP>_TITLEBAR=system` sowie das ältere `<APP>_SYSTEM_TITLEBAR=1`. Dann behalten die Fenster den Systemrahmen und Rekindle zeichnet die farbigen Knöpfe. Flatpaks erben die Variablen. Wirkt ab dem nächsten Anmelden; postrm entfernt den Block. Neue Craft-Apps in der Liste ergänzen |
| Mac-Knöpfe in Steam | Steam zeichnet seine Titelleiste selbst, ohne Schalter. Autostart `rekindle-steam-skin.desktop` → `/usr/lib/rekindle/steam-skin`: holt einmalig „Adwaita for Steam“ in der festgelegten Version (`VERSION=`, Tag, per `git clone`) nach `~/.local/share/rekindle/` und spielt ihn bei jedem Anmelden mit `--windowcontrols-theme macos --windowcontrols-layout macos` ein (Steam-Updates setzen ihn zurück). Für `~/.steam/steam` und Flatpak-Steam; ohne Steam tut es nichts. Aus: `~/.config/rekindle/steam-skin.off`; entfernen: `steam-skin --uninstall`. Wirkt nach Steam-Neustart. Am 11,2 am 21.12. getestet (Skin von Hand) |

Hinweise:
- Cutefish liest `~/.config/autostart` vor `/etc/xdg/autostart`; ein gleichnamiger Benutzer-Eintrag ersetzt den des Systems.
- Die LocalSend-Option „Beim Start öffnen“ wirkt unter Cutefish nicht (kein Background-Portal), daher der Systemeintrag.
- Packet (Flathub) funktioniert mit Samsung-Telefonen auf diesen Macs nicht (nur WLAN-Weg, kein BLE-Signal) und ist bewusst nicht dabei.
- Im Hotel-/Gäste-WLAN (Client-Isolation) weicht open-quickshare auf den Hotspot des Telefons aus (NetworkManager-Verbindung `packet-js-join`), danach wird das vorige WLAN wiederhergestellt.
