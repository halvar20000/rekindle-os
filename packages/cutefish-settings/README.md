# cutefish-settings (Rekindle-Fassung)

Cutefish Settings (BSD-3-Clause, github.com/cutefishos/settings) mit einem kleinen Patch: Die About-Seite zeigt
statt des fest eingebauten „Cutefish“ den Namen aus `/etc/os-release` (`NAME`, also „Rekindle OS“) in Rekindle-Orange
und darunter „Rekindle OS 0.2 · based on Cutefish“. Auf einem echten Cutefish-System (`ID=cutefish`) bleibt alles wie im Original.

Das Paket bringt `/etc/apt/preferences.d/rekindle-cutefish-settings.pref` mit, damit die tägliche Cutefish-Nightly
diese Fassung nicht überschreibt. Für neue Cutefish-Stände `build.sh` im Build-chroot erneut ausführen.

## Bildschirme anordnen wie am Mac (`rekindle-display-arrange.patch`, ab +rekindle2)

Bei mehreren Bildschirmen zeigt die Seite **Display** oben alle Bildschirme als kleine Bilder mit dem Hintergrundbild,
so wie sie nebeneinander stehen:

- **Klicken** wählt den Bildschirm; die Einstellungen darunter (Auflösung, Skalierung, Drehung …) gelten für ihn.
  Die Reiter und die X/Y-Felder gibt es nicht mehr. Abgeschaltete Bildschirme stehen abgedunkelt unten links.
- **Ziehen** verschiebt einen Bildschirm; beim Loslassen dockt er an der nächsten Kante eines anderen an
  (Oberkanten, Unterkanten und Mitten rasten ein). Eine blaue Fläche zeigt vorher, wo er landet.
- Der **weiße Balken** oben auf dem Hauptbildschirm ist die Menüleiste: auf einen anderen Bildschirm ziehen macht
  diesen zum Hauptbildschirm (Menüleiste und Dock wandern mit).
- **⌥ (Alt) gedrückt halten** und einen Bildschirm auf einen anderen ziehen spiegelt ihn (als Stapel gezeichnet).
  ⌥-Ziehen eines Stapels nimmt den obersten Bildschirm wieder heraus und legt ihn dort ab, wo er losgelassen wird.

Jede Änderung gilt sofort, wie bisher. Am Compositor ändert sich nichts: die Bilder nutzen `OutputModel`
aus cutefish-framework (Position, `setPrimary`, `setReplicationSourceIndex`), der Compositor rechnet die Lage
ohnehin auf Kanten um. Übersetzungen (de, fr) hängt `build.sh` an die po-Dateien an.

### Auf einem laufenden Rekindle-Rechner bauen und installieren

```bash
sudo apt install -y git xz-utils dpkg-dev devscripts equivs build-essential
cd ~/rekindle-os && git fetch origin && git checkout claude/project-thread-h7zf2m && git pull
VER=1.0~git20261206163027.faf9f87-1+ci20261208060012 tools/cutefish-source-from-git.sh cutefish-settings ~/rekindle-build/src-settings
sudo bash packages/cutefish-settings/build.sh ~/rekindle-build/src-settings ~/rekindle-build/settings
sudo apt install -y --allow-downgrades ~/rekindle-build/settings/cutefish-settings_*rekindle2_amd64.deb
```

Danach Einstellungen schließen und neu öffnen (kein Abmelden nötig). Die Anordnung erscheint nur, wenn mindestens
zwei Bildschirme angeschlossen sind.

## Mit drei Fingern ziehen (`rekindle-three-finger-drag.patch`, ab +rekindle3)

Die Seite **Touchpad** hat den Schalter **Mit drei Fingern ziehen** (nach „Tippen und ziehen“). Er schaltet im
Compositor (cutefish-compositor ab +rekindle11) das Drei-Finger-Ziehen von libinput ein: Fenster verschieben und Text
markieren mit drei Fingern, wie am Mac. Ist er an, erklärt ein Hinweis darunter, dass Schreibtische wechseln und die
Fensterübersicht dann mit vier Fingern gehen. Der Schalter erscheint nur, wenn das Trackpad es kann
(`threeFingerDragAvailable`). Übersetzungen (de, fr) hängt `build.sh` an die po-Dateien an.

## Tastaturbeleuchtung (`rekindle-kbd-backlight.patch`, ab +rekindle4)

Die Seite **Tastatur** hat unter **Beleuchtung** den Regler **Tastaturbeleuchtung** (0–100 %, links aus). Er gilt für
die erste LED `/sys/class/leds/*kbd_backlight` (Apple Silicon `kbd_backlight`, T2 `:white:kbd_backlight`, ältere Macs
`smc::kbd_backlight`) und setzt sie über logind (`org.freedesktop.login1.Session.SetBrightness "leds"`), was für die
angemeldete Sitzung ohne root geht. Ohne solche LED erscheint der Abschnitt nicht. Die Helligkeitstasten
(rekindle-kbd-illum auf T2) und der Regler stören sich nicht; der Regler liest den Wert beim Öffnen der Seite.
Übersetzungen (de, fr) hängt `build.sh` an die po-Dateien an.
