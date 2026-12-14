# Rekindle OS auf einem Mac installieren

Diese Anleitung erklärt, wie du Rekindle OS auf einem Intel-Mac installierst, **ohne die Apple-Daten zu verlieren**,
die manche Macs brauchen. Der Installer prüft das beim Start selbst und zeigt dir den passenden Weg. Hier steht alles
noch einmal in Ruhe.

## Kurz gesagt

| Dein Mac | Was du tun solltest |
|---|---|
| MacBook Pro 2016/2017 mit Touch Bar (**T1-Chip**: MacBookPro13,2 / 13,3 / 14,2 / 14,3) | **macOS behalten** und Rekindle daneben installieren. Mindestens der Apple-Ordner auf der EFI-Partition muss erhalten bleiben, sonst funktioniert Touch ID nicht. |
| Mac von 2018–2020 mit **T2-Chip** | **macOS unbedingt behalten.** T2-Unterstützung ist im Beta-Test (erster Test: MacBookPro16,2). Beim Start vom Stick den Eintrag **„T2-Mac“** wählen. |
| Ältere Macs (bis 2015, ohne T1/T2) | macOS wird nicht gebraucht. Du kannst die ganze Festplatte für Rekindle verwenden oder macOS behalten. |

Welches Modell du hast, zeigt macOS unter  → Über diesen Mac → Systembericht („Modell-Identifizierung“).

## Warum macOS (oder zumindest die Apple-Daten) bleiben sollten

- **Touch ID (T1):** Auf der EFI-Partition liegt der Ordner `EFI/APPLE`. Darin stehen Gerätedaten, die der T1-Chip für
  Touch ID braucht. Werden sie gelöscht, lässt sich unter Rekindle kein Finger anlernen.
- **Firmware-Updates:** Updates für die Mac-Firmware und den T1/T2-Chip gibt es nur über macOS.
- **T2:** Rekindle holt sich auf T2-Macs die WLAN- und Bluetooth-Firmware aus macOS.
- **Rückweg:** Mit macOS auf der Platte kommst du jederzeit zurück.

Rekindle schützt `EFI/APPLE` zusätzlich: Das Live-System sichert den Ordner beim Start und spielt ihn nach der
Installation zurück, **auch wenn du „Festplatte löschen und installieren“ wählst**. macOS selbst ist dann aber weg.

## Weg 1 (empfohlen): Neben macOS installieren

APFS, das Dateisystem von macOS, lässt sich unter Linux nicht verkleinern. Den Platz für Rekindle gibst du deshalb
**vorher in macOS** frei.

### 1. In macOS Platz schaffen (mindestens 30 GB, besser 60 GB oder mehr)

Am zuverlässigsten geht das mit einem Befehl im **Terminal** von macOS (Programme → Dienstprogramme). Vorher ein
aktuelles Backup machen, z. B. mit Time Machine.

1. Den APFS-Container der internen Festplatte suchen:
   ```bash
   diskutil list internal physical
   ```
   Gesucht ist die Zeile **Apple_APFS Container disk1** (oder disk2/disk3). Rechts steht ihre Kennung, meist
   `disk0s2`. Nimm die Kennung, die dein Mac anzeigt.
2. Nachsehen, wie viel macOS belegt („Capacity In Use By Volumes“):
   ```bash
   diskutil apfs list
   ```
3. macOS verkleinern und die Partition für Rekindle in einem Schritt anlegen. Die Zahl ist die neue Größe von
   **macOS** (hier 120 GB) und muss deutlich über dem belegten Platz liegen. Der Rest der Platte wird die Partition
   **REKINDLE**:
   ```bash
   sudo diskutil apfs resizeContainer disk0s2 120g ExFAT REKINDLE 0b
   ```
   Deine Daten in macOS bleiben erhalten.

> Meldet der Befehl zu wenig freien Platz, stehen meist Time-Machine-Schnappschüsse im Weg:
> `tmutil deletelocalsnapshots /` und erneut versuchen, oder eine größere macOS-Größe wählen.

Aus Versehen im Festplattendienstprogramm ein zusätzliches APFS-Volume angelegt? Vorher mit
`sudo diskutil apfs deleteVolume diskXsY` entfernen (Kennung aus `diskutil list`, niemals „Macintosh HD“).

**Alternative mit dem Festplattendienstprogramm:** Darstellung → **Alle Geräte einblenden**, ganz oben die interne
Festplatte wählen („APPLE SSD …“, nicht „Macintosh HD“), in der Symbolleiste **Partitionieren**, bei Nachfrage
**Partition** (nicht Volume), dann **+** unter dem Kreisdiagramm, Format **MS-DOS (FAT)**, Name **REKINDLE**,
**Anwenden**.

### 2. Vom Rekindle-Stick starten

Stick einstecken, den Mac mit gedrückter **⌥-Taste (Wahltaste)** einschalten und **EFI Boot** wählen.

### Der Mac startet nicht vom USB-Stick

