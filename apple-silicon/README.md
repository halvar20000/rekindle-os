# Rekindle OS für Apple Silicon (M1/M2)

- `install.sh` – Installation aus macOS heraus (Weg B, Beta, ungetestet). Lädt das Rekindle-Abbild aus einem
  GitHub-Release (`apple-silicon-beta`, in Teilen < 2 GB) und startet damit den Asahi-Installer.
- Abbild bauen: `tools/build-asahi-image.sh`
- Einrichtung auf einem installierten Debian Bananas (Weg A): `tools/asahi-setup.sh`
- Prüfen, was bereitliegt: `tools/asahi-check.sh`

Anleitung, Stand und Risiken: [docs/apple-silicon.md](../docs/apple-silicon.md)
