# rekindle-archive-keyring

Öffentlicher Signierschlüssel des Rekindle-Paketarchivs.

- Fingerabdruck: `1BDC 86A0 65CA 78DE 9366  F379 1C9B BEFC BFF6 D0A7` (ed25519, gültig bis 2029-12)
- Der private Schlüssel liegt **nicht** im Repo, sondern in `Projects/os-private/apt-signing` (Modus 700), samt Widerrufszertifikat.
- `rekindle-apt-source <URI>` schreibt `/etc/apt/sources.list.d/rekindle.sources` (Suite `trixie`, Komponente `main`, `Signed-By` auf diesen Schlüssel). Zum Testen: `file:/mnt/server/Projects/rekindle-apt`.

- `/etc/apt/preferences.d/rekindle-cutefish-freeze.pref`: Pakete aus `download.cutefish.org` bekommen Priorität -1. Cutefish kommt eingefroren aus dem Rekindle-Archiv (`tools/freeze-cutefish.sh`, Liste in `packages/cutefish-freeze/FREEZE.txt`). Die Pins der selbst gebauten Pakete (Priorität 50) bleiben wirkungslos daneben stehen.
