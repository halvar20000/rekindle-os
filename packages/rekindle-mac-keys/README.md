# rekindle-mac-keys

Mac-Tastenkürzel mit der Cmd-Taste über [keyd](https://github.com/rvaiya/keyd) (Debian-Paket, MIT).

| Mac | wird zu | Hinweis |
|---|---|---|
| ⌘C / ⌘V / ⌘X | Strg+Einfg / Umschalt+Einfg / Umschalt+Entf | klappt auch im Terminal; Strg+C bleibt dort „Abbrechen“ |
| ⌘Z, ⌘⇧Z | Strg+Z, Strg+Umschalt+Z | |
| ⌘A ⌘S ⌘F ⌘G ⌘T ⌘W ⌘N ⌘O ⌘P ⌘R ⌘L | Strg+… | |
| ⌘Q | Alt+F4 | |
| ⌘Tab, ⌘⇧Tab | Alt+Tab (gehalten), Alt+Umschalt+Tab | Programmwechsel wie am Mac |
| ⌘← ⌘→ / ⌘↑ ⌘↓ | Pos1 / Ende, Strg+Pos1 / Strg+Ende | |
| ⌘⌫ | Umschalt+Pos1 (Zeilenanfang markieren) | |

Alle anderen ⌘-Kombinationen gehen unverändert durch (Kürzel der Oberfläche).
Auswahl bei der Installation per debconf (`rekindle-mac-keys/mode`: `mac`/`pc`, vorbelegbar per Preseed),
später `rekindle-keys mac|pc|status`. Belegung: `/usr/share/rekindle/keyd/mac.conf` → `/etc/keyd/rekindle-mac.conf`.
