# rekindle-mac-keys

Mac-Tastenkürzel mit der Cmd-Taste über [keyd](https://github.com/rvaiya/keyd) (Debian-Paket, MIT).

| Mac | wird zu | Hinweis |
|---|---|---|
| ⌘C / ⌘V / ⌘X | Strg+Einfg / Umschalt+Einfg / Umschalt+Entf | klappt auch im Terminal; Strg+C bleibt dort „Abbrechen“ |
| ⌘Z, ⌘⇧Z | Strg+Z, Strg+Umschalt+Z | |
| ⌘A ⌘S ⌘F ⌘G ⌘T ⌘W ⌘N ⌘O ⌘P ⌘R ⌘L | Strg+… | |
| ⌘Q | Alt+F4 | |
| ⌘1 … ⌘9 | Strg+1 … Strg+9 | Files: ⌘1 Symbole, ⌘2 Liste, ⌘3 Spalten; im Browser Tab wählen |
| ⌘Leertaste | Suchfenster (Ulauncher) über `/usr/lib/rekindle/spotlight` | Cutefish erlaubt nur feste Systemaktionen als Kürzel; keyd ruft das Skript als root auf, es schickt `toggle-window` als angemeldete Person über deren Sitzungsbus |
| ⌘⌥Esc | Systemmonitor über `/usr/lib/rekindle/force-quit` → `busctl --user call org.cutefish.AppRuntime … launchApplication` | wie „Programme sofort beenden“ |
| ⌘Tab, ⌘⇧Tab | Alt+Tab (gehalten), Alt+Umschalt+Tab | Programmwechsel wie am Mac |
| ⌘← ⌘→ / ⌘↑ ⌘↓ | Pos1 / Ende, Strg+Pos1 / Strg+Ende | |
| ⌘⇧3 / ⌘⇧4 / ⌘⇧5 | Bildschirmfoto ganz / Bereich / Aufnahmeleiste über `/usr/lib/rekindle/screenshot` → `performAction` von `org.cutefish.Shortcuts1` | mit ⌃ zusätzlich in die Zwischenablage; die eingebauten Compositor-Kürzel kamen am MacBook nicht an |
| ⌘⌫ | Umschalt+Pos1 (Zeilenanfang markieren) | |
| ⌃⌘← ⌃⌘→ ⌃⌘↑ ⌃⌘F | unverändert an den Compositor | Fenster links/rechts andocken, maximieren, Vollbild; eigene Ebene `[control+meta]`, sonst griffe die ⌘-Ebene |

Alle anderen ⌘-Kombinationen gehen unverändert durch (Kürzel der Oberfläche).
Auswahl bei der Installation per debconf (`rekindle-mac-keys/mode`: `mac`/`pc`, vorbelegbar per Preseed),
später `rekindle-keys mac|pc|status`. Belegung: `/usr/share/rekindle/keyd/mac.conf` → `/etc/keyd/rekindle-mac.conf`.
