# cutefish-filemanager (Rekindle-Fassung)

Cutefish Files (BSD-3-Clause, github.com/cutefishos/filemanager) mit einem Rekindle-Patch für Aliasse,
wie man sie vom Mac kennt. Ein Alias ist hier ein symbolischer Link: Doppelklick öffnet das Original,
Löschen des Alias löscht nur den Link. Files und Schreibtisch zeigen ihn mit kleinem Pfeil an.

**Alias erstellen** (`rekindle-make-alias.patch`)

- Rechtsklick auf Dateien oder Ordner → **Alias erstellen** (auch im Menü **Datei**). Der Alias liegt neben dem
  Original und heißt „Name Alias“, die Endung bleibt („Bericht Alias.pdf“). Danach ist er ausgewählt und lässt
  sich gleich auf den Schreibtisch oder in einen anderen Ordner ziehen.
- In Ordnern, die sich nicht ändern lassen (z. B. `/mnt` mit eingebundenen Server-Freigaben), kommt der Alias
  direkt auf den Schreibtisch, mit einem Hinweis.
- **Mit ⌥⌘ oder Strg+Umschalt ziehen** legt am Ziel (Schreibtisch, Ordner, Ordner-Symbol) einen Alias an statt zu
  kopieren oder zu bewegen. Am sichersten: Tasten zuerst drücken, dann ziehen. Am Ziel trägt der Alias den Namen
  des Originals, im selben Ordner „Name Alias“; belegte Namen bekommen eine Nummer („Projekte 1“).
- Übersetzungen: Deutsch und Französisch im Patch, andere Sprachen zeigen Englisch („Make Alias“).

**Näher am Finder** (`rekindle-finder-look.patch`)

- Werkzeugleiste: rechts vor der Lupe zwei Knöpfe **Symbole / Liste** (der aktive ist hinterlegt) und ein
  **Sortieren**-Knopf (Pfeil nach unten) mit Name, Datum, Art, Größe. In schmalen Fenstern weichen sie dem Pfad.
- **⌘1** Symbole, **⌘2** Liste (PC-Tastatur: Strg+1/Strg+2), auch im Menü **Ansicht**.
- Seitenleiste: nach den Favoriten ein Abschnitt **Orte** wie im Finder: USB-Sticks und Telefone, „Computer“
  und interne Laufwerke, Server, ganz unten der **Papierkorb**.
- Nur Bedienkonzept, eigene Symbole aus dem Cutefish-Satz; keine neuen Texte.
- Farbige Fensterknöpfe kommen nicht aus Files, sondern aus Cutefish selbst (Einstellungen › Erscheinungsbild ›
  Farbige Fenstertasten); `rekindle-desktop` ab 0.12 schaltet sie für neue Konten ein.

**Tags** (`rekindle-tags.patch`)

- Sieben Farb-Tags wie im Finder: Rot, Orange, Gelb, Grün, Blau, Violett, Grau.
- Vergeben: Rechtsklick → **Tags** → Farbe (Haken = alle ausgewählten Dateien haben sie, nochmal klicken nimmt
  sie weg), oder der **Tag-Knopf** in der Werkzeugleiste (Etikett-Symbol zwischen Sortieren und Lupe; in schmalen
  Fenstern verschwindet er zuerst). **Alle Tags entfernen** im selben Menü.
- Anzeige: farbige Punkte hinter dem Namen in der Liste, vor dem Namen in der Symbolansicht und auf dem Schreibtisch.
- Seitenleiste: Abschnitt **Tags** unter „Orte“. Ein Klick listet alle Dateien mit diesem Tag im Benutzerordner
  (wie Suchergebnisse, versteckte Ordner ausgenommen; „Im Ordner zeigen“ führt zum Original). Dateien auf einen
  Tag in der Seitenleiste ziehen vergibt ihn.
