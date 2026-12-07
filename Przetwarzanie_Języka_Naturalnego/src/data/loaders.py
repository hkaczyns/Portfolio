from __future__ import annotations
from collections.abc import Callable
import pandas as pd
from datasets import (
    Dataset,
    DatasetDict,
    Value,
    load_dataset as hf_load_dataset,
)
from sklearn.datasets import fetch_20newsgroups
from sklearn.model_selection import train_test_split


# Funkcja ładująca wybrany zbior danych na podstawie jego nazwy
def load_dataset(name: str, seed: int = 42) -> DatasetDict:
    # Slownik mapujacy nazwy i aliasy zbiorow danych na odpowiadajace im funkcje ladujace
    loaders: dict[str, Callable[[int], DatasetDict]] = {
        "ag_news": load_ag_news,
        "agnews": load_ag_news,
        "bbc_news": load_bbc_news,
        "bbc": load_bbc_news,
        "20newsgroups": load_20newsgroups,
        "20news": load_20newsgroups,
    }

    # Normalizacja nazwy zbioru
    key = name.lower().replace("-", "_")
    if key not in loaders:
        raise ValueError(
            f"Unknown dataset '{name}'. Use ag_news, bbc_news, or 20newsgroups."
        )

    # Wywolanie odpowiedniej funkcji ladowania
    return loaders[key](seed)


# Wczytanie zbioru AG News i podzial na czesci treningowa, walidacyjna i testowa
def load_ag_news(seed: int = 42) -> DatasetDict:
    raw = hf_load_dataset("fancyzhx/ag_news")
    label_names = ["World", "Sports", "Business", "Sci/Tech"]

    # Wydzielenie 5% zbioru treningowego jako zbior walidacyjny z zachowaniem proporcji klas
    train_val = raw["train"].train_test_split(
        test_size=0.05, seed=seed, stratify_by_column="label"
    )
    dataset = DatasetDict(
        {
            "train": train_val["train"],
            "validation": train_val["test"],
            "test": raw["test"],
        }
    )

    # Dodanie kolumny z tekstowa nazwa etykiety do kazdego podzialu
    return _add_label_text(dataset, label_names)


# Wczytanie zbioru BBC News, polaczenie dostepnych podzbiorow i podzial na trzy czesci
def load_bbc_news(seed: int = 42) -> DatasetDict:
    raw = hf_load_dataset("SetFit/bbc-news")

    # Polaczenie czesci treningowej i testowej w jeden zbior (jesli obie sa dostepne)
    if "train" in raw and "test" in raw:
        split = Dataset.from_pandas(
            pd.concat(
                [raw["train"].to_pandas(), raw["test"].to_pandas()],
                ignore_index=True,
            ),
            preserve_index=False,
        )
    else:
        split = raw["train"] if "train" in raw else next(iter(raw.values()))

    # Pobranie nazw klas i ustalenie nazw kolumn z tekstem i etykieta
    label_names = _label_names_from_dataset(split)
    text_col = "text" if "text" in split.column_names else "content"
    label_col = "label"

    # Ujednolicenie nazw kolumn do standardowych wartosci text i label
    if text_col != "text" or label_col != "label":
        split = split.rename_columns({text_col: "text", label_col: "label"})

    # Podzial danych na zbior treningowy (70%), walidacyjny (15%) i testowy (15%)
    df = split.to_pandas()
    train_df, tmp_df = train_test_split(
        df, test_size=0.30, random_state=seed, stratify=df["label"]
    )
    val_df, test_df = train_test_split(
        tmp_df, test_size=0.50, random_state=seed, stratify=tmp_df["label"]
    )

    # Zbudowanie slownika zbiorow z konwersja ramek pandas na obiekty Dataset
    dataset = DatasetDict(
        {
            "train": Dataset.from_pandas(
                train_df.reset_index(drop=True), preserve_index=False
            ),
            "validation": Dataset.from_pandas(
                val_df.reset_index(drop=True), preserve_index=False
            ),
            "test": Dataset.from_pandas(
                test_df.reset_index(drop=True), preserve_index=False
            ),
        }
    )

    # Dodanie kolumny z tekstowa nazwa etykiety do kazdego podzialu
    return _add_label_text(dataset, label_names)


# Wczytanie zbioru 20 Newsgroups z usunieciem naglowkow, stotek i cytatow
def load_20newsgroups(seed: int = 42) -> DatasetDict:
    train_raw = fetch_20newsgroups(
        subset="train", remove=("headers", "footers", "quotes")
    )
    test_raw = fetch_20newsgroups(
        subset="test", remove=("headers", "footers", "quotes")
    )
    label_names = list(train_raw.target_names)

    # Wydzielenie 10% danych treningowych jako zbior walidacyjny z zachowaniem proporcji klas
    train_texts, val_texts, train_labels, val_labels = train_test_split(
        train_raw.data,
        train_raw.target.tolist(),
        test_size=0.10,
        random_state=seed,
        stratify=train_raw.target.tolist(),
    )

    # Konwersja list tekstow i etykiet na obiekty Dataset
    train_ds = Dataset.from_dict({"text": train_texts, "label": train_labels})
    val_ds = Dataset.from_dict({"text": val_texts, "label": val_labels})
    test_ds = Dataset.from_dict(
        {"text": test_raw.data, "label": test_raw.target.tolist()}
    )

    # Zbudowanie slownika zbiorow i dodanie kolumny z tekstowa nazwa etykiety
    dataset = DatasetDict(
        {
            "train": train_ds,
            "validation": val_ds,
            "test": test_ds,
        }
    )
    return _add_label_text(dataset, label_names)


# Wyodrebnienie uporzadkowanej listy nazw klas ze zbioru danych rozna metoda w zaleznosci od struktury
def _label_names_from_dataset(dataset: Dataset) -> list[str]:
    # Odczytanie nazw klas z istniejacych par indeks-tekst jesli kolumna label_text jest dostepna
    if "label_text" in dataset.column_names:
        pairs = sorted(
            {(int(row["label"]), row["label_text"]) for row in dataset},
            key=lambda x: x[0],
        )
        return [label_text for _, label_text in pairs]

    # Odczytanie nazw klas z metadanych cechy label jesli sa dostepne
    feature = dataset.features.get("label")
    if feature is not None and getattr(feature, "names", None):
        return list(feature.names)

    # Pobranie unikalnych etykiet i zwrocenie ich jako listy ciągow znakow
    labels = sorted(set(dataset["label"]))
    if labels and isinstance(labels[0], str):
        return labels
    return [str(label) for label in labels]


# Dodanie kolumny label_text z tekstowa nazwa klasy do kazdego podzialu zbioru danych
def _add_label_text(
    dataset: DatasetDict, label_names: list[str]
) -> DatasetDict:
    # Mapowanie indeksow etykiet na ich tekstowe odpowiedniki wsadowo dla calego zbioru
    def add_label_text(batch):
        return {
            "label_text": [label_names[int(label)] for label in batch["label"]]
        }

    result = dataset.map(add_label_text, batched=True)

    # Rzutowanie kolumny text na typ string wszedzie tam gdzie ma inny typ danych
    for split in result:
        if result[split].features["text"].dtype != "string":
            result[split] = result[split].cast_column("text", Value("string"))
    return result
