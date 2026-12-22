# Checkliste: Release veröffentlichen

Gilt für jede Version, aktuell für **0.2**. Ausführen auf dem Rechner mit dem Projektordner, in dem
`testing/pkg/` (alle gebauten Pakete), `testing/iso/` (Cutefish-Grund-ISO) und `../os-private/apt-signing` liegen.

## 1. Vorher prüfen

- [ ] Alle gewünschten PRs sind gemergt, `git checkout main && git pull` im Projektordner.
- [ ] Version stimmt: `VERSION_ID` in `packages/rekindle-release/os-release`. Für eine neue Version dort (drei Stellen),
      in `packages/rekindle-release/debian/changelog` und in `apt/conf/distributions` erhöhen.
- [ ] Release-Notizen auf Englisch liegen unter `docs/release-notes/<version>.md`.
- [ ] Neue Pakete stehen in `tools/build-iso.sh` (`PKGS`) bzw. werden von `rekindle-hwsetup` nachinstalliert.

## 2. Pakete, Archiv und ISO bauen

```bash
cd ~/rekindle-os
sudo apt install -y git curl devscripts debhelper dpkg-dev equivs build-essential xz-utils xorriso squashfs-tools reprepro gnupg mtools gh
tools/build-packages.sh --check      # zeigt, welche Pakete fehlen oder zu alt sind
tools/build-packages.sh              # baut genau diese nach testing/pkg/neu-<version>
```

Erst wenn „Alle Pakete … sind da“ erscheint (dauert, die drei Cutefish-Pakete sind die größten Brocken):

```bash
cd ~/rekindle-os
V=$(sed -n 's/^VERSION_ID="\(.*\)"/\1/p' packages/rekindle-release/os-release)
tools/apt-publish.sh > /dev/null &&
sudo tools/build-iso.sh testing/iso/cutefish-*.iso ~/rekindle-iso-build ~/rekindle-os-$V-amd64.iso 2>&1 | tee ~/iso-bau.log   # nicht /tmp (nodev)
tools/release.sh --check ~/rekindle-os-$V-amd64.iso    # Größe (< 2 GiB), Name, Baudatum, Notizen
```

In `testing/iso/` darf nur ein Cutefish-ISO liegen. Das Log zeigt entfernte Firmware als Zeilen mit „Removing“.

## 3. ISO testen (vor dem Hochladen)

- [ ] ISO mit balenaEtcher auf einen USB-Stick schreiben.
- [ ] Live starten (⌥ halten, „EFI Boot“): Startmenü zeigt „Rekindle OS <version>“, WLAN, Ton, Tastatur, Trackpad gehen.
- [ ] Einmal installieren (z. B. auf dem MacBook Pro 11,2 oder einer zweiten Platte):
      Installer läuft durch, nach dem Neustart richtet `rekindle-hwsetup` die Hardware ein,
      Willkommensfenster erscheint.
- [ ] Bei T1-Macs: `EFI/APPLE` ist nach der Installation noch da.

Zusätzlich für 0.2:

- [ ] Auf beiden Macs (11,2 und 16,2) kurz durchgehen: Andocken, Drei-Finger-Ziehen, Leertaste-Vorschau,
      Fensterknöpfe, Entsperren mit Handy oder Uhr. Es ist nicht sicher festgehalten, auf welchem Mac die Tests
      vom 22.12. liefen.
- [ ] T2-Mac: Touch Bar geht nach einem Neustart (`systemctl is-active tiny-dfr`). Am 22.12. blieb sie auf dem
      16,2 dunkel (`appletbdrm … error -110`); nach einem Neustart ging sie wieder. Hält das ISO nicht auf.
- [ ] Vor dem ISO-Bau: cutefish-settings +rekindle4 auf einem Mac installieren und testen. Einstellungen › Tastatur ›
      Beleuchtung: Der Regler ändert die Helligkeit (0 % = aus), auch auf einem Intel-Mac ohne T2; die
      Helligkeitstasten gehen weiter, und die übrigen Einstellungsseiten öffnen sich.
- [ ] AirPlay: Ton läuft ohne Aussetzer (am 22.12. auf dem 16,2 mit rekindle-airplay 0.8 bestätigt), und ein echtes
      AirPlay-Gerät (HomePod, Apple TV) spielt nach dem Auswählen im Menü. Letzteres ist mit 0.8 noch offen.
- [ ] Apps „Handy“ und „iCloud-Zugang“ sind da und starten.
- [ ] iCloud-Zugang: einmal einen kleinen Ordner und ein paar Fotos kopieren (bisher nie mit echten Daten getestet).
      Klappt das nicht: `rekindle-icloud` in `tools/build-iso.sh` aus `PKGS` nehmen, Abschnitt in den Notizen streichen.
- [ ] T2-Mac, frisch installiert: nach der Einrichtung und einem Neustart zeigt
      `systemctl is-active kait2en-t2-touchid` „active“, und `sudo -k; sudo true` nimmt den Finger.

## 4. Veröffentlichen

```bash
cd ~/rekindle-os
V=$(sed -n 's/^VERSION_ID="\(.*\)"/\1/p' packages/rekindle-release/os-release)
gh auth login                                          # nur beim ersten Mal
tools/release.sh ~/rekindle-os-$V-amd64.iso            # GitHub-Release als Entwurf
# mit SourceForge-Spiegel:  SF_USER=<sourceforge-name> tools/release.sh ~/rekindle-os-$V-amd64.iso
```

Dann auf GitHub unter *Releases* den Entwurf öffnen, ansehen, **„Set as the latest release“** anhaken
(nicht „pre-release“) und **„Publish release“** klicken.

## 5. Danach

- [ ] rekindleos.org/download.html zeigt Dateiname, Größe und Prüfsumme an.
- [ ] Roadmap und README nennen die neue Version.

## Einmalig: SourceForge einrichten

1. Konto auf sourceforge.net anlegen, Projekt **rekindle-os** erstellen (Name muss genau so heißen,
   die Website verlinkt `sourceforge.net/projects/rekindle-os`).
2. Unter *Account → SSH Settings* den öffentlichen SSH-Schlüssel eintragen (`cat ~/.ssh/id_ed25519.pub`).
3. Ab dann reicht `SF_USER=<name>` beim Aufruf von `tools/release.sh`.
