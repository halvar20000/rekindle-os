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
4. **Extras optional**: Steam, Windows-Apps, Android-Apps, Emulatoren und die ArtCraft-Suite
   lassen sich per Klick nachinstallieren, sind aber nicht vorinstalliert.

## Stand

**Phase 1: Basis auswählen.** Cutefish (Debian 13) und KDE Plasma im Mac-Stil werden live auf
den Testgeräten verglichen, siehe [`testing/TESTPLAN.md`](testing/TESTPLAN.md).
Hardware-Bestandsaufnahme mit [`testing/mac-hw-check.sh`](testing/mac-hw-check.sh)
(nur lesend, Bericht ohne Seriennummer).

Testgeräte: MacBookPro11,5 (15" 2015), MacBookPro13,2 (13" 2016, Touch Bar/T1),
MacPro5,1, iMac 27" Retina 5K.

## Altbestand

`recipes/`, `files/` und `.github/` stammen aus dem Vorgängerkonzept (Bazzite-basierte
Gaming-Distro „PolyOS“). Sie werden nach der Basis-Entscheidung umgebaut; Teile davon
(Willkommens-Dialog, ArtCraft-Installation, Emulator-Liste) werden zu den optionalen Extras.

## Lizenz

Der eigene Code von Rekindle OS (Skripte, Installer-Logik, Konfiguration, Themes) steht unter der
[GNU General Public License v3.0](LICENSE). Mitgelieferte Pakete Dritter behalten ihre eigenen Lizenzen.
