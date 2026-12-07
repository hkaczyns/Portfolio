from __future__ import annotations
import argparse
import json
import sys
from pathlib import Path
import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from src.data import load_dataset, stratified_subsample
from src.data.splits import save_dataset_csv
from src.data.unified import label_names
from src.eval.confusion import save_confusion_matrix
from src.eval.cost import Timer, seconds_per_item
from src.eval.metrics import evaluate
from src.utils.config import load_config, save_config
from src.utils.seeds import set_seed


def main() -> None:
    # Argumenty linii poleceń: config (ścieżka do pliku yaml z konfiguracją) i seed
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", required=True)
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    from src.classifiers.llama_lora import LlamaLoraTrainer

    config = load_config(args.config)
    seed = args.seed
    set_seed(seed)

    # Załaduj dane i przygotuj stratyfikowane próbki treningu oraz testu
    dataset_name = config["dataset"]
    ds = load_dataset(dataset_name, seed=seed)
    labels = label_names(ds)
    train_subset = stratified_subsample(
        ds["train"], total_n=config.get("train_subset_n", 1000), seed=seed
    )
    subset_n = config.get("test_subset_n", 1000)
    test_ds = (
        ds["test"]
        if len(ds["test"]) <= subset_n
        else stratified_subsample(ds["test"], total_n=subset_n, seed=seed)
    )
    save_dataset_csv(
        test_ds,
        Path("results/subsamples")
        / f"{dataset_name}_test_{min(subset_n, len(test_ds))}_seed{seed}.csv",
    )

    # Zapisz run jako np llama_lora_agnews_42 i zapisz konfigurację
    out_dir = Path("results") / f"llama_lora_{dataset_name}_{seed}"
    out_dir.mkdir(parents=True, exist_ok=True)
    save_config({**config, "seed": seed}, out_dir / "config.yaml")

    # max_seq_length: maksymalna długość sekwencji podczas treningu
    # max_text_chars: maksymalna długość klasyfikowanego tekstu w prompcie
    trainer = LlamaLoraTrainer(
        labels,
        model_name=config.get(
            "model_name", "meta-llama/Llama-3.1-8B-Instruct"
        ),
        max_seq_length=config.get("max_seq_length", 1024),
        max_text_chars=config.get("max_text_chars", 3200),
    )

    # gradient_accumulation_steps: liczba kroków akumulacji gradientu
    # warmup_steps: liczba kroków z liniowo rosnącą wartością współczynnika uczenia
    # optim: optymalizator używany podczas treningu
    # fp16=True: włącz trening w 16-bitowej precyzji zmiennoprzecinkowej
    # report_to: gdzie raportować logi ("none" / "wandb")
    training_args = {
        "learning_rate": config.get("learning_rate", 2e-4),
        "num_train_epochs": config.get("num_train_epochs", 1),
        "per_device_train_batch_size": config.get("batch_size", 1),
        "gradient_accumulation_steps": config.get(
            "gradient_accumulation_steps", 8
        ),
        "warmup_steps": config.get("warmup_steps", 0.05),
        "lr_scheduler_type": config.get("lr_scheduler_type", "cosine"),
        "optim": config.get("optim", "paged_adamw_8bit"),
        "fp16": config.get("fp16", True),
        "logging_steps": 20,
        "save_strategy": "epoch",
        "report_to": config.get("report_to", "none"),
    }

    # Pomiar czasu dla treningu i inferencji
    with Timer() as train_timer:
        trainer.train(train_subset, out_dir / "adapter", training_args)

    with Timer() as infer_timer:
        y_pred = trainer.predict(test_ds)

    metrics = evaluate(test_ds["label"], y_pred, labels)
    metrics["train_seconds"] = train_timer.elapsed
    metrics["inference_seconds"] = infer_timer.elapsed
    metrics["seconds_per_doc"] = seconds_per_item(
        infer_timer.elapsed, len(test_ds)
    )
    metrics["unparseable_fraction"] = trainer.unparseable_count / max(
        len(test_ds), 1
    )

    # Zapisz adapter LoRA, macierz pomyłek, predykcje, metryki i raport klasyfikacyjny
    save_confusion_matrix(
        test_ds["label"], y_pred, labels, out_dir / "confusion.png"
    )
    pd.DataFrame({"y_true": test_ds["label"], "y_pred": y_pred}).to_csv(
        out_dir / "predictions.csv", index=False
    )
    serializable = {
        k: v for k, v in metrics.items() if k != "classification_report"
    }
    (out_dir / "metrics.json").write_text(
        json.dumps(serializable, indent=2), encoding="utf-8"
    )
    (out_dir / "classification_report.txt").write_text(
        metrics["classification_report"], encoding="utf-8"
    )
    print(
        json.dumps(
            {
                k: v
                for k, v in metrics.items()
                if not isinstance(v, (dict, str))
            },
            indent=2,
        )
    )


if __name__ == "__main__":
    main()
