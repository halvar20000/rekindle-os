# cutefish-installer (Rekindle-Fassung)

Der Cutefish-Installer schreibt überall „Cutefish“ („Try Cutefish“, „Install Cutefish“, „Cutefish Is Installed“, auch im Startmenü-Eintrag). `build.sh` baut ihn aus der aktuellen Nightly-Quelle neu:

- „Cutefish“ → „Rekindle OS“ in allen sichtbaren Texten, auch in den Übersetzungen (msgid und msgstr gleich ersetzt, damit `tr()` weiter trifft)
- Rekindle-Logo statt Cutefish-Logo (gleiches Seitenverhältnis wie das Original, 64:30)
- Partitionsname der Systempartition „Rekindle“
- apt-Pin (`origin download.cutefish.org`, Priorität 50), damit die Nightly diese Fassung nicht ersetzt

Wird nur im Live-ISO gebraucht.
