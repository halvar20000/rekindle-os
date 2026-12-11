# Rekindle Connect – Konzept

Stand: 11.12.2026 · Status: Schritt 1 in Arbeit – [`rekindle-connect`](../packages/rekindle-connect/) (Anmeldung, Dateien, Kalender, Abonnements, Fotos) läuft auf dem ersten Testgerät

## Ziel

Was Apple ausmacht, ist nicht ein einzelnes Programm, sondern **ein Konto, das alle Geräte verbindet**. Man meldet
sich an einem neuen Mac an, und Dateien, Fotos, Kalender, Kontakte, Passwörter, Hintergrund, Dock und Apps sind da.

Rekindle Connect baut das mit Open Source nach:

- **Optional:** Rekindle funktioniert ohne Server genauso wie heute, alles lokal.
- **Eigener Server zuerst:** gedacht für einen Server zu Hause (z. B. Unraid) mit Nextcloud. Ein Nextcloud-Anbieter
  funktioniert genauso.
- **Offene Standards:** WebDAV, CalDAV, CardDAV. Dadurch funktioniert alles auch mit Handy, Thunderbird und anderen
  Systemen.
- **Ein Konto:** Das Nextcloud-Konto ist die „Rekindle-ID“. Einmal anmelden, Rekindle richtet den Rest ein.

## Bausteine

| Ebene | Apple | Rekindle Connect | Stand |
|---|---|---|---|
| Konto | Apple-ID | Nextcloud-Konto, Anmeldung über den offiziellen Nextcloud Login Flow v2 (Browser, App-Passwort; Rekindle sieht das Passwort nie) | neu |
| Dateien | iCloud Drive | `nextcloud-desktop` (Debian), Ordner `Nextcloud` im Dateimanager und in der Seitenleiste | Paket vorhanden |
| Kalender | iCloud-Kalender | Cutefish-Kalender + `vdirsyncer` (siehe unten) | Paket vorhanden |
| Kontakte | iCloud-Kontakte | CardDAV mit `vdirsyncer`; Cutefish hat keine Kontakte-App, Anzeige offen (siehe Offene Fragen) | offen |
| Fotos | iCloud-Fotos | **Immich** (läuft auf dem eigenen Server): Web-App als App-Fenster wie WhatsApp, später Hochladen aus dem Bilder-Ordner | neu |
| Passwörter | Schlüsselbund | **Vaultwarden** (Bitwarden-kompatibel) + Bitwarden-Erweiterung in Chromium | Server optional |
| Einstellungen | – | `rekindle-connect` sichert ausgewählte Einstellungen als Dateien in die Nextcloud (Hintergrund, Dock, Tastenbelegung, Erscheinungsbild) und holt sie auf einem neuen Gerät zurück | neu |
| Apps | App Store lädt nach | Liste der Flatpaks wird mitgesichert: „12 Apps wie auf deinem anderen Mac installieren?“ | neu |
| Handy | Continuity | **KDE Connect** (Debian) mit Android: Zwischenablage, Benachrichtigungen, SMS, Dateien, Fernbedienung | Paket vorhanden |
| Entsperren | Apple Watch | eigene Wear-OS-App + PAM-Modul (siehe unten) | neu |
| Backup | Time Machine | restic/Déjà Dup auf den Server | später |

## Kalender: passt bereits

Der Cutefish-Kalender speichert jeden Kalender als Ordner unter `~/.local/share/cutefish-calendar/calendars/`, darin
eine `.ics`-Datei pro Termin sowie die Dateien `displayname` und `color`. Das ist genau das **vdir-Format**, das
`vdirsyncer` als lokalen Speicher verwendet. Außerdem beobachtet der Kalender seine Ordner und zeigt Änderungen von
außen sofort an.

Damit braucht der Kalender **keine Änderung**: `vdirsyncer` gleicht diese Ordner mit den Nextcloud-Kalendern ab, in
beide Richtungen, samt Name und Farbe (`metasync`). Ein systemd-Timer des Benutzers synchronisiert regelmäßig.

## Ablauf für den Nutzer

1. Willkommensfenster (später auch Einstellungen): **„Mit deinem Server verbinden“**.
2. Serveradresse eingeben, z. B. `https://cloud.example.org`.
3. Der Browser öffnet die Nextcloud-Anmeldung, man bestätigt „Zugriff gewähren“.
4. Rekindle speichert das App-Passwort im Schlüsselbund und richtet alles mit einem Mal ein: Dateien, Kalender,
   Kontakte, Einstellungs-Sync. Prüft, ob auf dem Server Immich bzw. Vaultwarden laufen, und bietet sie an.
5. **Zweites Gerät:** Gleiche Anmeldung, dann die Frage „Einstellungen und Apps von ‚MacBook Pro 2016‘ übernehmen?“

Abmelden entfernt Konto und Sync-Einrichtung. Die lokalen Dateien bleiben.

## Entsperren mit der Uhr (Wear OS, z. B. Samsung Galaxy Watch)

Nur Bluetooth-Nähe zu prüfen ist **nicht sicher**: Signalstärke lässt sich vortäuschen, und Wear-OS-Uhren wechseln ihre
Bluetooth-Adresse. Deshalb:

1. **Uhren-App** (Kotlin, Wear OS). Beim einmaligen Koppeln tauschen Rechner und Uhr einen Schlüssel aus.
2. **Entsperren:** Der Rechner schickt über Bluetooth LE eine Zufallsaufgabe. Die Uhr beantwortet sie mit ihrem
   Schlüssel (Challenge–Response), nur dann gilt sie als echt.
3. **Bedingungen:** Die Uhr ist am Handgelenk und entsperrt (Wear OS sperrt beim Abnehmen), und das Signal ist stark
   genug.
4. **Grenzen:** Nur der Sperrbildschirm. Nach einem Neustart und für Admin-Rechte bleibt es bei Passwort bzw.
   Touch ID.
5. **Rückfall:** Ein PAM-Modul fragt den Dienst. Antwortet die Uhr nicht, kommt sofort die Passwortabfrage.
   Aussperren ist nicht möglich.

## Reihenfolge

1. **Konto, Dateien, Kalender, Kontakte, Einstellungen, App-Liste.** Größter Effekt.
2. **Fotos (Immich)** und Passwörter (Vaultwarden).
3. **Handy (KDE Connect, Android zuerst)** und Backup.
4. **Entsperren mit der Uhr.**

Erstes Testsystem: der eigene Unraid-Server mit Nextcloud und Immich, Android-Handy, Samsung Galaxy Watch.

## Offene Fragen

- **Kontakte:** Cutefish hat keine Kontakte-App. Möglichkeiten: eine kleine eigene App auf dem vdir-Ordner (wie der
  Kalender), Thunderbird oder eine KDE-App. Wird in Schritt 1 entschieden.
- **Einstellungen:** Welche Cutefish-Einstellungsdateien sich gefahrlos zwischen Geräten übertragen lassen, ohne
  gerätespezifische Werte wie Bildschirmauflösung, Touch Bar oder Tastatur-Variante.
- **KDE Connect unter Cutefish:** Funktioniert die Qt-Oberfläche samt Benachrichtigungen ohne Plasma? Muss getestet
  werden.
- **Immich-Upload vom Rechner:** Offizielles CLI (Node) oder ein kleines eigenes Hochladeprogramm über die Immich-API.
