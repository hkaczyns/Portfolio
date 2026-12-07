from __future__ import annotations
import re
from pathlib import Path
from typing import Any
import joblib
import numpy as np
from scipy.stats import loguniform
from sklearn.feature_extraction.text import ENGLISH_STOP_WORDS, TfidfVectorizer
from sklearn.model_selection import RandomizedSearchCV
from sklearn.pipeline import Pipeline
from sklearn.svm import LinearSVC
from src.classifiers.base import BaseClassifier


# Klasyfikator oparty na wektoryzacji TF-IDF i liniowym SVM
class TfidfSvmClassifier(BaseClassifier):
    name = "tfidf_svm"

    def __init__(
        self,
        label_names: list[str],
        random_state: int = 42,
        n_iter: int = 12,
        cv: int = 3,
        remove_stopwords: bool = False,
    ) -> None:
        self.label_names = label_names
        self.random_state = random_state
        self.n_iter = n_iter
        self.cv = cv
        self.remove_stopwords = remove_stopwords
        self.search: RandomizedSearchCV | None = None
        self.model: Pipeline | None = None

    def fit(self, train_ds, val_ds=None) -> None:
        # Potoku przetwarzania (wektoryzacja TF-IDF, a nastepnie klasyfikator SVM)
        pipeline = Pipeline(
            [
                (
                    "tfidf",
                    TfidfVectorizer(
                        preprocessor=self._preprocess,
                        sublinear_tf=True,
                        max_df=0.95,
                    ),
                ),
                ("svm", LinearSVC(random_state=self.random_state)),
            ]
        )
        # Definicja przestrzeni hiperparametrow do przeszukiwania
        params: dict[str, Any] = {
            "tfidf__ngram_range": [(1, 1), (1, 2)],
            "tfidf__max_features": [20_000, 50_000, 100_000],
            "tfidf__min_df": [2, 5],
            "svm__C": loguniform(0.1, 10.0),
            "svm__class_weight": [None, "balanced"],
        }
        # Losowe przeszukiwanie hiperparametrow z walidacja krzyzowa i optymalizacja makro F1
        self.search = RandomizedSearchCV(
            pipeline,
            params,
            n_iter=self.n_iter,
            cv=self.cv,
            scoring="f1_macro",
            random_state=self.random_state,
            n_jobs=-1,
            verbose=1,
        )
        # Trenowanie modelu na zbiorze treningowym
        self.search.fit(list(train_ds["text"]), np.asarray(train_ds["label"]))
        # Zapisanie najlepszego znalezionego modelu
        self.model = self.search.best_estimator_

    def predict(self, ds) -> np.ndarray:
        if self.model is None:
            raise RuntimeError("Model is not fitted.")
        # Zwrocenie przewidywanych etykiet dla podanego zbioru danych
        return self.model.predict(list(ds["text"]))

    def save(self, path: str | Path) -> None:
        if self.model is None:
            raise RuntimeError("Model is not fitted.")

        path = Path(path)
        path.parent.mkdir(parents=True, exist_ok=True)
        # Serializacja modelu wraz z metadanymi do pliku
        joblib.dump(
            {
                "model": self.model,
                "label_names": self.label_names,
                "random_state": self.random_state,
                "remove_stopwords": self.remove_stopwords,
            },
            path,
        )

    @classmethod
    def load(cls, path: str | Path):
        # Wczytanie zserializowanego modelu i metadanych z pliku
        payload = joblib.load(path)
        # Odtworzenie instancji klasyfikatora z zapisanych parametrow
        clf = cls(
            payload["label_names"],
            payload["random_state"],
            remove_stopwords=payload["remove_stopwords"],
        )
        clf.model = payload["model"]
        return clf

    def _preprocess(self, text: str) -> str:
        # Zamiana tekstu na male litery
        text = text.lower()
        # Usuniecie znakow interpunkcyjnych i zastapienie ich spacjami
        text = re.sub(r"[^\w\s]", " ", text)
        # Usuniecie nadmiarowych bialych znakow
        text = re.sub(r"\s+", " ", text).strip()
        # Usuniecie slow stopu z tekstu
        if self.remove_stopwords:
            text = " ".join(
                token
                for token in text.split()
                if token not in ENGLISH_STOP_WORDS
            )
        return text
