# Rekindle OS auf Apple Silicon (M1/M2) – Stand und Anleitung

Stand 22.12.2026, **Beta. Weg A am 22.12. auf einem MacBook Pro 14" M1 Pro (MacBookPro18,3) erfolgreich getestet:**
Cutefish-Oberfläche, WLAN, Tastatur, Ton, Helligkeit, Andocken, Ruhezustand gehen. Touch ID geht unter Asahi nicht
(Secure Enclave, kein Linux-Treiber). Weg B ist noch ungetestet. Ziel sind nur M1 und M2
(M3 hat unter Asahi noch keine Grafik, M4/M5 nur Textkonsole). Erstes Testgerät: Mac mini M2 (2023, `Mac14,3`, `j473`).

## Wie es aufgebaut ist

| Schicht | Woher |
|---|---|
| Start (m1n1, U-Boot, GRUB), Kernel mit Apple-Treibern, Grafik (Mesa/Asahi), Ton, WLAN-Firmware aus macOS | **Debian Bananas** – das offizielle Debian-Team für Apple Silicon, Debian 13 + Asahi-Pakete (`bananas-archive.debian.net`) |
| Oberfläche | **Cutefish Nightly für arm64** (`download.cutefish.org`, `trixie-nightly`). Debian Bananas installiert inzwischen **Debian Testing** (Qt 6.11) statt Debian 13; die Nightly verlangt aber Qt 6.8.2. Deshalb baut `tools/asahi-cutefish-build.sh` Cutefish aus deren Quellen auf dem Mac neu (lokale Quelle, Fassungen `+asahi1`, ~35 min auf M1 Pro) |
| Rekindle | die Pakete aus diesem Repo (fast alle `Architecture: all`), auf dem Mac selbst gebaut; Rekindle-Fassungen von Compositor, Files, Einstellungen und Terminal nativ für arm64 gebaut |

Rekindle ersetzt also nicht den Apple-Silicon-Teil, sondern setzt auf das, was Debian dafür pflegt. Das ist dieselbe
Idee wie beim Intel-ISO (Debian + Cutefish + Rekindle obendrauf).

Für Intel-Macs gebaute Teile (T1/T2, FaceTime-HD, Cirrus-Ton) kommen auf Apple Silicon nicht ins System.
`rekindle-hwsetup` (0.4) erkennt Apple Silicon am Gerätebaum und stellt nur die Mac-Tastatur ein (MacBook Pro 13" mit
Touch Bar zusätzlich `tiny-dfr`).

## Zwei Wege

**Weg A – jetzt (zum Testen und Entwickeln):** Debian Bananas aus macOS heraus installieren (Abbild „Konsole“),
dann auf dem Mac `tools/asahi-setup.sh`. Daraus wird ein Rekindle-System mit Cutefish.

**Weg B – für alle (Beta):** `tools/build-asahi-image.sh` baut aus dem Bananas-Abbild ein fertiges Rekindle-Abbild,
`apple-silicon/install.sh` installiert es aus macOS heraus mit dem Asahi-Installer (so wie Omarchy oder Fedora Asahi
Remix). Beim ersten Start fragt die Ersteinrichtung (`rekindle-firstboot`) grafisch nach Sprache, Tastatur, Zeitzone,
WLAN und Benutzerkonto. Kein Terminal unter Linux; in macOS genau eine Zeile (siehe unten).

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
- Das Konsolen-Abbild meldet sich als `root` an und hat kein WLAN-Werkzeug. Am einfachsten: Android-Handy per USB,
  „USB-Tethering“ an, dann (als root):
  ```
  loadkeys sg        # Schweizer Tastatur (deutsch: loadkeys de)
  printf '[Match]\nName=enx*\n[Network]\nDHCP=yes\n' > /etc/systemd/network/usb.network
  systemctl restart systemd-networkd
  rm -f /etc/resolv.conf; echo nameserver 1.1.1.1 > /etc/resolv.conf
  ```
  Schrift zu klein: `setfont -d`.

### 2. Rekindle draufsetzen (im Debian auf dem Mac mini)

```bash
apt update && apt install -y git
git clone https://github.com/halvar20000/rekindle-os
cd rekindle-os
tools/asahi-setup.sh
adduser halvar100 && usermod -aG sudo halvar100
hostnamectl set-hostname rekindle && echo 127.0.1.1 rekindle >> /etc/hosts
reboot
```

Dauert auf dem M1 Pro etwa 35 Minuten (Cutefish für Testing bauen, vier Cutefish-Pakete mit den Rekindle-Patches). Wenn ein Patch
nicht auf den arm64-Stand passt, baut das Skript weiter und nimmt dafür die unveränderte Cutefish-Fassung; am Ende steht
„NICHT gebaut: …“. Dann `~/asahi-setup.txt` an Claude schicken. Schneller Testlauf ohne Patches:
`sudo tools/asahi-setup.sh --ohne-patches`. Mit HomePod-Ton: `--airplay` (baut OwnTone, ~10 min länger).

Später aktualisieren: `cd ~/rekindle-os && git pull && sudo tools/asahi-setup.sh`.

## Weg B: Abbild bauen und veröffentlichen (einmal pro Version, auf einem Mac mit Weg A)

1. Auf dem M1/M2 mit laufendem Rekindle (Weg A), ~25 GB frei unter `/var/tmp`:
   ```
   cd ~/rekindle-os && git pull
   sudo tools/build-asahi-image.sh
   ```
   Lädt das aktuelle Bananas-Abbild „Konsole“, richtet darin Rekindle ein (die schon gebauten Cutefish-Pakete aus
   `/var/lib/rekindle-asahi/cf-repo` werden übernommen, `NEU_BAUEN=1` baut sie neu), aktiviert die Ersteinrichtung
   und packt alles nach `~/rekindle-abbild/` (ZIP in Teilen < 2 GB, `parts.txt`, `installer_data.json`).
2. Auf GitHub ein Release mit dem Tag **`apple-silicon-beta`** anlegen (Vorabversion, damit die Download-Seite der
   Intel-ISO unverändert bleibt) und alle Dateien aus `~/rekindle-abbild/` als Assets hochladen.

## Weg B: Installieren (für Nutzer)

In macOS (M1/M2, macOS 13.5 oder neuer, mindestens 70 GB frei, Mac am Strom) das Programm **Terminal** öffnen und
diese eine Zeile einfügen:
```
curl -fsSL https://raw.githubusercontent.com/halvar20000/rekindle-os/main/apple-silicon/install.sh | sh
```
Danach den Fragen des Installers folgen, ausschalten, Einschaltknopf gedrückt halten, „Rekindle OS“ wählen. Beim
ersten Start von Rekindle führt die Ersteinrichtung durch Sprache, Tastatur, Zeitzone, WLAN und Benutzerkonto.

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

- Updates: Cutefish kommt aus der lokalen Quelle; für einen neuen Stand `git pull && sudo tools/asahi-setup.sh`.
- Mac mini M2 noch nicht getestet (USB-A-Tastatur in der Konsole, Bild nur über HDMI).
- `rekindle-desktop` empfiehlt Pakete, die es für arm64 nicht gibt (ulauncher, open-quickshare, artcraft-launcher):
  werden übersprungen.
- Weg B: erstes Abbild bauen, hochladen und auf einem zweiten Mac (Mac mini M2) testen; danach Website-Eintrag
  „Apple Silicon (Beta)“.
