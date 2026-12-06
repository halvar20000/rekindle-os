# Testplan: Cutefish vs. KDE Plasma auf alten Intel-Macs

Ziel: entscheiden, auf welcher Basis die macOS-artige Distribution für alte Intel-Macs entsteht.
Getestet wird **live vom USB-Stick**, auf den Macs wird nichts verändert.

## 1. Vorbereitung (einmalig)

**USB-Stick (mind. 8 GB) mit [Ventoy](https://www.ventoy.net)** einrichten. Dann liegen beide Systeme
auf einem Stick, und beim Booten wählst du aus.

ISOs auf den Stick kopieren:

| System | Download | Größe |
|---|---|---|
| Cutefish 1.0 Nightly | `https://download.cutefish.org/iso/nightly/` → Dateiname steht in `LATEST-amd64` | 1,6 GB |
| Fedora 45 KDE Live | `https://download.fedoraproject.org/pub/fedora/linux/releases/45/KDE/x86_64/iso/Fedora-KDE-Desktop-Live-45-1.4.x86_64.iso` | ~2,7 GB |

Zusätzlich **`mac-hw-check.sh`** auf den Stick kopieren (auf die große Ventoy-Partition).

> Cutefish ist eine *Nightly*-Version, also tagesaktuell und nicht final. Fehler dort sind normal und
> gehören zum Test.

## 2. Booten

1. Mac ausschalten, USB-Stick einstecken.
2. Einschalten und sofort **⌥ (Option/Alt)** gedrückt halten, bis die Bootauswahl erscheint.
3. Das gelbe Symbol **„EFI Boot“** wählen → im Ventoy-Menü Cutefish bzw. Fedora wählen.

Gerätespezifisch:

| Gerät | Hinweis |
|---|---|
| MacBook Pro 15" 2015 (11,5) | Startet live auf der AMD-Grafik (die Intel-Grafik wird ohne Trick ausgeblendet). Akku und Lüfter dürfen auffallen. |
| MacBook Pro 13" 2016 (13,2) | **Touch Bar bleibt dunkel, es gibt kein Esc und keine F-Tasten.** Ton wahrscheinlich stumm. Das ist zu erwarten und genau, was wir später lösen. Tastatur und Trackpad sollten gehen. |
| Mac Pro 5,1 | USB-Stick an einen hinteren USB-Port. Externe Tastatur mit ⌥ (bei PC-Tastaturen: Alt). |
| iMac 27" 5K | Erster Start kann dauern. Achte darauf, ob die volle 5K-Auflösung und die Skalierung (200 %) stimmen. |

## 3. Hardware automatisch prüfen (pro Gerät und System, ca. 1 Minute)

Im Live-System ein Terminal öffnen:

```bash
# Skript vom Stick ins Home-Verzeichnis holen (Ventoy-Partition im Dateimanager öffnen,
# falls sie nicht automatisch eingebunden ist)
cp /run/media/*/Ventoy/mac-hw-check.sh ~ 2>/dev/null || cp /media/*/Ventoy/mac-hw-check.sh ~
cd ~ && bash mac-hw-check.sh
```

Der Bericht (`mac-hw-check-<Modell>-<System>-<Datum>.md`) liegt danach im Home-Verzeichnis.
Das Live-System vergisst ihn beim Ausschalten, also **vorher sichern**: auf den Ventoy-Stick kopieren
(klappt nicht immer, weil Ventoy die Partition belegt), auf einen zweiten USB-Stick, oder mit
`cat ~/mac-hw-check-*.md` anzeigen und hier in den Chat kopieren.
Der Bericht enthält **keine Seriennummer**.

> **Wichtig:** Die Hardware-Ergebnisse hängen vor allem vom **Kernel** ab, nicht vom Desktop.
> Cutefish nutzt den Kernel von Debian 13 (6.12), Fedora 45 einen deutlich neueren. Die Mac-Treiber
> bringen wir später ohnehin selbst mit. Die Hardware-Spalte ist also eine Bestandsaufnahme, **keine**
> Entscheidungsgrundlage zwischen Cutefish und KDE.

## 4. Bediengefühl bewerten (der eigentliche Vergleich)

Fedora KDE sieht ab Werk *nicht* wie ein Mac aus. Für einen fairen Vergleich vorher in KDE
(ca. 3 Minuten):
- Rechtsklick auf die Leiste → *Leiste bearbeiten* → Leiste an den **oberen** Rand ziehen,
  dort das Widget **„Globales Menü“** hinzufügen.
- Eine zweite, leere Leiste unten anlegen → **„Symbolbasierte Fensterleiste“** hinein,
  mittig ausrichten, *Automatisch ausblenden* aktivieren (= Dock).

Dann beide Systeme bewerten, jeweils **1 (schlecht) bis 5 (wie auf dem Mac)**:

| Kriterium | Cutefish | KDE |
|---|---|---|
| **Erster Eindruck**: „Das fühlt sich an wie mein Mac“ | | |
| Dock: Apps starten, wechseln, laufende Apps erkennbar | | |
| Menüleiste oben mit App-Menüs | | |
| Fenster: Knöpfe, Verschieben, Vollbild, Animationen | | |
| Trackpad: Scrollen, Zwei-Finger-Rechtsklick, Gesten | | |
| Tastenkürzel: ⌘C/⌘V, ⌘Tab, ⌘Q, ⌘Leertaste (Suche) | | |
| Dateimanager: wie der Finder? | | |
| Einstellungen: findest du dich zurecht? | | |
| Schrift und Schärfe auf dem Retina-Display | | |
| **Tempo**: Start, App öffnen, Fensterwechsel flüssig? | | |
| Stabilität: Abstürze, Hänger, Grafikfehler? | | |
| Gesamt: Würdest du das einem Mac-Nutzer geben? | | |

Notizen dazu, was dich gestört oder begeistert hat, sind wertvoller als die Zahlen.

## 5. Mindestumfang

Nicht jedes Gerät muss beide Systeme komplett durchlaufen:

| Gerät | Cutefish | KDE | Bewertung (Abschnitt 4) |
|---|---|---|---|
| MacBook Pro 13" 2016 (13,2) | ✔ | ✔ | ✔ ausführlich |
| MacBook Pro 15" 2015 (11,5) | ✔ | ✔ | ✔ kurz |
| iMac 27" 5K | ✔ | ✔ | nur Display und Tempo |
| Mac Pro 5,1 | ✔ | – | nur Grafik und Start |
