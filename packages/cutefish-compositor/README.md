# cutefish-compositor (Rekindle-Fassung)

Cutefish Compositor (BSD-3-Clause, github.com/cutefishos/cutefish-compositor) mit Rekindle-Patches:

**Vorschaubild nach Bildschirmfotos** (`rekindle-screenshot-thumbnail.patch`), wie am Mac:
nach ⌘⇧3 / ⌘⇧4 erscheint unten rechts ein kleines Vorschaubild des gespeicherten Bildes.

- Ziehen legt die Datei in einem anderen Fenster ab (Chat, Mail, Ordner): `text/uri-list` mit `file://`-Pfad.
- Ein Klick öffnet das Bild (`xdg-open`).
- Ohne Zutun verschwindet es nach 15 s (einstellbar: `PreviewSeconds=` im Abschnitt `[Screenshot]` von
  `~/.config/cutefish/shell.conf`, 1–600). Solange die Maus darauf liegt, bleibt es; danach noch 5 s.
  Gespeichert ist das Bild ohnehin.
- Es ersetzt die Benachrichtigung „Bildschirmfoto gespeichert“. Ein neues Bildschirmfoto blendet es vorher aus,
  damit es nicht mit aufgenommen wird.

Neu: `src/shell/screenshot/capture_thumbnail.{h,cpp}`; angebunden in `screen_capture.{h,cpp}`.

**Launchpad-Ordner im Dock** (`rekindle-dock-folders.patch`):

- Im Launchpad per Rechtsklick auf einen Ordner „Ins Dock legen“, oder den Ordner aufs Dock ziehen.
- Im Dock zeigt er die Symbole seiner Apps (bis zu neun) auf einer Fläche, wie im Launchpad.
- Klick: Liste der Apps zum Starten (wie ein Stapel in Listenansicht am Mac); Rechtsklick zusätzlich „Aus dem Dock entfernen“.
- Laufende Apps aus dem Ordner bekommen wie gewohnt ein eigenes Symbol mit Punkt.
- Inhalt und Name pflegt das Launchpad; wird der Ordner dort aufgelöst, verschwindet er auch aus dem Dock.
- Gespeichert als `folder:<n>` in `Dock/Pinned` (services.conf).

Das Paket bringt `/etc/apt/preferences.d/rekindle-cutefish-compositor.pref` mit, damit Cutefish-Fassungen
diese nicht überschreiben. Bauen im Build-chroot: `bash build.sh <ordner-mit-dsc>` (Quellpaket des
eingefrorenen Stands, siehe `packages/cutefish-freeze`).
