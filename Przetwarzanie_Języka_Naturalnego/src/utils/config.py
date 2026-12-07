from __future__ import annotations
from pathlib import Path
from typing import Any
import yaml


# Wczytuje plik konfiguracyjny YAML i zwraca jego zawartosc jako slownik
def load_config(path: str | Path) -> dict[str, Any]:
    with Path(path).open("r", encoding="utf-8") as f:
        data = yaml.safe_load(f) or {}
    if not isinstance(data, dict):
        raise ValueError(f"Config must be a mapping: {path}")
    return data


# Zapisuje slownik konfiguracyjny do pliku YAML pod wskazana sciezka
def save_config(config: dict[str, Any], path: str | Path) -> None:
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8") as f:
        yaml.safe_dump(config, f, sort_keys=False, allow_unicode=True)
