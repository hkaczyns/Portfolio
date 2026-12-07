from __future__ import annotations
import argparse
import json
import sys
from pathlib import Path
import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from src.classifiers.llama_fewshot import LlamaFewShotClassifier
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

    # Załaduj dane i przygotuj stratyfikowaną próbkę testu
    dataset_name = config["dataset"]
    ds = load_dataset(dataset_name, seed=seed)
    labels = label_names(ds)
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

    # Zapisz run jako np llama_3shot_agnews_42 i zapisz konfigurację
    k_shot = config.get("k_shot", 0)
    run_id = f"llama_{k_shot}shot_{dataset_name}_{seed}"
    out_dir = Path("results") / run_id
    out_dir.mkdir(parents=True, exist_ok=True)
    save_config({**config, "seed": seed}, out_dir / "config.yaml")

    # k_shot: liczba przykładów na klasę dodawanych do promptu
    # max_example_chars / max_text_chars: maksymalna długość przykładów i klasyfikowanego tekstu
    # load_in_4bit=True: włącz kwantyzację modelu do 4 bitów
    clf = LlamaFewShotClassifier(
        labels,
        model_name=config.get(
            "model_name", "meta-llama/Llama-3.1-8B-Instruct"
        ),
        k_shot=k_shot,
        max_example_chars=config.get("max_example_chars", 1600),
        max_text_chars=config.get("max_text_chars", 3200),
        load_in_4bit=config.get("load_in_4bit", True),
    )

    # Wybierz przykłady few-shot z danych treningowych
    clf.fit(ds["train"])

    # Pomiar czasu dla inferencji
    with Timer() as infer_timer:
        y_pred = clf.predict(test_ds)
    metrics = evaluate(test_ds["label"], y_pred, labels)
    metrics["inference_seconds"] = infer_timer.elapsed
    metrics["seconds_per_doc"] = seconds_per_item(
        infer_timer.elapsed, len(test_ds)
    )
    metrics["unparseable_fraction"] = clf.unparseable_count / max(
        len(test_ds), 1
    )

    # Zapisz macierz pomyłek, predykcje, metryki i raport klasyfikacyjny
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
