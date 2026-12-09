# rekindle-branding

Logo, Hintergrundbilder und Startbildschirm von Rekindle OS. Eigene Gestaltung, GPL-3.0.

| Datei | Zweck |
|---|---|
| `logo/rekindle-logo.svg` | Hauptlogo B2 für helle Flächen |
| `logo/rekindle-logo-dark.svg` | Hauptlogo B2 für dunkle Flächen |
| `logo/rekindle-icon.svg` | App-Symbol (abgerundetes Quadrat) |
| `logo/rekindle-symbolic.svg` | Einfarbig (B4) für Menüleiste und kleine Größen |
| `wallpapers/glut-welle-2-5120x2880.jpg` | **Standard-Hintergrund** „Glut-Welle“ (orange Seidenwellen auf Kohle) |
| `wallpapers/glut-welle-*`, `sternenwelle`, `pastell-*` | abstrakte Motive |
| `wallpapers/nebelsee-*`, `lichtsee-*`, `bergsee-boot-*`, `sonnenaufgang` | Landschaften |
| `wallpapers/alt/` | frühere Gemini-Motive (nicht mehr installiert) |
| `wallpapers/glut-*.png` | Ringe „Glut“ hell/dunkel |
| `wallpapers/quelle/` | Ausgangsbilder der Lichtschweif-Motive |
| `plymouth/rekindle/` | Startbildschirm (Plymouth, Script-Modul) |

Farben: Glut-Orange `#EA580C`, Bernstein `#FBBF24`, Kohle `#1C1917`. Schrift: Manrope (OFL).
Entwürfe: siehe Design-Leinwand „Rekindle OS – Logo-Entwürfe“.

## Cutefish-Anpassung

Per `dpkg-divert` (Originale als `*.cutefish`): `/usr/share/backgrounds/cutefishos/default.jpg` → „Glut-Welle 2“
(Cutefish nimmt diese Datei, solange der Nutzer keinen eigenen Hintergrund gewählt hat) und
`/usr/share/cutefish-settings/images/logo.svg` → `rekindle-about.svg`. Zusätzlich liegen Links
`rekindle-*.jpg/png` in `/usr/share/backgrounds/cutefishos/`, damit die Motive in der Hintergrundauswahl erscheinen.

## Herkunft der Hintergründe

- Glut-Welle, Sternenwelle, Pastell, Nebelsee, Lichtsee, Bergsee mit Boot, Sonnenaufgang: KI-generiert mit
  Leonardo AI (Modell Lucid Origin, bezahltes Abo; Ausgaben dürfen kommerziell genutzt werden), 1344×768,
  mit Real-ESRGAN (RealESRGAN_x4plus, BSD-3-Clause) auf 5376×3072 hochgerechnet und auf 5120×2880 zugeschnitten.
  Bei den Landschaften zeigt das Hochrechnen in Feinheiten leichte Malartefakte. TODO: in höherer Auflösung neu erzeugen.

- „Glut“: eigene Vektorgrafik (GPL-3.0).
- „Flamme“, „Polarlicht“, „Nachtblau“, „Tiefsee“: KI-generiert mit Google Gemini (Nano Banana),
  hochgerechnet von 1344×756 bzw. 1280×800. Enthalten Googles unsichtbares SynthID-Wasserzeichen.
  KI-Bilder sind in der Regel nicht urheberrechtlich geschützt und frei verwendbar.
  TODO: in 4K neu erzeugen (Nano Banana Pro), dann ersetzen.
