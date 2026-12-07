from __future__ import annotations
from abc import ABC, abstractmethod
from pathlib import Path
import numpy as np


class BaseClassifier(ABC):
    name: str
    label_names: list[str]

    @abstractmethod
    def fit(self, train_ds, val_ds=None) -> None:
        raise NotImplementedError

    @abstractmethod
    def predict(self, ds) -> np.ndarray:
        raise NotImplementedError

    def save(self, path: str | Path) -> None:
        raise NotImplementedError

    @classmethod
    def load(cls, path: str | Path):
        raise NotImplementedError
