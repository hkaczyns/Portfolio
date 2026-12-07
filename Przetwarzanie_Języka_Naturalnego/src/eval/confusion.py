from __future__ import annotations
from pathlib import Path
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.metrics import confusion_matrix


# Funkcja generujaca i zapisujaca macierz pomylek jako plik graficzny
def save_confusion_matrix(
    y_true, y_pred, label_names: list[str], output_path: str | Path
) -> None:
    # Utworzenie katalogu docelowego
    output_path = Path(output_path)
    output_path.parent.mkdir(parents=True, exist_ok=True)

    # Obliczenie macierzy pomylek dla wszystkich klas w ustalonej kolejnosci
    matrix = confusion_matrix(
        y_true, y_pred, labels=list(range(len(label_names)))
    )

    # Dynamiczne ustalenie wymiarow wykresu na podstawie liczby klas
    width = max(7, min(16, len(label_names) * 0.8))
    height = max(5, min(14, len(label_names) * 0.7))

    # Rysowanie macierzy jako mapy cieplnej z adnotacjami liczbowymi dla malej liczby klas
    plt.figure(figsize=(width, height))
    sns.heatmap(
        matrix,
        annot=len(label_names) <= 10,
        fmt="d",
        cmap="Blues",
        xticklabels=label_names,
        yticklabels=label_names,
    )

    # Dodanie opisow osi
    plt.xlabel("Predicted")
    plt.ylabel("True")
    plt.tight_layout()

    # Zapis wykresu do pliku
    plt.savefig(output_path, dpi=160)
    plt.close()
