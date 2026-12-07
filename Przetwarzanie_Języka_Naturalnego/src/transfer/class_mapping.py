from __future__ import annotations
from datasets import Dataset

# Slownik mapujacy nazwy klas AG News na odpowiadajace im nazwy klas BBC News
AG_TO_BBC = {
    "Sports": "sport",
    "Business": "business",
    "Sci/Tech": "tech",
}

# Lista wspolnych etykiet wystepujacych w obu zbiorach danych po ujednoliceniu
COMMON_LABELS = ["business", "sport", "tech"]


# Funkcja filtrujaca zbior danych do wspolnych klas i ujednolicajaca nazwy etykiet
def filter_ag_bbc_common(
    dataset: Dataset, source: str
) -> tuple[Dataset, list[str]]:
    source = source.lower()

    # Galaz obslugi zbioru AG News (filtrowanie do klas wspolnych i przemapowanie nazw na format BBC)
    if source in {"ag_news", "agnews", "ag"}:
        keep = set(AG_TO_BBC)
        mapped = dataset.filter(lambda row: row["label_text"] in keep)

        # Zamiana nazwy etykiety z formatu AG News na format BBC i aktualizacja indeksu liczbowego
        def remap(row):
            label_text = AG_TO_BBC[row["label_text"]]
            return {
                "label": COMMON_LABELS.index(label_text),
                "label_text": label_text,
            }

        return mapped.map(remap), COMMON_LABELS

    # Galaz obslugi zbioru BBC News (filtrowanie do klas wspolnych i aktualizacja indeksow liczbowych)
    if source in {"bbc_news", "bbc"}:
        keep = set(COMMON_LABELS)
        mapped = dataset.filter(lambda row: row["label_text"] in keep)

        # Zachowanie oryginalnej nazwy etykiety i przypisanie indeksu zgodnego z COMMON_LABELS
        def remap(row):
            return {
                "label": COMMON_LABELS.index(row["label_text"]),
                "label_text": row["label_text"],
            }

        return mapped.map(remap), COMMON_LABELS

    raise ValueError("AG News and BBC News only")
