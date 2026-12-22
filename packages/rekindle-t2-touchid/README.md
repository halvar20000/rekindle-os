# Touch ID auf T2-Macs (t2-touchid)

Touch ID auf Macs mit T2-Chip (2018–2020) kommt aus **t2-touchid** von
[KaiT2en](https://github.com/kaiT2en/KaiT2en-Fedora) (André Eikmeyer, GPL-3.0-or-later),
unverändert gebaut. Rekindle liefert nur das Bau-Skript und die Einbindung in `rekindle-mac-t2`.

So funktioniert es: Die Finger werden **in macOS** angelegt. Der Sensor hängt an der Secure Enclave im
T2; t2-touchid fragt sie über die interne USB-Netzverbindung (`05ac:8233`, IPv6 link-local, BridgeXPC)
und meldet das Ergebnis an das normale `fprintd` (libfprint „virtual device with storage“).
Beim Start ordnet es die macOS-Finger automatisch dem Linux-Konto zu, ohne Berührung.

Grenzen:

- macOS muss auf dem Mac bleiben. Neue Finger nur in macOS anlernen (die App „Touch ID“ kann das auf T2 nicht).
- War der T2 ganz ohne Strom (Akku leer, erzwungenes Ausschalten), einmal in macOS anmelden.
  Linux-Neustarts und Ruhezustand sind kein Problem.
- Getestet: MacBookPro16,2, bridgeOS 23.16.16068, Kernel 7.3.9-1-t2-trixie (15.12.2026):
  `fprintd-verify`, sudo, Sperrbildschirm.
- Nicht verwechseln mit [t2touch](https://github.com/macintog/t2touch) (Anlernen unter Linux): das hat auf
  Macs mit macOS dessen Touch ID und Schlüsselbund zerstört, deshalb nicht in Rekindle.

## Bauen

Rust ≥ 1.89 nötig (Debian 13 hat 1.85): `sudo apt install -t trixie-backports cargo rustc` oder rustup.

```sh
sudo apt install -y git debhelper python3
bash packages/rekindle-t2-touchid/build.sh ~/t2-touchid-debs
sudo apt install ~/t2-touchid-debs/t2-services-common_*.deb ~/t2-touchid-debs/t2-touchid_*.deb
```

`build.sh` holt den festgelegten KaiT2en-Stand (`COMMIT=`), bettet die Rust-Crates ein
(`cargo vendor`) und baut mit den Debian-Rezepten von KaiT2en die Pakete `t2-services-common`
(Netzverbindung zum T2, NetworkManager lässt sie in Ruhe) und `t2-touchid`.

Einrichtung (Dienst an, Finger-Zuordnung, PAM-Profil `rekindle-touchid`) macht `rekindle-mac-t2` ab 0.2.
