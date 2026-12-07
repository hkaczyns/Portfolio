from __future__ import annotations
from dataclasses import dataclass
from datasets import DatasetDict


# Funkcja zwracajaca uporzadkowana liste nazw klas na podstawie zbioru treningowego
def label_names(dataset: DatasetDict) -> list[str]:
    # Zebranie unikalnych par indeks-nazwa i posortowanie ich wedlug indeksu etykiety
    names = sorted(
        {(int(row["label"]), row["label_text"]) for row in dataset["train"]},
        key=lambda x: x[0],
    )

    # Zwrocenie samych nazw klas bez towarzyszacych im indeksow
    return [name for _, name in names]
