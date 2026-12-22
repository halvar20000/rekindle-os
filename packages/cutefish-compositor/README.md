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
- Gespeichert als `folder:<n>` in `Dock/Pinned` (shell.conf).
- Angeheftete Apps, die (noch) nicht installiert sind, bleiben an ihrer Stelle in `Dock/Pinned` gespeichert und
  erscheinen, sobald die App installiert ist (z. B. nach der Profil-Übernahme mit Rekindle Connect). Vorher
  verschwanden sie, und die Oberfläche speicherte das Dock ohne sie. Dasselbe gilt für Launchpad-Ordner,
  deren Apps noch fehlen: Ordner und Dock-Eintrag warten auf die Apps, statt sich aufzulösen.
- Auf das D-Bus-Signal `org.rekindle.Connect.ProfileApplied` (Pfad `/org/rekindle/Connect`) laden Dock und Launchpad
  ihren Stand neu aus `shell.conf`: Rekindle Connect übernimmt so Änderungen anderer Macs ohne Abmelden.

**AirPlay im Ton-Menü und im Kontrollzentrum** (`rekindle-airplay-controls.patch`):

- Läuft `rekindle-airplay`, listet das Ton-Menü der Menüleiste unter „Output“ die AirPlay-Geräte einzeln
  (HomePods, Apple TV); ein Klick wählt sie an oder ab, mehrere gehen gleichzeitig. Die Ausgabe „AirPlay“, über
  die ihr Ton läuft, wird dann nicht mehr angezeigt.
- Wer die Lautsprecher des Macs wählt, beendet AirPlay (wie am Mac).
- Im Kontrollzentrum steht am Ende des Lautstärkereglers ein AirPlay-Symbol; es öffnet dieselbe Liste.
- Daten über D-Bus `org.rekindle.AirPlay` (`Devices` → `a(ssb)`, `SetSelected`, Signal `Changed`), angeboten von
  `rekindle-airplay-menu`.

**Alias beim Ziehen** (`rekindle-drag-alias.patch`, ab `+rekindle9`):

- Mit ⌥⌘ oder Strg+Umschalt gedrückt ziehen wählt die Wayland-Aktion „ask“. Während des Ziehens sieht
  nur der Compositor die Tasten, deshalb entscheidet er. Rekindles Files (`cutefish-filemanager` ab +rekindle2)
  legt dafür einen Alias an, siehe `packages/cutefish-filemanager`.
- Programme, die „ask“ nicht annehmen, bekommen wie bisher ihre bevorzugte Aktion (meist Kopieren).

**Fenster andocken wie am Mac** (`rekindle-window-tiling.patch`, ab `+rekindle10`):

Cutefish kann schon: Fenster an die linke/rechte Kante ziehen = halber Bildschirm; an die obere Kante ziehen und
kurz warten = maximieren; ⌃⌘← / ⌃⌘→ / ⌃⌘↑. Rekindle ergänzt:

- Fenster in eine Ecke ziehen (Seitenkante nahe oben/unten, oder obere Kante nahe links/rechts) = Viertel,
  mit derselben blauen Vorschau. Ein angedocktes Fenster wieder wegziehen gibt ihm seine alte Größe zurück.
- Tastenkürzel wie die Mac-App Rectangle: ⌃⌥← / ⌃⌥→ linke/rechte Hälfte, ⌃⌥↑ / ⌃⌥↓ obere/untere Hälfte,
  ⌃⌥↩ maximieren. Dieselbe Taste noch einmal = alte Größe. Viertel gibt es nur durch Ziehen in eine Ecke
  (die Buchstaben-Kürzel ⌃⌥U/I/J/K wurden nach dem Test wieder entfernt).
- Aktionen `window-snap-top-half`, `-bottom-half`, `-top-left`, `-top-right`, `-bottom-left`, `-bottom-right`
  (über `org.cutefish.Shortcuts1` änderbar; die Einstellungen-App listet nur die Cutefish-eigenen Aktionen).
- Damit ⌃⌘←/→/↑ überhaupt ankommen, braucht es `rekindle-mac-keys` ab 0.7 (eigene keyd-Ebene `[control+meta]`).

**Mit drei Fingern ziehen** (`rekindle-three-finger-drag.patch`, ab `+rekindle11`), wie am Mac
(dort: Bedienungshilfen › Zeigersteuerung › Trackpad-Optionen › Ziehstil „Mit drei Fingern ziehen“):

- Drei Finger auf dem Trackpad wirken wie gedrückte Taste plus Bewegen: Fenster an der Titelleiste verschieben,
  Text markieren, Dateien ziehen. Kurz alle Finger abheben und neu aufsetzen setzt das Ziehen fort; nach einer
  kurzen Pause lässt es los.
- Umgesetzt von libinput selbst (ab 1.28, Debian 13 hat 1.28.1): `libinput_device_config_3fg_drag_set_enabled`.
  Ohne libinput 1.28 baut der Patch trotzdem, der Schalter bleibt dann unsichtbar.
- Ist es an, schickt libinput keine Drei-Finger-Wischgesten mehr. Schreibtische wechseln und die Fensterübersicht
  gehen deshalb jetzt auch mit **vier** Fingern (wie am Mac, wenn Drei-Finger-Ziehen an ist). Ist es aus, gehen
  drei und vier Finger.
- Standard: aus (wie am Mac). Schalter in Einstellungen › Touchpad („Mit drei Fingern ziehen“, cutefish-settings
  ab +rekindle3), gespeichert als `Touchpad/threeFingerDrag` in der Compositor-Einstellungsdatei. D-Bus
  `org.cutefish.Touchpad1`: Eigenschaften `threeFingerDrag`, `threeFingerDragAvailable`, Methode `setThreeFingerDrag`.

**Entsperren mit Handy oder Uhr** (`rekindle-nearby-unlock.patch`, ab `+rekindle14`, gehört zu `rekindle-unlock`)

- Der Sperrbildschirm prüft parallel zum Passwort den Dienst `cutefish-auth-fingerprint`. Rekindle bietet diesen
  Weg auch ohne Fingerabdruckleser an, solange `~/.config/rekindle/unlock-nearby` existiert (legt
  `rekindle-unlockd` an, wenn ein gekoppeltes Handy entsperren darf). Text dann „Handy, Uhr oder Passwort“.
- `/etc/pam.d/cutefish-auth-fingerprint` fragt zuerst `pam_exec /usr/lib/rekindle/unlock/pam-helper`, danach wie
  bisher `pam_fprintd`. Fehlt der Helfer oder antwortet kein Handy, kommt der Leser bzw. das Passwort.

Das Paket bringt `/etc/apt/preferences.d/rekindle-cutefish-compositor.pref` mit, damit Cutefish-Fassungen
diese nicht überschreiben. Bauen im Build-chroot: `bash build.sh <ordner-mit-dsc>` (Quellpaket des
eingefrorenen Stands, siehe `packages/cutefish-freeze`).
