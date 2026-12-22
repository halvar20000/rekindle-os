# Checkliste: Release veröffentlichen

Gilt für jede Version, zuerst für **0.1 (erste öffentliche Beta)**. Ausführen auf dem Rechner mit dem
Projektordner, in dem `testing/pkg/` (alle gebauten Pakete) und `../os-private/apt-signing` liegen.

## 1. Vorher prüfen

- [ ] Alle gewünschten PRs sind gemergt, `git pull` im Projektordner.
- [ ] Version stimmt: `VERSION_ID` in `packages/rekindle-release/os-release` (für 0.1 schon gesetzt).
      Für eine neue Version dort und in `debian/changelog` erhöhen, Paket neu bauen.
- [ ] Release-Notizen auf Englisch liegen unter `docs/release-notes/<version>.md`.
- [ ] Die neuesten Pakete liegen in `testing/pkg/` (nach jedem gemergten PR neu gebaut).

## 2. Paketarchiv und ISO bauen

```bash
cd <projektordner>
tools/apt-publish.sh                                    # Archiv neu aufbauen und signieren
sudo tools/build-iso.sh testing/iso/cutefish-*.iso ~/rekindle-iso ~/rekindle-os-0.1-amd64.iso   # nicht /tmp (nodev)
```

## 3. ISO testen (vor dem Hochladen)

- [ ] ISO mit balenaEtcher auf einen USB-Stick schreiben.
- [ ] Auf mindestens einem Mac live starten (⌥ halten, „EFI Boot“): Startmenü zeigt „Rekindle OS 0.1“,
      WLAN, Ton, Tastatur, Trackpad gehen.
- [ ] Einmal installieren (z. B. auf dem MacBook Pro 11,2 oder einer zweiten Platte):
      Installer läuft durch, nach dem Neustart richtet `rekindle-hwsetup` die Hardware ein,
      Willkommensfenster erscheint.
- [ ] Bei T1-Macs: `EFI/APPLE` ist nach der Installation noch da.

## 4. Veröffentlichen

```bash
tools/release.sh --check ~/rekindle-os-0.1-amd64.iso    # prüft Größe (< 2 GiB), Name, Notizen
tools/release.sh ~/rekindle-os-0.1-amd64.iso            # GitHub-Release als Entwurf
# mit SourceForge-Spiegel:  SF_USER=<sourceforge-name> tools/release.sh ~/rekindle-os-0.1-amd64.iso
```

Dann auf GitHub unter *Releases* den Entwurf öffnen, ansehen, **„Set as the latest release“** anhaken
(nicht „pre-release“) und **„Publish release“** klicken.

## 5. Danach

- [ ] rekindleos.org/download.html zeigt Dateiname, Größe und Prüfsumme an.
- [ ] Roadmap: Zeile „Public ISO on GitHub Releases and a mirror“ auf Done.
- [ ] README: Satz „es gibt noch kein öffentliches ISO“ entfernen.

## Einmalig: SourceForge einrichten

1. Konto auf sourceforge.net anlegen, Projekt **rekindle-os** erstellen (Name muss genau so heißen,
   die Website verlinkt `sourceforge.net/projects/rekindle-os`).
2. Unter *Account → SSH Settings* den öffentlichen SSH-Schlüssel eintragen (`cat ~/.ssh/id_ed25519.pub`).
3. Ab dann reicht `SF_USER=<name>` beim Aufruf von `tools/release.sh`.
