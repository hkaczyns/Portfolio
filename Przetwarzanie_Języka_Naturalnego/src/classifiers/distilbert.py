from __future__ import annotations
from pathlib import Path
from typing import Any
import numpy as np
from transformers import (
    AutoModelForSequenceClassification,
    AutoTokenizer,
    DataCollatorWithPadding,
    EarlyStoppingCallback,
    Trainer,
    TrainingArguments,
)
from src.classifiers.base import BaseClassifier
from src.eval.metrics import evaluate


class DistilBertClassifier(BaseClassifier):
    name = "distilbert"

    def __init__(
        self,
        label_names: list[str],
        model_name: str = "distilbert-base-uncased",
        max_length: int = 256,
        training_args: dict[str, Any] | None = None,
    ) -> None:
        self.label_names = label_names
        self.model_name = model_name
        self.max_length = max_length
        self.training_args = training_args or {}

        # Wczytanie tokenizatora
        self.tokenizer = AutoTokenizer.from_pretrained(model_name)

        # Wczytanie modelu klasyfikacyjnego
        self.model = AutoModelForSequenceClassification.from_pretrained(
            model_name,
            num_labels=len(label_names),
            id2label={i: label for i, label in enumerate(label_names)},
            label2id={label: i for i, label in enumerate(label_names)},
        )

        self.trainer: Trainer | None = None

    def fit(self, train_ds, val_ds=None) -> None:
        # Tokenizacja zbiorow treningowego i walidacyjnego
        tokenized_train = self._tokenize_dataset(train_ds)
        tokenized_val = (
            self._tokenize_dataset(val_ds) if val_ds is not None else None
        )

        # Pobranie katalogu wyjsciowego
        output_dir = self.training_args.pop(
            "output_dir", "results/distilbert_tmp"
        )

        # Konfiguracja treningu dla Trainer
        args = TrainingArguments(
            output_dir=output_dir,
            eval_strategy="epoch" if tokenized_val is not None else "no",
            save_strategy="epoch" if tokenized_val is not None else "no",
            load_best_model_at_end=tokenized_val is not None,
            metric_for_best_model="macro_f1",
            greater_is_better=True,
            report_to=self.training_args.pop("report_to", "none"),
            **self.training_args,
        )

        # Dodanie wczesnego zatrzymania (jeśli dostepny jest zbior walidacyjny)
        callbacks = (
            [EarlyStoppingCallback(early_stopping_patience=1)]
            if tokenized_val is not None
            else []
        )

        # Inicjalizacja trenera z modelem, danymi, dodawaniem paddingu i funkcją metryk
        self.trainer = Trainer(
            model=self.model,
            args=args,
            train_dataset=tokenized_train,
            eval_dataset=tokenized_val,
            processing_class=self.tokenizer,
            data_collator=DataCollatorWithPadding(self.tokenizer),
            compute_metrics=self._compute_metrics,
            callbacks=callbacks,
        )

        self.trainer.train()

    def predict(self, ds) -> np.ndarray:
        if self.trainer is None:
            self.trainer = Trainer(
                model=self.model,
                processing_class=self.tokenizer,
                data_collator=DataCollatorWithPadding(self.tokenizer),
            )

        # Tokenizacja danych wejsciowych i uruchomienie predykcji
        tokenized = self._tokenize_dataset(ds)
        output = self.trainer.predict(tokenized)

        # Zwrocenie indeksow klas o najwyzszym prawdopodobienstwie
        return np.argmax(output.predictions, axis=1)

    def save(self, path: str | Path) -> None:
        path = Path(path)
        path.mkdir(parents=True, exist_ok=True)
        self.model.save_pretrained(path)
        self.tokenizer.save_pretrained(path)

    @classmethod
    def load(cls, path: str | Path, label_names: list[str] | None = None):
        # Wczytanie modelu i tokenizatora z podanej sciezki
        path = Path(path)
        model = AutoModelForSequenceClassification.from_pretrained(path)
        tokenizer = AutoTokenizer.from_pretrained(path)

        # Odczytanie nazw klas z konfiguracji modelu jesli nie zostaly podane jawnie
        if label_names is None:
            label_names = [
                model.config.id2label[i]
                for i in range(model.config.num_labels)
            ]

        # Reczne zbudowanie instancji klasyfikatora z wczytanymi komponentami
        clf = cls.__new__(cls)
        clf.label_names = label_names
        clf.model_name = str(path)
        clf.max_length = getattr(tokenizer, "model_max_length", 512)
        clf.training_args = {}
        clf.tokenizer = tokenizer
        clf.model = model
        clf.trainer = None
        return clf

    def _tokenize_dataset(self, ds):
        # Kolumny do zachowania po tokenizacji
        keep = {"input_ids", "attention_mask", "label"}

        # Tokenizacja tekstów wsadowo z obcinaniem do maksymalnej długości
        def tokenize(batch):
            return self.tokenizer(
                batch["text"], truncation=True, max_length=self.max_length
            )

        # Usuniecie kolumn nieuzywanych podczas trenowania lub predykcji
        tokenized = ds.map(tokenize, batched=True)
        remove_cols = [
            col for col in tokenized.column_names if col not in keep
        ]
        return tokenized.remove_columns(remove_cols)

    def _compute_metrics(self, pred):
        # Wyznaczenie przewidywanych etykiet jako indeksow o najwyzszym wyniku
        y_pred = np.argmax(pred.predictions, axis=1)

        # Obliczenie dokladnosci oraz wartosci F1 makro i wazonego na podstawie wynikow ewaluacji
        metrics = evaluate(pred.label_ids, y_pred, self.label_names)
        return {
            "accuracy": metrics["accuracy"],
            "macro_f1": metrics["macro_f1"],
            "weighted_f1": metrics["weighted_f1"],
        }
