# Rekindle OS auf Apple Silicon (M1/M2) – Stand und Anleitung

Stand 15.12.2026, **Entwicklung / Beta, noch auf keinem Gerät getestet.** Ziel sind nur M1 und M2
(M3 hat unter Asahi noch keine Grafik, M4/M5 nur Textkonsole). Erstes Testgerät: Mac mini M2 (2023, `Mac14,3`, `j473`).

## Wie es aufgebaut ist

| Schicht | Woher |
|---|---|
| Start (m1n1, U-Boot, GRUB), Kernel mit Apple-Treibern, Grafik (Mesa/Asahi), Ton, WLAN-Firmware aus macOS | **Debian Bananas** – das offizielle Debian-Team für Apple Silicon, Debian 13 + Asahi-Pakete (`bananas-archive.debian.net`) |
| Oberfläche | **Cutefish Nightly für arm64** (`download.cutefish.org`, `trixie-nightly`) |
| Rekindle | die Pakete aus diesem Repo (fast alle `Architecture: all`), auf dem Mac selbst gebaut; Rekindle-Fassungen von Compositor, Files, Einstellungen und Terminal nativ für arm64 gebaut |

Rekindle ersetzt also nicht den Apple-Silicon-Teil, sondern setzt auf das, was Debian dafür pflegt. Das ist dieselbe
Idee wie beim Intel-ISO (Debian + Cutefish + Rekindle obendrauf).

Für Intel-Macs gebaute Teile (T1/T2, FaceTime-HD, Cirrus-Ton) kommen auf Apple Silicon nicht ins System.
`rekindle-hwsetup` (0.3) erkennt Apple Silicon am Gerätebaum und stellt nur die Mac-Tastatur ein (MacBook Pro 13" mit
Touch Bar zusätzlich `tiny-dfr`).

## Zwei Wege

**Weg A – jetzt (zum Testen und Entwickeln):** Debian Bananas aus macOS heraus installieren (Abbild „Konsole“),
dann auf dem Mac `tools/asahi-setup.sh`. Daraus wird ein Rekindle-System mit Cutefish.

**Weg B – später (für alle):** `tools/build-asahi-image.sh` baut aus dem Bananas-Abbild ein fertiges Rekindle-Abbild,
`apple-silicon/install.sh` installiert es aus macOS heraus mit dem Asahi-Installer (so wie Omarchy oder Fedora Asahi
Remix). Beides ist geschrieben, aber ungetestet; es setzt voraus, dass Weg A läuft.

## Weg A Schritt für Schritt (Mac mini M2)

### 0. Vorher in macOS

1. **Time-Machine-Backup** machen.
2. macOS auf einen aktuellen Stand bringen (mindestens 13.5).
3. Eine **USB-C-Tastatur** oder einen USB-C-auf-USB-A-Adapter bereitlegen: Beim Mac mini M2 ging eine USB-A-Tastatur
   an den USB-A-Buchsen in der Textkonsole von Debian zeitweise nicht (bekannter Fehler im Kernel). Bildschirm am
   **HDMI-Anschluss** anschließen (Bild über USB-C/Thunderbolt geht unter Asahi noch nicht). Netzwerkkabel hilft.
