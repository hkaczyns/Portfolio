from __future__ import annotations
import re
from dataclasses import dataclass
from pathlib import Path
import numpy as np
import torch
from transformers import (
    AutoModelForCausalLM,
    AutoTokenizer,
    BitsAndBytesConfig,
)
from src.classifiers.base import BaseClassifier


# Pojedynczy przyklad few-shot z tekstem i etykieta
@dataclass
class FewShotExample:
    text: str
    label_text: str


class LlamaFewShotClassifier(BaseClassifier):
    name = "llama_fewshot"

    def __init__(
        self,
        label_names: list[str],
        model_name: str = "meta-llama/Llama-3.1-8B-Instruct",
        k_shot: int = 0,
        max_example_chars: int = 1600,
        max_text_chars: int = 3200,
        load_in_4bit: bool = True,
    ) -> None:
        self.label_names = label_names
        self.model_name = model_name
        self.k_shot = k_shot
        self.max_example_chars = max_example_chars
        self.max_text_chars = max_text_chars
        self.load_in_4bit = load_in_4bit
        self.examples: list[FewShotExample] = []
        self.unparseable_count = 0

        # Warunkowe przygotowanie konfiguracji kwantyzacji 4-bitowej
        quantization_config = None
        if load_in_4bit:
            quantization_config = BitsAndBytesConfig(
                load_in_4bit=True,
                bnb_4bit_compute_dtype=torch.float16,
                bnb_4bit_quant_type="nf4",
                bnb_4bit_use_double_quant=True,
            )

        # Wczytanie tokenizatora i ustawienie tokenu dopelnienia jesli nie jest zdefiniowany
        self.tokenizer = AutoTokenizer.from_pretrained(model_name)
        if self.tokenizer.pad_token_id is None:
            self.tokenizer.pad_token = self.tokenizer.eos_token

        # Wczytanie modelu z kwantyzacja i automatycznym przypisaniem do urzadzen
        self.model = AutoModelForCausalLM.from_pretrained(
            model_name,
            quantization_config=quantization_config,
            device_map="auto",
            dtype=torch.float16,
        )

    def fit(self, train_ds, val_ds=None) -> None:
        # Wyczyszczenie listy przykladow przed nowym dopasowaniem
        self.examples = []
        if self.k_shot <= 0:
            return

        # Zbieranie po k przykladow dla kazdej klasy z potasowanego zbioru treningowego
        for label_idx, label_name in enumerate(self.label_names):
            candidates = train_ds.filter(
                lambda row, label_idx=label_idx: row["label"] == label_idx
            )
            take = min(self.k_shot, len(candidates))
            for row in candidates.shuffle(seed=42).select(range(take)):
                self.examples.append(
                    FewShotExample(text=row["text"], label_text=label_name)
                )

    def predict(self, ds) -> np.ndarray:
        preds = []
        self.unparseable_count = 0

        for row in ds:
            # Budowanie promptu, generowanie odpowiedzi i parsowanie etykiety dla kazdego przykladu
            prompt = self._build_prompt(row["text"])
            generation = self._generate(prompt)
            parsed = self.parse_label(generation, self.label_names)

            # Przypisanie etykiety domyslnej gdy parsowanie sie nie powiedzie
            if parsed is None:
                self.unparseable_count += 1
                parsed = 0
            preds.append(parsed)
        return np.asarray(preds)

    def save(self, path: str | Path) -> None:
        # klasyfikator nie modyfikuje wag modelu
        raise NotImplementedError("No weights to save.")

    def _build_prompt(self, text: str) -> str:
        # Przygotowanie instrukcji systemowej z listą dostepnych klas
        labels = ", ".join(self.label_names)
        messages = [
            {
                "role": "system",
                "content": f"You are a text classification assistant. Given a text document, classify it into exactly one of the following categories: {labels}. Respond with only the category name, nothing else.",
            }
        ]

        # Dołączenie przykładów few-shot do treści wiadomości użytkownika
        user_parts = []
        for i, example in enumerate(self.examples, start=1):
            user_parts.append(
                f"Example {i}:\nText: {example.text[: self.max_example_chars]}\nCategory: {example.label_text}\n"
            )

        # Dołączenie docelowego tekstu do sklasyfikowania na końcu promptu
        user_parts.append(
            f"Now classify:\nText: {text[: self.max_text_chars]}\nCategory:"
        )
        messages.append({"role": "user", "content": "\n".join(user_parts)})

        # Zastosowanie szablonu czatu z dodaniem znacznika rozpoczecia odpowiedzi modelu
        return self.tokenizer.apply_chat_template(
            messages, tokenize=False, add_generation_prompt=True
        )

    def _generate(self, prompt: str) -> str:
        # Tokenizacja promptu i przeniesienie tensorow na urzadzenie modelu
        inputs = self.tokenizer(prompt, return_tensors="pt").to(
            self.model.device
        )

        # Generowanie odpowiedzi (bez obliczania gradientow i bez losowosci)
        with torch.no_grad():
            output = self.model.generate(
                **inputs,
                max_new_tokens=20,
                do_sample=False,
                temperature=0.0,
                pad_token_id=self.tokenizer.pad_token_id,
            )

        # Wyodrebnienie tylko nowo wygenerowanych tokenow i dekodowanie ich do tekstu
        new_tokens = output[0, inputs["input_ids"].shape[1] :]
        return self.tokenizer.decode(new_tokens, skip_special_tokens=True)

    @staticmethod
    def parse_label(generation: str, label_names: list[str]) -> int | None:
        # Normalizacja wygenerowanego tekstu i przygotowanie slownika etykieta-indeks
        text = generation.strip().lower()
        normalized = {
            label.lower(): idx for idx, label in enumerate(label_names)
        }

        # Sprawdzenie czy caly tekst odpowiedzi dokladnie pasuje do jednej z etykiet
        if text in normalized:
            return normalized[text]

        # Oczyszczenie poczatku odpowiedzi i szukanie etykiety jako podciagu
        head = re.sub(r"[^a-z0-9/+\s-]", " ", text[:60])
        for label, idx in normalized.items():
            if label in head:
                return idx

        return None
