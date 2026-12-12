# Website rekindleos.org

Statische Website (reines HTML/CSS/JS, kein Build-Schritt), Sprache Englisch.
Wird bei jedem Push auf `main`, der `website/` ändert, per `.github/workflows/pages.yml` auf GitHub Pages veröffentlicht.

| Datei | Inhalt |
|---|---|
| `index.html` | Startseite: Features, Zielgruppe, Stand |
| `download.html` | Download (GitHub Releases + SourceForge-Mirror), Prüfsumme, USB-Stick |
| `hardware.html` | Unterstützte Macs, getestete Modelle |
| `install.html` | Installationsanleitung (englische Fassung von `docs/installation-mac.md`) |
| `faq.html` | Häufige Fragen |
| `assets/js/site.js` | Menü und automatische Download-Daten aus dem neuesten GitHub-Release |

## Downloads

Die Download-Seite liest das **neueste GitHub-Release** über die GitHub-API. Damit sie es findet:

- Das ISO als Release-Asset mit Endung `.iso` hochladen (z. B. `rekindle-os-0.1-amd64.iso`, max. 2 GB pro Datei).
- Optional eine Prüfsummen-Datei mit `sha256` oder `SHA256SUMS` im Namen. GitHub zeigt die SHA-256 zusätzlich selbst an.
- Dieselben Dateien auf SourceForge in einen Ordner mit dem Tag-Namen legen (`/rekindle-os/files/<tag>/`).

Solange es kein Release gibt, zeigt die Seite „No public release yet“.

## Eigene Domain

Nach dem Kauf von `rekindleos.org`: Datei `website/CNAME` mit Inhalt `rekindleos.org` anlegen, beim Registrar
die vier A-Records von GitHub Pages (185.199.108.153, .109.153, .110.153, .111.153) und `www` als CNAME auf
`halvar20000.github.io` setzen, dann unter Settings → Pages „Enforce HTTPS“ aktivieren.
