"""Rekindle Files: Ulauncher-Erweiterung (API v3) für die Dateisuche mit plocate."""
from __future__ import annotations

import os
import shutil
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from search import search  # noqa: E402
from ulauncher.api import Extension, Result, effects  # noqa: E402
from ulauncher.modes.file_browser.get_icon_from_path import get_icon_from_path  # noqa: E402

HOME = os.path.expanduser("~")


class FileResult(Result):
    path: str = ""


class RekindleFiles(Extension):
    def on_input(self, query_str: str, trigger_id: str):
        if not shutil.which("plocate"):
            return [Result(name="plocate is not installed", description="sudo apt install plocate", icon="dialog-warning")]
        query = query_str.strip()
        if len(query) < 2:
            return [Result(name="Search files…", description="Type at least two letters of a file or folder name")]
        try:
            limit = int(self.preferences.get("max_results", 12))
        except (TypeError, ValueError):
            limit = 12
        paths = search(query, limit)
        if not paths:
            return [Result(name=f"No files found for “{query}”",
                           description="New files appear once the index has been refreshed (hourly)",
                           icon="dialog-information")]
        results = []
        for path in paths:
            is_dir = os.path.isdir(path)
            parent = os.path.dirname(path)
            shown = "~" + parent[len(HOME):] if parent.startswith(HOME) else parent
            results.append(FileResult(
                name=os.path.basename(path),
                description=shown,
                icon=get_icon_from_path(path, is_dir),
                path=path,
                highlightable=True,
                actions={
                    "open": {"name": "Open"},
                    "reveal": {"name": "Show in folder", "icon": "folder-open"},
                },
            ))
        return results

    def on_result_activation(self, action_id: str, result: Result):
        path = getattr(result, "path", "") or result.get("path", "")
        if not path:
            return effects.do_nothing()
        if action_id == "reveal":
            return effects.open(os.path.dirname(path))
        return effects.open(path)


if __name__ == "__main__":
    RekindleFiles().run()
