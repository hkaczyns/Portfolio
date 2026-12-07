from __future__ import annotations
from pathlib import Path
from typing import Any
import numpy as np
import torch
from datasets import Dataset
from peft import LoraConfig, get_peft_model, prepare_model_for_kbit_training
from transformers import (
    AutoModelForCausalLM,
    AutoTokenizer,
    BitsAndBytesConfig,
    Trainer,
    TrainingArguments,
)
from src.classifiers.llama_fewshot import LlamaFewShotClassifier


# Dostrajanie modelu Llama z wykorzystaniem techniki LoRA
class LlamaLoraTrainer:

    def __init__(
        self,
        label_names: list[str],
        model_name: str = "meta-llama/Llama-3.1-8B-Instruct",
        max_seq_length: int = 1024,
        max_text_chars: int = 3200,
    ) -> None:
        self.label_names = label_names
        self.model_name = model_name
        self.max_seq_length = max_seq_length
        self.max_text_chars = max_text_chars
        self.unparseable_count = 0

        self.tokenizer = AutoTokenizer.from_pretrained(model_name)
        if self.tokenizer.pad_token is None:
            self.tokenizer.pad_token = self.tokenizer.eos_token

        # Konfiguracja kwantyzacji 4-bitowej w formacie NF4 z podwojnym kwantyzowaniem
        quantization_config = BitsAndBytesConfig(
            load_in_4bit=True,
            bnb_4bit_compute_dtype=torch.float16,
            bnb_4bit_quant_type="nf4",
            bnb_4bit_use_double_quant=True,
        )

        # Wczytanie bazowego modelu z kwantyzacja
        base_model = AutoModelForCausalLM.from_pretrained(
            model_name,
            quantization_config=quantization_config,
            device_map="auto",
            dtype=torch.float16,
        )

        # Przygotowanie modelu do trenowania z kwantyzacja k-bitowa
        base_model = prepare_model_for_kbit_training(base_model)

        # Konfiguracja adapterow LoRA z okresleniem docelowych warstw i parametrow regularyzacji
        lora_config = LoraConfig(
            r=16,
            lora_alpha=32,
            target_modules=["q_proj", "k_proj", "v_proj", "o_proj"],
            lora_dropout=0.05,
            bias="none",
            task_type="CAUSAL_LM",
        )

        # Dolaczenie adapterow LoRA do modelu bazowego
        self.model = get_peft_model(base_model, lora_config)

    def train(
        self,
        train_ds: Dataset,
        output_dir: str | Path,
        training_args: dict[str, Any],
    ) -> None:
        # Tokenizacja i formatowanie calego zbioru treningowego
        tokenized = train_ds.map(
            self._format_and_tokenize, remove_columns=train_ds.column_names
        )

        # Utworzenie obiektu argumentow trenowania na podstawie przekazanej konfiguracji
        args = TrainingArguments(
            output_dir=str(output_dir),
            report_to=training_args.pop("report_to", "none"),
            **training_args,
        )

        # Inicjalizacja trenera z modelem, argumentami i przetworzonym zbiorem danych
        trainer = Trainer(
            model=self.model,
            args=args,
            train_dataset=tokenized,
            processing_class=self.tokenizer,
        )

        # Uruchomienie procesu trenowania
        trainer.train()

        # Zapisanie wytrenowanego modelu i tokenizatora do katalogu wyjsciowego
        self.model.save_pretrained(output_dir)
        self.tokenizer.save_pretrained(output_dir)

    def predict(self, ds: Dataset) -> np.ndarray:
        preds = []
        # Zerowanie licznika nieparseowalnych odpowiedzi przed predykcja
        self.unparseable_count = 0
        # Przelaczenie modelu w tryb ewaluacji
        self.model.eval()

        for row in ds:
            # Budowanie promptu i generowanie odpowiedzi modelu dla pojedynczego przykladu
            prompt = self._build_prompt(row["text"])
            generation = self._generate(prompt)

            # Parsowanie wygenerowanej odpowiedzi na indeks etykiety
            parsed = LlamaFewShotClassifier.parse_label(
                generation, self.label_names
            )

            # Przypisanie etykiety domyslnej w przypadku niepowodzenia parsowania
            if parsed is None:
                self.unparseable_count += 1
                parsed = 0
            preds.append(parsed)

        return np.asarray(preds)

    def _format_and_tokenize(self, row):
        # Przygotowanie listy etykiet jako tekstu i budowanie szablonu konwersacji
        labels = ", ".join(self.label_names)
        messages = [
            {
                "role": "system",
                "content": f"You are a text classification assistant. Classify the document into one of: {labels}.",
            },
            {"role": "user", "content": f"Text: {row['text']}"},
            {"role": "assistant", "content": row["label_text"]},
        ]

        # Zastosowanie szablonu czatu i tokenizacja z obcinaniem do maksymalnej dlugosci
        text = self.tokenizer.apply_chat_template(messages, tokenize=False)
        tokenized = self.tokenizer(
            text,
            truncation=True,
            max_length=self.max_seq_length,
            padding="max_length",
        )

        # Skopiowanie identyfikatorow tokenow jako etykiet do obliczania straty
        tokenized["labels"] = tokenized["input_ids"].copy()
        return tokenized

    def _build_prompt(self, text: str) -> str:
        # Zbudowanie promptu klasyfikacyjnego z instrukcja systemowa i przyciętym tekstem
        labels = ", ".join(self.label_names)
        messages = [
            {
                "role": "system",
                "content": f"You are a text classification assistant. Given a text document, classify it into exactly one of the following categories: {labels}. Respond with only the category name, nothing else.",
            },
            {
                "role": "user",
                "content": f"Text: {text[: self.max_text_chars]}\nCategory:",
            },
        ]

        # Zastosowanie szablonu czatu z dodaniem znacznika rozpoczecia odpowiedzi modelu
        return self.tokenizer.apply_chat_template(
            messages, tokenize=False, add_generation_prompt=True
        )

    def _generate(self, prompt: str) -> str:
        # Tokenizacja promptu i przeniesienie tensorow na urzadzenie modelu
        inputs = self.tokenizer(prompt, return_tensors="pt").to(
            self.model.device
        )

        # Generowanie odpowiedzi bez obliczania gradientow i bez losowosci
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