- Gespeichert als erweitertes Attribut `user.xdg.tags`, kommagetrennt, wie bei KDE/Dolphin. Andere Tags im
  Attribut bleiben erhalten, Farbnamen werden englisch geschrieben (`Red`, `Blue` …), gelesen auch deutsch/
  französisch und klein geschrieben. Prüfen im Terminal: `getfattr -n user.xdg.tags Datei` (Paket `attr`).
- Grenzen: Das Attribut reist nur mit, wo das Dateisystem es kann (ext4, btrfs, xfs ja; FAT/exFAT-USB-Sticks,
  viele SMB-Freigaben und die Nextcloud-Synchronisierung nein, dort gehen Tags beim Kopieren verloren). macOS-
  Finder-Tags von HFS+/APFS werden nicht gelesen. Ein Alias zeigt die Tags seines Originals.

**Zuletzt benutzt** (`rekindle-recents.patch`)

- Erste Zeile der Seitenleiste, fest über den Favoriten (nicht verschieb- oder entfernbar).
- Zeigt die zuletzt geöffneten Dateien aus `~/.local/share/recently-used.xbel` (das schreiben GTK- und Qt-Programme
  wie LibreOffice, Firefox, GIMP; ab jetzt auch Files selbst, wenn es eine Datei öffnet) und alle in den letzten
  30 Tagen geänderten Dateien im Benutzerordner (nur oberste Ebene) und in Schreibtisch, Dokumente, Downloads,
  Bilder, Musik, Videos (bis 4 Ordner tief). Versteckte Dateien nicht, höchstens 300, zuletzt benutzte zuerst.
- Verhält sich wie Suchergebnisse: „Im Ordner zeigen“, keine neuen Ordner hier. Die Reihenfolge bleibt die
  Benutzungsreihenfolge; das Sortieren-Menü wirkt in dieser Ansicht nicht.
- Grenze: Programme, die nichts in die Datei schreiben (viele Cutefish-Apps, wenn sie nicht über Files geöffnet
  wurden), tauchen nur auf, wenn die Datei geändert wurde.

**Teilen und Mehr** (`rekindle-share-more.patch`)

- Werkzeugleiste, rechts neben dem Tag-Knopf: **Teilen** (Kästchen mit Pfeil) und **Mehr** (… im Kreis).
- Teilen: **E-Mail** öffnet das Mailprogramm mit den ausgewählten Dateien als Anhang (`xdg-email`, z. B.
  Thunderbird; nur Dateien, keine Ordner), **Bluetooth** (nur wenn `blueman-sendto` oder `bluetooth-sendto`
  installiert ist), **Pfad kopieren** (mehrere Dateien: ein Pfad pro Zeile). Dasselbe als **Teilen** im Kontextmenü.
- Mehr (…): dasselbe Menü wie ein Rechtsklick, für die Auswahl oder, ohne Auswahl, für den Ordner.
- In schmalen Fenstern verschwindet zuerst der Tag-Knopf, dann Teilen/Mehr.

**Gruppieren** (`rekindle-groups.patch`)

- Sortieren-Knopf (Pfeil) bzw. Ansicht › Sortieren, unten: **Keine Gruppen**, **Nach Art gruppieren**,
  **Nach Datum gruppieren**. Gilt für alle Ordner (wird gespeichert), nicht für den Schreibtisch.
- Art: Ordner, Anwendungen, Dokumente, Bilder, Musik, Filme, Archive, Andere. Datum (letzte Änderung): Heute,
  Gestern, Letzte 7 Tage, Letzte 30 Tage, Früher in diesem Jahr, Älter.
- In jeder Gruppe gilt die gewählte Sortierung (Name, Datum, …). Fette Gruppentitel in Liste und Symbolansicht,
  in der Symbolansicht beginnt jede Gruppe in einer neuen Zeile.
- Ausnahmen: Ordner mit eigener Anordnung aus einer `.DS_Store` (Symbolansicht) und „Zuletzt benutzt“.

