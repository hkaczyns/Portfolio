from __future__ import annotations
import argparse
import json
import sys
from pathlib import Path
import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from src.classifiers.distilbert import DistilBertClassifier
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

    config = load_config(args.config)
    seed = args.seed
    set_seed(seed)

    # Zapisz run jako np distilbert_agnews_42, załaduj dane i zapisz konfigurację
    dataset_name = config["dataset"]
    ds = load_dataset(dataset_name, seed=seed)
    labels = label_names(ds)
    run_id = f"distilbert_{dataset_name}_{seed}"
    out_dir = Path("results") / run_id
    out_dir.mkdir(parents=True, exist_ok=True)
    save_config({**config, "seed": seed}, out_dir / "config.yaml")

    # warmup_steps: liczba kroków z liniowo rosnącą wartością współczynnika uczenia; "rozgrzewanie" modelu
    # weight_decay: współczynnik regularyzacji L2
    # fp16=True: włącz trening w 16-bitowej precyzji zmiennoprzecinkowej
    # save_total_limit: liczba zachowywanych checkpointów modelu
    # logging_steps: co ile kroków zapisywać logi
    # report_to: gdzie raportować logi ("none" / "wandb")

    training_args = {
        "output_dir": str(out_dir / "checkpoints"),
        "learning_rate": config.get("learning_rate", 2e-5),
        "per_device_train_batch_size": config.get("batch_size", 8),
        "per_device_eval_batch_size": config.get(
            "eval_batch_size", config.get("batch_size", 8)
        ),
        "num_train_epochs": config.get("num_train_epochs", 2),
        "warmup_steps": config.get("warmup_steps", 0.1),
        "weight_decay": config.get("weight_decay", 0.01),
        "fp16": config.get("fp16", True),
        "save_total_limit": 1,
        "logging_steps": 50,
        "report_to": config.get("report_to", "none"),
    }
    clf = DistilBertClassifier(
        labels,
        model_name=config.get("model_name", "distilbert-base-uncased"),
        max_length=config.get("max_length", 256),
        training_args=training_args,
    )

    # Pomiar czasu dla treningu i inferencji
    with Timer() as train_timer:
        clf.fit(ds["train"], ds["validation"])
    with Timer() as infer_timer:
        y_pred = clf.predict(ds["test"])

    metrics = evaluate(ds["test"]["label"], y_pred, labels)
    metrics["train_seconds"] = train_timer.elapsed
    metrics["inference_seconds"] = infer_timer.elapsed
    metrics["seconds_per_doc"] = seconds_per_item(
        infer_timer.elapsed, len(ds["test"])
    )

    # Zapisz model, macierz pomyłek, metryki i raport klasyfikacyjny
    clf.save(out_dir / "model")
    save_confusion_matrix(
        ds["test"]["label"], y_pred, labels, out_dir / "confusion.png"
    )
    _save_outputs(out_dir, ds["test"]["label"], y_pred, metrics)

    # Stratyfikowana próbka testu
    subset_n = config.get("test_subset_n", 1000)
    if len(ds["test"]) > subset_n:
        subset = stratified_subsample(ds["test"], total_n=subset_n, seed=seed)
        save_dataset_csv(
            subset,
            Path("results/subsamples")
            / f"{dataset_name}_test_{subset_n}_seed{seed}.csv",
        )
        subset_pred = clf.predict(subset)
        subset_metrics = evaluate(subset["label"], subset_pred, labels)
        _save_outputs(
            out_dir / f"test_{subset_n}",
            subset["label"],
            subset_pred,
            subset_metrics,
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


def _save_outputs(out_dir: Path, y_true, y_pred, metrics: dict) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    pd.DataFrame({"y_true": y_true, "y_pred": y_pred}).to_csv(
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


if __name__ == "__main__":
    main()
