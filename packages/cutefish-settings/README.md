# cutefish-settings (Rekindle-Fassung)

Cutefish Settings (BSD-3-Clause, github.com/cutefishos/settings) mit einem kleinen Patch: Die About-Seite zeigt
statt des fest eingebauten „Cutefish“ den Namen aus `/etc/os-release` (`NAME`, also „Rekindle OS“) in Rekindle-Orange
und darunter „Rekindle OS 0.1 · based on Cutefish“. Auf einem echten Cutefish-System (`ID=cutefish`) bleibt alles wie im Original.

Das Paket bringt `/etc/apt/preferences.d/rekindle-cutefish-settings.pref` mit, damit die tägliche Cutefish-Nightly
diese Fassung nicht überschreibt. Für neue Cutefish-Stände `build.sh` im Build-chroot erneut ausführen.
