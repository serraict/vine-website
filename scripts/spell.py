#!/usr/bin/env python3
"""Controleer spelling en grammatica van de pagina's met LanguageTool (ltex-ls-plus).

Dezelfde instellingen als in Neovim: .ltex.json voor de taal en de regels die
uit staan, .spell/nl.utf-8.add voor de eigen woorden (zg in Neovim zet er een
woord bij). ltex leest geen woordenlijst uit een bestand, dus dit script zet de
woorden in een tijdelijke kopie van de instellingen.

Draait op: een host met ltex-cli-plus (Mason in Neovim installeert het in
~/.local/share/nvim/mason/bin). `make spell`, of met paden als argumenten.
"""

import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CONFIG = ROOT / ".ltex.json"
WORDS = ROOT / ".spell" / "nl.utf-8.add"
DEFAULT_PATHS = ["docs"]
MASON = Path.home() / ".local/share/nvim/mason/bin/ltex-cli-plus"


def main() -> int:
    cli = shutil.which("ltex-cli-plus") or (str(MASON) if MASON.exists() else None)
    if not cli:
        sys.exit("ltex-cli-plus niet gevonden; installeer het met :MasonInstall ltex-ls-plus")

    config = json.loads(CONFIG.read_text())
    words = [w for w in WORDS.read_text().splitlines() if w.strip()]
    config["ltex"]["dictionary"] = {"nl": words}

    with tempfile.NamedTemporaryFile("w", suffix=".json") as f:
        json.dump(config, f)
        f.flush()
        paths = sys.argv[1:] or DEFAULT_PATHS
        return subprocess.run([cli, f"--client-configuration={f.name}", *paths], cwd=ROOT).returncode


if __name__ == "__main__":
    sys.exit(main())
