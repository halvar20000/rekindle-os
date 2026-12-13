# cutefish-filemanager (Rekindle-Fassung)

Cutefish Files (BSD-3-Clause, github.com/cutefishos/filemanager) mit einem Rekindle-Patch für Aliasse,
wie man sie vom Mac kennt. Ein Alias ist hier ein symbolischer Link: Doppelklick öffnet das Original,
Löschen des Alias löscht nur den Link. Files und Schreibtisch zeigen ihn mit kleinem Pfeil an.

**Alias erstellen** (`rekindle-make-alias.patch`)

- Rechtsklick auf Dateien oder Ordner → **Alias erstellen** (auch im Menü **Datei**). Der Alias liegt neben dem
  Original und heißt „Name Alias“, die Endung bleibt („Bericht Alias.pdf“). Danach ist er ausgewählt und lässt
  sich gleich auf den Schreibtisch oder in einen anderen Ordner ziehen.
- **Mit ⌥⌘ ziehen** legt am Ziel (Schreibtisch, Ordner, Ordner-Symbol) einen Alias an statt zu kopieren oder zu
  bewegen. Die Tasten dürfen vor oder während des Ziehens gedrückt werden. Am Ziel trägt der Alias den Namen
  des Originals, im selben Ordner „Name Alias“; belegte Namen bekommen eine Nummer („Projekte 1“).
  Mit PC-Tastenbelegung: Strg+Umschalt.
- Übersetzungen: Deutsch und Französisch im Patch, andere Sprachen zeigen Englisch („Make Alias“).

Das Ziehen braucht den passenden Compositor (`cutefish-compositor` ab `+rekindle8`,
`rekindle-drag-alias.patch`): Während des Ziehens bekommt nur der Compositor die Tasten mit. Er meldet ⌥⌘
als Wayland-Aktion „ask“, und Files legt dafür Aliasse an. Ohne den neuen Compositor bleibt ⌥⌘-Ziehen ein Kopieren.

Bekannte Grenzen: Der Alias zeigt auf den Pfad des Originals. Wird das Original verschoben oder umbenannt,
ist der Alias kaputt (anders als am Mac). Rückgängig (⌘Z) nimmt das Anlegen eines Alias nicht zurück, den
Alias einfach in den Papierkorb legen. Nur lokale Dateien, nicht auf Servern, im Papierkorb oder in Suchergebnissen.

Bauen wie `cutefish-compositor`: `build.sh <ordner-mit-.dsc>` im Build-chroot mit dem Quellpaket des eingefrorenen
Stands (`1.0~git20261207120608.4f5554f`). apt-Pin (`/etc/apt/preferences.d/rekindle-cutefish-filemanager.pref`)
gegen die Cutefish-Fassung. Bei einem neuen Cutefish-Stand muss der Patch eventuell angepasst werden
(`quilt push` bricht sonst ab).

## Auf einem laufenden Rekindle-Mac bauen und installieren

Ohne ISO, direkt aus dem Repo (das Quellpaket kommt per `tools/cutefish-source-from-git.sh` aus Git):

```bash
sudo apt install -y git xz-utils dpkg-dev devscripts equivs build-essential
cd ~/rekindle-os && git fetch origin && git checkout rekindle-files-alias && git pull
tools/cutefish-source-from-git.sh cutefish-filemanager ~/rekindle-build/src-filemanager
tools/cutefish-source-from-git.sh cutefish-compositor  ~/rekindle-build/src-compositor
sudo bash packages/cutefish-filemanager/build.sh ~/rekindle-build/src-filemanager ~/rekindle-build/filemanager
sudo bash packages/cutefish-compositor/build.sh  ~/rekindle-build/src-compositor  ~/rekindle-build/compositor
sudo apt install -y ~/rekindle-build/filemanager/cutefish-filemanager_*rekindle1_amd64.deb \
                    ~/rekindle-build/compositor/cutefish-compositor_*rekindle8_amd64.deb
```

Danach ab- und wieder anmelden. Zurück zur alten Fassung: die vorherigen Rekindle-Pakete neu installieren.

## Test auf dem Mac

1. `cutefish-compositor` (+rekindle8) und `cutefish-filemanager` (+rekindle1) installieren, ab- und wieder anmelden.
2. In Files einen Ordner rechtsklicken → **Alias erstellen** → „Ordner Alias“ erscheint, ausgewählt, mit Pfeil.
3. Den Alias auf den Schreibtisch ziehen (normal = bewegen), doppelklicken → das Original öffnet sich.
4. Eine Datei mit gedrückter ⌥⌘ aus Files auf den Schreibtisch ziehen → Alias mit gleichem Namen, Original bleibt.
5. Dasselbe innerhalb eines Ordners → „Name Alias“. Und auf ein Ordner-Symbol → Alias im Ordner.
6. Alias löschen → Original ist noch da.
