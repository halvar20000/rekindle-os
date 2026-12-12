# rekindle-connect

Schritt 1 von [Rekindle Connect](../../docs/rekindle-connect.md): ein Konto auf dem eigenen Nextcloud-Server
verbindet alle Rekindle-Geräte.

| Teil | Wie |
|---|---|
| Profil | Ordner `Rekindle/` der Nextcloud (WebDAV, ohne Nextcloud-Client): `profil/profile.json` mit ausgewählten Gruppen aus `~/.config/cutefish/{services,compositor,shell}.conf` (ohne Gerätespezifisches wie `Audio`, `Gdk`, `Xft`), eigenes Hintergrundbild, Apps (Flatpaks, Debian-Programme mit `Requested-By` im apt-Log, zusätzliche Paketquellen samt Schlüssel), `geraete/<name>.json`. Gibt es ein Profil, fragt Rekindle beim Verbinden „Profil übernehmen?“; übernommen wird per INI-Abgleich, Apps über `pkexec /usr/lib/rekindle/connect-apps` (nur https-Quellen, geprüfte Namen). Danach sichert jeder Mac, der dem Profil folgt, Änderungen beim Abgleich. Nicht installierbare Apps bleiben im Profil. |
| Anmeldung | Nextcloud Login Flow v2: Browser öffnet die Anmeldung, Rekindle bekommt ein App-Passwort (Name in Nextcloud: „Rekindle Connect (Rechnername)“). Gespeichert im Schlüsselbund (`secret-tool`, `service=rekindle-connect`). |
| Dateien | Standardmäßig aus. `nextcloud --serverurl … --userid … --apppassword … --localdirpath ~/Nextcloud` legt das Konto ohne zweite Anmeldung an und beendet sich; danach startet Rekindle den Client und trägt ihn einmalig in den Autostart ein. War der Client schon eingerichtet, bleibt er unangetastet. |
| Kalender | `rekindle-connect --sync` erfragt per PROPFIND die beschreibbaren Kalender (ohne `contact_birthdays`, nur lesbar geteilte und reine Aufgabenlisten) und `vdirsyncer` gleicht sie mit `~/.local/share/cutefish-calendar/calendars/` ab. Der Cutefish-Kalender nutzt dort genau das vdir-Format (`.ics` pro Termin, `displayname`, `color`), braucht also keine Änderung. Neue Kalender in Nextcloud anlegen; sie kommen beim nächsten Abgleich dazu. Nicht mehr abgeglichene Sammlungen landen in `~/.local/share/rekindle-connect/removed/`. |
| Abonnements | Kalender-Abonnements in Nextcloud („Neues Abonnement über Link“, z. B. Google über die iCal-Privatadresse) werden als Abonnement im Cutefish-Kalender angelegt (`nextcloud-abo-<name>/subscription`). Der Kalender holt sie selbst und zeigt sie schreibgeschützt. |
| Kontakte | Beschreibbare Adressbücher ohne die von Nextcloud erzeugten (`z-…`), `vdirsyncer` nach `~/.local/share/rekindle-connect/contacts/` (vCards). Eine Kontakte-App fehlt noch. |
| Fotos | Optional: Immich-Adresse → Starter „Fotos“ (Chromium-App-Fenster). |
| Abgleich | `rekindle-connect-sync.timer` (Benutzer, alle 5 Minuten), „Jetzt abgleichen“ im Fenster. |
| Abmelden | Abgleich aus, Server-Kalender und Kontakte entfernen, Nextcloud-Client-Konto entfernen (nur wenn von Rekindle eingerichtet; `~/Nextcloud` bleibt), App-Passwort widerrufen, Schlüsselbund-Eintrag löschen. |

Konfiguration: `~/.config/rekindle-connect/` (`account.json`, `vdirsyncer.conf`). Mit echter Nextcloud getestet (11.12.2026): Anmeldung, Kalender in beide Richtungen, Dateien, Immich.
Abonnements und der Client-Start in 0.3 sind nur gegen nachgebaute Antworten getestet.