<<<<<<< HEAD
**Vorschau mit der Leertaste** (`rekindle-quicklook.patch`)

- Cutefish Files hat schon eine Vorschau wie Quick Look: Datei auswählen, **Leertaste** (auch auf dem Schreibtisch).
  Bilder, Text- und Quelltextdateien, Schriften und Ordner (Größe, Anzahl) gab es schon, ebenso ← → zum Blättern
  durch mehrere ausgewählte Dateien, **Öffnen mit …** oben rechts und Leertaste/Esc zum Schließen.
- Neu: **PDF** zeigt alle Seiten untereinander zum Scrollen (Technik aus Cutefish Vorschau, Text markier- und
  kopierbar, Links klickbar), Bild ↑/Bild ↓ blättert, Strg+Plus/Minus/0 zoomt. Mit Passwort geschützte PDFs
  sagen das.
- Neu: **Filme und Musik** spielen sofort in der Vorschau (libmpv, wie im Cutefish-Videoplayer). Unten eine Leiste
  mit Abspielen/Pause, Zeit und Schieberegler zum Springen; Klick ins Bild oder Eingabetaste pausiert. Beim Film
  verschwindet die Leiste nach 2,5 s ohne Mausbewegung, das Fenster passt sich dem Bildformat an. Musik zeigt das
  eingebettete Cover, sonst das Symbol. Schließen (Leertaste/Esc) oder Weiterblättern hält sofort an.
- Grenzen: Bild wird per Software gezeichnet (ruhig, aber auf alten Macs bei 4K-Filmen ruckelig; dann
  **Öffnen mit …**). Ohne `libmpv2` zeigt die Vorschau einen Hinweis statt abzuspielen. Office-Dateien (Word, Excel,
  Pages) zeigen weiter nur die Karte mit Symbol und Größe.
=======
**Schreibtisch auf allen Bildschirmen** (`rekindle-desktop-screens.patch`)

- Jeder angeschlossene Bildschirm hat seinen eigenen Schreibtisch mit Symbolen, wie am Mac. Alle zeigen den Ordner
  `~/Schreibtisch` (`~/Desktop`), jede Datei aber nur auf einem Bildschirm.
- Neue Ordner, Einfügen, Ablegen aus Files und Aliasse landen auf dem Bildschirm, auf dem man es gemacht hat.
  Dateien, die sonst entstehen (Downloads, Bildschirmfotos), und alles von vorher kommen auf den Hauptbildschirm,
  also den mit der Menüleiste (Einstellungen › Bildschirme).
- Symbole lassen sich von einem Bildschirm auf einen anderen ziehen; die Datei bleibt im Ordner, sie zeigt sich nur
  woanders. Gemerkt wird das pro Dateiname in den Files-Einstellungen (Schlüssel `Desktop/screens`).
- Wird ein Bildschirm abgesteckt, erscheinen seine Symbole auf dem Hauptbildschirm und gehen zurück, wenn er wieder da ist.
- Fehler behoben: Files fragte den Bildschirmdienst unter einem falschen D-Bus-Namen (`org.cutefish.DisplayConfig1`
  statt `org.cutefish.DisplayConfig`) und nahm darum den ersten angeschlossenen statt des Hauptbildschirms.
- Grenze: Die Menüleiste zeigt Ablage/Bearbeiten des Schreibtischs, auf dem Files beim Anmelden zuerst war;
  „Neuer Ordner“ dort legt ihn auf diesen Bildschirm. Wer den Hauptbildschirm wechselt, meldet sich einmal neu an.
>>>>>>> origin/main

