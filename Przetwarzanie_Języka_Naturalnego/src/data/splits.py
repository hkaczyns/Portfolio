from __future__ import annotations
from pathlib import Path
import pandas as pd
from datasets import Dataset


# Funkcja tworzaca warstwowa probke zbioru danych z zachowaniem proporcji klas
def stratified_subsample(
    dataset: Dataset,
    n_per_class: int | None = None,
    total_n: int | None = None,
    seed: int = 42,
) -> Dataset:
    # Wymuszenie podania przynajmniej jednego z parametrow okreslajacych rozmiar probki
    if n_per_class is None and total_n is None:
        raise ValueError("Pass n_per_class or total_n.")

    df = dataset.to_pandas()

    # Obliczenie liczby przykladow na klase na podstawie zadanej lacznej liczby probek
    if n_per_class is None:
        n_labels = df["label"].nunique()
        n_per_class = max(total_n // n_labels, 1)

    # Losowe pobieranie co najwyzej n_per_class przykladow z kazdej klasy osobno
    parts = []
    for _, group in df.groupby("label", sort=True):
        n = min(n_per_class, len(group))
        parts.append(group.sample(n=n, random_state=seed))

    # Polaczenie probek wszystkich klas i potasowanie wynikowej ramki
    sampled = (
        pd.concat(parts)
        .sample(frac=1.0, random_state=seed)
        .reset_index(drop=True)
    )

    # Przycięcie do dokladnie zadanej liczby przykladow jesli probka jest zbyt duza
    if total_n is not None and len(sampled) > total_n:
        sampled = sampled.sample(n=total_n, random_state=seed).reset_index(
            drop=True
        )

    # Konwersja wynikowej ramki pandas z powrotem na obiekt Dataset
    return Dataset.from_pandas(sampled, preserve_index=False)


# Zapisanie zbioru danych do pliku CSV pod wskazana sciezka
def save_dataset_csv(dataset: Dataset, path: str | Path) -> None:
    # Utworzenie katalogu docelowego jesli nie istnieje
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)

    # Konwersja zbioru do ramki pandas i zapis do pliku CSV bez kolumny indeksu
    dataset.to_pandas().to_csv(path, index=False)
