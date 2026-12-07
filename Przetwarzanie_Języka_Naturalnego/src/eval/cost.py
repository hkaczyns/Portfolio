from __future__ import annotations
import time
from dataclasses import dataclass


# Menedzer kontekstu mierzacy czas wykonania bloku kodu
@dataclass
class Timer:
    # Zmierzony czas w sekundach
    elapsed: float = 0.0

    # Zapisanie czasu poczatku pomiaru przy wejsciu do bloku with
    def __enter__(self):
        self._start = time.perf_counter()
        return self

    # Obliczenie i zapisanie czasu wykonania po wyjsciu z bloku with
    def __exit__(self, exc_type, exc, tb) -> None:
        self.elapsed = time.perf_counter() - self._start


def seconds_per_item(total_seconds: float, n_items: int) -> float:
    return total_seconds / max(n_items, 1)