Wie das Ziehen die Tasten erfährt: Sind sie beim Start des Ziehens gedrückt, sieht Files sie selbst und markiert
den Zug (Typ `application/x-rekindle-alias`). Während des Ziehens bekommt nur der Compositor die Tasten mit; ab
`cutefish-compositor` +rekindle9 (`rekindle-drag-alias.patch`) meldet er sie als Wayland-Aktion „ask“, und Files
legt dafür Aliasse an. Fehlersuche: `journalctl --user -f | grep rekindle-alias` zeigt beim Ziehen, welche Tasten
Files gesehen hat (`keys=`: 1 Strg, 2 Umschalt, 4 ⌥, 8 ⌘) und was beim Ablegen ankam (`action=4` heißt „ask“).

Bekannte Grenzen: Der Alias zeigt auf den Pfad des Originals. Wird das Original verschoben oder umbenannt,
ist der Alias kaputt (anders als am Mac). Rückgängig (⌘Z) nimmt das Anlegen eines Alias nicht zurück, den
Alias einfach in den Papierkorb legen. Ein Alias auf eine Server-Freigabe funktioniert nur, solange sie
eingebunden ist. Nicht im Papierkorb oder in Suchergebnissen.

Bauen wie `cutefish-compositor`: `build.sh <ordner-mit-.dsc>` im Build-chroot mit dem Quellpaket des eingefrorenen
Stands (`1.0~git20261207120608.4f5554f`, per `tools/cutefish-source-from-git.sh`). apt-Pin
(`/etc/apt/preferences.d/rekindle-cutefish-filemanager.pref`) gegen die Cutefish-Fassung. Bei einem neuen
Cutefish-Stand muss der Patch eventuell angepasst werden (`quilt push` bricht sonst ab).

## Auf einem laufenden Rekindle-Mac bauen und installieren

Ohne ISO, direkt aus dem Repo (das Quellpaket kommt per `tools/cutefish-source-from-git.sh` aus Git):

```bash
sudo apt install -y git xz-utils dpkg-dev devscripts equivs build-essential
cd ~/rekindle-os && git fetch origin && git checkout main && git pull
tools/cutefish-source-from-git.sh cutefish-filemanager ~/rekindle-build/src-filemanager
tools/cutefish-source-from-git.sh cutefish-compositor  ~/rekindle-build/src-compositor
sudo bash packages/cutefish-filemanager/build.sh ~/rekindle-build/src-filemanager ~/rekindle-build/filemanager
sudo bash packages/cutefish-compositor/build.sh  ~/rekindle-build/src-compositor  ~/rekindle-build/compositor
sudo apt install -y ~/rekindle-build/filemanager/cutefish-filemanager_*rekindle7_amd64.deb \
                    ~/rekindle-build/compositor/cutefish-compositor_*rekindle9_amd64.deb
```

Danach ab- und wieder anmelden. Zurück zur alten Fassung: die vorherigen Rekindle-Pakete neu installieren.

## Test auf dem Mac

