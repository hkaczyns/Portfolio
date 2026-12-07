from __future__ import annotations
from typing import Any
import numpy as np
from sklearn.metrics import (
    accuracy_score,
    classification_report,
    precision_recall_fscore_support,
)


# Funkcja obliczajaca pelny zestaw metryk klasyfikacji na podstawie prawdziwych i przewidywanych etykiet
def evaluate(
    y_true: list[int] | np.ndarray,
    y_pred: list[int] | np.ndarray,
    label_names: list[str],
) -> dict[str, Any]:
    # Konwersja etykiet do tablic numpy i przygotowanie listy indeksow wszystkich klas
    y_true = np.asarray(y_true)
    y_pred = np.asarray(y_pred)
    labels = list(range(len(label_names)))

    # Obliczenie precyzji, recall, F1 i liczby przykladow osobno dla kazdej klasy
    precision, recall, f1, support = precision_recall_fscore_support(
        y_true,
        y_pred,
        labels=labels,
        zero_division=0,
    )

    # Obliczenie makro-usrednionych wartosci precyzji, recall i F1 dla wszystkich klas
    macro_precision, macro_recall, macro_f1, _ = (
        precision_recall_fscore_support(
            y_true,
            y_pred,
            labels=labels,
            average="macro",
            zero_division=0,
        )
    )

    # Obliczenie wazonego F1 uwzgledniajacego liczebnosc poszczegolnych klas
    _, _, weighted_f1, _ = precision_recall_fscore_support(
        y_true,
        y_pred,
        labels=labels,
        average="weighted",
        zero_division=0,
    )

    # Zbudowanie slownika z metrykami per klasa indeksowanego nazwa etykiety
    per_class = {
        label_names[i]: {
            "precision": float(precision[i]),
            "recall": float(recall[i]),
            "f1": float(f1[i]),
            "support": int(support[i]),
        }
        for i in labels
    }

    # Zwrocenie slownika ze wszystkimi metrykami agregowanymi i per klasa oraz raportem tekstowym
    return {
        "accuracy": float(accuracy_score(y_true, y_pred)),
        "macro_f1": float(macro_f1),
        "weighted_f1": float(weighted_f1),
        "macro_precision": float(macro_precision),
        "macro_recall": float(macro_recall),
        "per_class": per_class,
        "classification_report": classification_report(
            y_true,
            y_pred,
            labels=labels,
            target_names=label_names,
            zero_division=0,
        ),
    }