4. Prüfen, was im Netz bereitliegt (ändert nichts), im Terminal von macOS:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/halvar20000/rekindle-os/claude/project-thread-uj2yca/tools/asahi-check.sh | BRANCH=claude/project-thread-uj2yca sh
   ```
   Die Ausgabe (auch in `~/rekindle-asahi-check.txt`) an Claude schicken. Entscheidend: gibt es Cutefish für arm64?

### 1. Debian Bananas installieren (aus macOS heraus)

```bash
curl -fsSL https://bananas-archive.debian.net/install | sh
```

- Der Installer ist der Asahi-Installer mit Debian-Abbildern. Er fragt nach dem Passwort von macOS.
- **Platz:** „r“ (resize) wählen und macOS so verkleinern, dass **mindestens 60 GB** frei werden. Danach den freien
  Platz für Debian nutzen. Nur der Installer verändert die Partitionen; selbst nichts an macOS ändern.
- Abbild: **Konsole/Minimal** (nicht GNOME/KDE), Name z. B. „Rekindle“.
- Am Ende den Anweisungen folgen: Mac ausschalten, Einschaltknopf **gedrückt halten**, bis „Startoptionen werden
  geladen“ erscheint, das neue System wählen, Passwort von macOS eingeben und die reduzierte Sicherheit **nur für
  dieses System** bestätigen. macOS bleibt dabei voll geschützt.
- Beim ersten Start von Debian einen Benutzer anlegen (z. B. `halvar100`) und Netzwerk einrichten
  (Kabel geht sofort; WLAN mit `nmtui`, falls vorhanden).

### 2. Rekindle draufsetzen (im Debian auf dem Mac mini)

```bash
sudo apt update && sudo apt install -y git
git clone https://github.com/halvar20000/rekindle-os ~/rekindle-os
cd ~/rekindle-os && git checkout claude/project-thread-uj2yca
sudo tools/asahi-setup.sh 2>&1 | tee ~/asahi-setup.txt
sudo reboot
```

Dauert etwa 20–40 Minuten (Cutefish laden, vier Cutefish-Pakete mit den Rekindle-Patches nativ bauen). Wenn ein Patch
nicht auf den arm64-Stand passt, baut das Skript weiter und nimmt dafür die unveränderte Cutefish-Fassung; am Ende steht
„NICHT gebaut: …“. Dann `~/asahi-setup.txt` an Claude schicken. Schneller Testlauf ohne Patches:
`sudo tools/asahi-setup.sh --ohne-patches`. Mit HomePod-Ton: `--airplay` (baut OwnTone, ~10 min länger).

Später aktualisieren: `cd ~/rekindle-os && git pull && sudo tools/asahi-setup.sh`.

## Risiken für macOS (Doppelstart über den Asahi-Installer)

- **Datenverlust ist unwahrscheinlich, aber möglich**: Das Verkleinern des APFS-Containers macht der Installer im
  laufenden macOS mit Apples eigenem Werkzeug. Bei Stromausfall oder vollem Datenträger kann es schiefgehen →
  Backup vorher, Mac am Strom, mindestens 70 GB frei in macOS.
- **Nur über den Installer partitionieren.** Die kleinen Zusatzpartitionen (Asahi-„Stub“ mit macOS-Startdateien, EFI)
  nicht in der Festplattendienstprogramm-App löschen oder verändern; sonst startet weder Linux noch (im Extremfall) der
  Startauswahl-Bildschirm richtig. Entfernen später nur nach der Asahi-Anleitung (Partitions-Spickzettel).
- **Sicherheit von macOS bleibt unverändert**: Apple Silicon hat die Startsicherheit pro System. „Reduzierte
  Sicherheit“ gilt nur für das Rekindle/Debian-System. macOS-Updates funktionieren weiter.
- **FileVault** kann an bleiben; der Installer fragt bei Bedarf nach dem Passwort.
- **Standard-Startsystem**: bleibt macOS. Ändern in der Startauswahl (Einschaltknopf halten): Wahltaste (⌥)
  gedrückt halten und beim gewünschten System „Immer verwenden“ klicken.
- **Rückweg**: Rekindle/Debian entfernen und den Platz an macOS zurückgeben geht, braucht aber Terminal-Befehle
  (`diskutil`), nicht das Festplattendienstprogramm allein.

## Was unter Asahi auf dem Mac mini M2 geht (laut Asahi-Projekt)

HDMI-Bild, Grafikbeschleunigung, Ethernet, WLAN, Bluetooth, Lautsprecher und Kopfhörer, USB, Ruhezustand.
HDMI-Ton als Vorschau mit Aussetzern. **Noch nicht:** Bild über USB-C/Thunderbolt (DP Alt Mode), Thunderbolt-PCIe.
Asahi nutzt 16-KB-Speicherseiten; einzelne Programme (vor allem ältere Electron-/Chromium-Apps) laufen damit nicht.

## Offene Punkte

- Cutefish-Nightly für arm64: Verfügbarkeit und Stand noch unbestätigt (`tools/asahi-check.sh`).
- Läuft der eigene Cutefish-Compositor (Skia, Wayland) auf der Asahi-Grafik (`/dev/dri`, Mesa „asahi“)?
- Rekindle-Patches gegen den arm64-Stand von Cutefish.
- `rekindle-desktop` empfiehlt Pakete, die es für arm64 nicht gibt (ulauncher, open-quickshare, artcraft-launcher):
  werden übersprungen.
- Weg B: Abbild bauen und hosten (GitHub-Release in Teilen < 2 GB), Installer-Text und Symbol („Rekindle OS“).