1. `cutefish-compositor` (+rekindle9) und `cutefish-filemanager` (+rekindle7) installieren, ab- und wieder anmelden.
2. In Files einen Ordner rechtsklicken → **Alias erstellen** → „Ordner Alias“ erscheint, ausgewählt, mit Pfeil.
3. Den Alias auf den Schreibtisch ziehen (normal = bewegen), doppelklicken → das Original öffnet sich.
4. ⌥⌘ drücken und halten, dann eine Datei aus Files auf den Schreibtisch ziehen → Alias mit gleichem Namen, Original bleibt.
5. Dasselbe innerhalb eines Ordners → „Name Alias“. Und auf ein Ordner-Symbol → Alias im Ordner.
6. Alias löschen → Original ist noch da.
7. In `/mnt` einen Server-Ordner → **Alias erstellen** → Alias liegt auf dem Schreibtisch.
8. Dasselbe wie 4 mit Strg+Umschalt, und einmal die Tasten erst während des Ziehens drücken.
9. Werkzeugleiste: Symbole/Liste umschalten (Knöpfe und ⌘1/⌘2), der aktive Knopf ist hinterlegt.
10. Sortieren-Knopf → Menü, z. B. „Größe“ wählen → Liste sortiert sich um, Haken sitzt.
11. Fenster schmal ziehen → die beiden Knopfgruppen verschwinden, der Pfad bleibt lesbar.
12. Seitenleiste: Favoriten, dann „Orte“ mit Computer, ggf. Stick/Server, Papierkorb ganz unten.
13. Datei rechtsklicken → **Tags** → Rot: roter Punkt erscheint hinter dem Namen (Liste) bzw. davor (Symbole).
14. Mehrere Dateien auswählen, Tag-Knopf → Blau: alle bekommen Blau; Menü erneut öffnen → Haken bei Blau.
15. Seitenleiste → Tags → Rot: die Datei aus 13 erscheint, auch wenn sie in einem Unterordner liegt.
16. Eine Datei auf „Grün“ in der Seitenleiste ziehen → grüner Punkt.
17. **Alle Tags entfernen** → Punkte weg; in der Tag-Ansicht verschwindet die Datei.
18. `getfattr -n user.xdg.tags Datei` zeigt z. B. `user.xdg.tags="Red,Blue"`.
19. Seitenleiste ganz oben → **Zuletzt benutzt**: kürzlich geänderte Dateien, die neueste oben.
20. In Files eine ältere Datei doppelklicken, dann wieder **Zuletzt benutzt** → sie steht jetzt ganz oben.
21. Versuch, „Zuletzt benutzt“ in der Seitenleiste zu verschieben oder per Rechtsklick zu entfernen → geht nicht.
22. Datei auswählen → Teilen-Knopf → **E-Mail**: Mailprogramm öffnet sich mit Anhang.
23. Zwei Dateien → Teilen → **Pfade kopieren**, im Terminal einfügen: zwei Zeilen.
24. Ohne Auswahl → Mehr (…): Ordner-Menü (Neuer Ordner …); mit Auswahl: Menü der Datei.
25. Sortieren-Knopf → **Nach Art gruppieren**: Abschnitte „Ordner“, „Dokumente“, „Bilder“ … in Liste und Symbolen.
26. **Nach Datum gruppieren** in Downloads: „Heute“, „Gestern“ … ; Sortieren nach Name ändert nur die Reihenfolge innerhalb.
27. Pfeiltasten und Rahmen-Auswahl in der gruppierten Symbolansicht; **Keine Gruppen** stellt alles zurück.
28. Spalten-Knopf (drei Striche) oder ⌘3 in `~/Documents/…/Unterordner` → links Benutzerordner, Dokumente …, rechts der aktuelle Ordner.
29. Einen Ordner anklicken → sein Inhalt erscheint als neue Spalte rechts; Pfeil rechts öffnet ihn, Pfeil links geht zurück.
30. In einer linken Spalte einen anderen Ordner anklicken → die Spalten rechts davon wechseln; Fenster schmal ziehen → links fallen Spalten weg.
31. In der Spaltenansicht ein Foto anklicken → rechts erscheint ein großes Vorschaubild mit Name, Art und Größe; bei anderen Dateien das große Symbol.
32. Ein PDF auswählen, Leertaste → Seiten erscheinen, scrollen geht; Bild ↓ springt eine Seite weiter; Strg+Plus zoomt.
33. Text im PDF markieren, Strg+C, in ein Textfeld einfügen → der Text ist da.
34. Einen Film (z. B. .mp4) auswählen, Leertaste → er spielt mit Ton; Klick ins Bild pausiert, Schieberegler springt.
35. Maus still halten → die Leiste verschwindet nach kurzer Zeit, Maus bewegen → sie kommt wieder.
36. Eine MP3 mit Cover, Leertaste → Cover und Leiste, Musik läuft; Leertaste → Fenster zu, Musik sofort aus.
37. Mehrere Dateien (Foto, PDF, Film) auswählen, Leertaste, mit → blättern → jede Art erscheint, der Film davor verstummt.
38. Auf dem Schreibtisch eine Datei auswählen, Leertaste → dieselbe Vorschau.
