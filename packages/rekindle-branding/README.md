# rekindle-branding

Logo, Hintergrundbilder und Startbildschirm von Rekindle OS. Eigene Gestaltung, GPL-3.0.

| Datei | Zweck |
|---|---|
| `logo/rekindle-logo.svg` | Hauptlogo B2 für helle Flächen |
| `logo/rekindle-logo-dark.svg` | Hauptlogo B2 für dunkle Flächen |
| `logo/rekindle-icon.svg` | App-Symbol (abgerundetes Quadrat) |
| `logo/rekindle-symbolic.svg` | Einfarbig (B4) für Menüleiste und kleine Größen |
| `wallpapers/flamme-*.jpg` | **Standard-Hintergrund** „Flamme“ (orange) |
| `wallpapers/polarlicht-*.jpg`, `nachtblau-*.jpg`, `tiefsee-*.jpg` | weitere Lichtschweif-Motive (grün, blau) |
| `wallpapers/glut-*.png` | Ringe „Glut“ hell/dunkel |
| `wallpapers/quelle/` | Ausgangsbilder der Lichtschweif-Motive |
| `plymouth/rekindle/` | Startbildschirm (Plymouth, Script-Modul) |

Farben: Glut-Orange `#EA580C`, Bernstein `#FBBF24`, Kohle `#1C1917`. Schrift: Manrope (OFL).
Entwürfe: siehe Design-Leinwand „Rekindle OS – Logo-Entwürfe“.

## Cutefish-Anpassung

Per `dpkg-divert` (Originale als `*.cutefish`): `/usr/share/backgrounds/cutefishos/default.jpg` → „Flamme“
(Cutefish nimmt diese Datei, solange der Nutzer keinen eigenen Hintergrund gewählt hat) und
`/usr/share/cutefish-settings/images/logo.svg` → `rekindle-about.svg`. Zusätzlich liegen Links
`rekindle-*.jpg/png` in `/usr/share/backgrounds/cutefishos/`, damit die Motive in der Hintergrundauswahl erscheinen.

## Herkunft der Hintergründe

- „Glut“: eigene Vektorgrafik (GPL-3.0).
- „Flamme“, „Polarlicht“, „Nachtblau“, „Tiefsee“: KI-generiert mit Google Gemini (Nano Banana),
  hochgerechnet von 1344×756 bzw. 1280×800. Enthalten Googles unsichtbares SynthID-Wasserzeichen.
  KI-Bilder sind in der Regel nicht urheberrechtlich geschützt und frei verwendbar.
  TODO: in 4K neu erzeugen (Nano Banana Pro), dann ersetzen.
