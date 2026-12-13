# Cutefish-Freeze

Rekindle nutzt nicht die tägliche Cutefish-Nightly, sondern einen geprüften Stand.

- `tools/freeze-cutefish.sh` lädt den aktuellen Nightly-Stand (Prüfkette: InRelease-Signatur mit `cutefish-archive-key.asc` → Packages.gz → jedes deb) nach `testing/pkg/cutefish-freeze/` und schreibt `FREEZE.txt`.
- `tools/apt-publish.sh` nimmt die Pakete ins Rekindle-Archiv auf.
- `rekindle-archive-keyring` sperrt die Cutefish-Quellen (Priorität -1), damit nur noch der eingefrorene Stand installiert wird.
- Selbst gebaut und daher nicht übernommen: `cutefish-settings`, `cutefish-terminal`, `cutefish-installer`, `cutefish-compositor`, `cutefish-filemanager` (je `+rekindle1`, gebaut aus derselben Nightly).

Neuen Stand übernehmen: Nightly prüfen (z. B. auf einem Testgerät), dann `tools/freeze-cutefish.sh`, die eigenen Pakete mit ihren `build.sh` neu bauen, `tools/apt-publish.sh`.

Quellpaket eines eingefrorenen Pakets ohne Cutefish-Archiv (z. B. für die `build.sh` von Compositor und Files):
`tools/cutefish-source-from-git.sh <paket> <ausgabeordner>` holt den Upstream-Commit aus `FREEZE.txt` und `debian/` aus github.com/cutefishos/packaging.