- **Mac von 2018–2020 (T2-Chip) landet in der macOS-Wiederherstellung** oder meldet, dass die
  Sicherheitseinstellungen das nicht erlauben: Mac mit **⌘ R** einschalten → **Dienstprogramme →
  Startsicherheitsdienstprogramm** → **Sicherer Start: Keine Sicherheit** und **Starten von externen Medien
  erlauben**. Dafür braucht es das Passwort eines macOS-Administrators. Findet das Dienstprogramm keinen
  Administrator, zuerst macOS installieren.
- **Schloss mit Passwortfeld beim Einschalten:** Ein Firmware-Passwort ist gesetzt. Entfernen kann es nur, wer es
  gesetzt hat, oder Apple.
- **„EFI Boot“ erscheint nicht:** ⌥ gleich nach dem Einschalten drücken und ein paar Sekunden halten, anderen
  USB-Anschluss probieren. Bei USB-C-Macs lieber einen einfachen Adapter oder USB-C-Stick als einen Hub nehmen.
- **Zwei „EFI Boot“-Einträge:** zuerst den rechten, dann den anderen probieren.
- **Stick startet, bleibt aber mit Fehler oder schwarzem Bild stehen:** Stick mit balenaEtcher neu schreiben und die
  Prüfsumme des Downloads kontrollieren. Manche alten oder billigen Sticks gehen nicht, ein anderer Stick hilft oft.
- **Startmenü gebraucht** (z. B. für den Eintrag für T2-Macs): gleich nach „EFI Boot“ **Esc** gedrückt halten.

### 3. Im Installer manuell partitionieren

Öffne **Rekindle OS installieren**. Die Prüfung zeigt „Empfohlen: macOS behalten“, dann **Weiter zum Installer**.

1. Bei der Festplattenwahl **Manuell partitionieren** wählen.
2. Partition **REKINDLE** (exFAT bzw. FAT, oder **Freier Speicher**) → **Verwenden als** „/ (System)“, Dateisystem **ext4**,
   **Diese Partition formatieren** an.
3. Die kleine **EFI-Partition** (etwa 200–300 MB, FAT32) → **Verwenden als** „/boot/efi (EFI-System)“,
   **Diese Partition formatieren AUS**.
4. Alle macOS-Partitionen (APFS) **unverändert lassen**.

Der Installer zeigt vor dem Start, was gelöscht wird. Dort sollte nur die REKINDLE-Partition stehen.

### 4. Zwischen macOS und Rekindle wählen

Rekindle startet künftig automatisch. Für macOS hältst du beim Einschalten **⌥** gedrückt und wählst das
macOS-Volume.

## Weg 2: Ganze Festplatte für Rekindle

Wähle im Installer **Festplatte löschen und installieren**. macOS und alle Daten sind danach weg. Den Ordner
`EFI/APPLE` spielt Rekindle nach der Installation zurück, Touch ID funktioniert also weiter. Firmware-Updates gibt
es ohne macOS aber keine mehr. macOS kannst du jederzeit wie unten beschrieben neu installieren.

Für T2-Macs ist dieser Weg nicht geeignet.

## Die Festplatte wurde schon komplett gelöscht

Zeigt die Prüfung **„Apple-Daten fehlen“**, sind macOS und `EFI/APPLE` bereits weg, etwa durch eine frühere
Linux-Installation. Touch ID kann dann nicht eingerichtet werden. So holst du die Daten zurück:

1. Rekindle-Stick abziehen.
2. Mac mit gedrückten Tasten **⌘ ⌥ R** einschalten, bis ein Globus erscheint (**Internet-Wiederherstellung**). Bei
   Nachfrage mit WLAN oder Kabel verbinden. Das funktioniert auch mit leerer Festplatte.
3. **Festplattendienstprogramm** → interne Festplatte löschen (Format **APFS**), dann **macOS erneut installieren**.
4. macOS einrichten. Danach weiter mit **Weg 1**.

Willst du ohne Touch ID installieren, kannst du in der Prüfung auch **Ohne Touch ID installieren** wählen.

## Häufige Fragen

**Muss ich in macOS etwas an der Sicherheit ändern?** Bei T1-Macs nicht. Bei T2-Macs ja: Mac mit gedrückten
Tasten **⌘ R** einschalten → **Dienstprogramme → Startsicherheitsdienstprogramm** → **Sicherer Start: Keine
Sicherheit** und **Starten von externen Medien erlauben**. Ohne diese Einstellung landet der Mac beim Start vom
Stick immer in der macOS-Wiederherstellung. Danach mit **⌥** starten, **EFI Boot** wählen und im Rekindle-Menü
**„T2-Mac“** nehmen. Im Live-System gibt es noch kein WLAN; mit `sudo get-apple-firmware -i get_from_macos`
holt Rekindle die Firmware aus macOS, sonst USB-Tethering vom Handy oder Kabel nutzen.

**Kann ich Rekindle wieder entfernen?** Ja. In macOS im Festplattendienstprogramm die Rekindle-Partition löschen
und den Platz wieder macOS zuschlagen. Danach unter **Systemeinstellungen → Startvolume** macOS als Startvolume wählen.
