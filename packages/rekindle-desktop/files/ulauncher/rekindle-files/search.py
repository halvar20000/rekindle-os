"""Rekindle Files: Dateisuche über den plocate-Index (ohne Ulauncher-Abhängigkeit, testbar)."""
from __future__ import annotations

import os
import subprocess

# Ordner, in denen gesucht wird: das eigene Home und Wechseldatenträger
SEARCH_ROOTS = ("~", "/media", "/run/media")
# Pfadteile, die nur stören (Caches, Programmdaten, Papierkorb, Flatpak-Laufzeiten)
SKIP_PARTS = ("/.", "/node_modules/", "/__pycache__/", "/snap/", "/Trash/")


def _roots() -> list[str]:
    return [os.path.realpath(os.path.expanduser(r)) + "/" for r in SEARCH_ROOTS]


def search(query: str, limit: int = 12, locate: str = "plocate") -> list[str]:
    terms = query.split()
    if not terms or len("".join(terms)) < 2:
        return []
    try:
        out = subprocess.run(
            [locate, "--ignore-case", "--basename", "--limit", "2000", "--", *terms],
            capture_output=True, text=True, timeout=3, check=False,
        ).stdout
    except (OSError, subprocess.TimeoutExpired):
        return []
    roots = _roots()
    first = terms[0].lower()
    found = []
    for path in out.splitlines():
        if not any(path.startswith(r) for r in roots):
            continue
        rest = path[len(next(r for r in roots if path.startswith(r))) - 1:]
        if any(p in rest for p in SKIP_PARTS):
            continue
        found.append(path)

    def rank(path: str) -> tuple:
        name = os.path.basename(path).lower()
        stem = os.path.splitext(name)[0]
        return (
            0 if first in (name, stem) else 1 if name.startswith(first) else 2,
            path.count("/"),
            len(name),
            path.lower(),
        )

    found.sort(key=rank)
    return [p for p in found[:limit] if os.path.exists(p)]
