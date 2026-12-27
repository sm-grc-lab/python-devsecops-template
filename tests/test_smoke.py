"""Smoke test: proves the project's package can be imported.

Generic on purpose: it reads the project name from pyproject.toml, so it keeps
working after scripts/rename-project.sh renames the template. Replace or add to it
with real tests as soon as the project has code.
"""

from __future__ import annotations

import importlib
import tomllib
from pathlib import Path

PYPROJECT = Path(__file__).resolve().parent.parent / "pyproject.toml"


def package_name() -> str:
    with PYPROJECT.open("rb") as fh:
        dist_name = tomllib.load(fh)["project"]["name"]
    return dist_name.replace("-", "_")


def test_package_imports():
    module = importlib.import_module(package_name())
    assert module is not None
