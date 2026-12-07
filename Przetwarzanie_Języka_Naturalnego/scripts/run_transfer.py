from __future__ import annotations
import argparse
import json
import sys
from pathlib import Path
import pandas as pd
from datasets import DatasetDict

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from src.classifiers.distilbert import DistilBertClassifier
from src.classifiers.svm import TfidfSvmClassifier
from src.data import load_dataset
from src.eval.metrics import evaluate
from src.transfer.class_mapping import filter_ag_bbc_common
from src.utils.seeds import set_seed


def main() -> None:
    # Argumenty linii poleceń: zbiór źródłowy, zbiór docelowy, model i seed
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--source",
        required=True,
        choices=["ag_news", "bbc_news", "agnews", "bbc"],
    )
    parser.add_argument(
        "--target",
        required=True,
        choices=["ag_news", "bbc_news", "agnews", "bbc"],
    )
    parser.add_argument(
        "--model", required=True, choices=["svm", "distilbert"]
    )
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    set_seed(args.seed)

    # Załaduj zbiory i zostaw tylko wspólne klasy dla AG News oraz BBC News
    source = _norm(args.source)
    target = _norm(args.target)
    source_ds = _filtered_dataset(source, args.seed)
    target_ds = _filtered_dataset(target, args.seed)
    labels = ["business", "sport", "tech"]

    # Zapisz run jako np transfer_svm_ag_news_to_bbc_news_42
    out_dir = (
        Path("results")
        / f"transfer_{args.model}_{source}_to_{target}_{args.seed}"
    )
    out_dir.mkdir(parents=True, exist_ok=True)

    # Wybierz model do transferu: SVM albo DistilBERT
    if args.model == "svm":
        clf = TfidfSvmClassifier(
            labels, random_state=args.seed, n_iter=8, cv=3
        )
    else:
        # fp16=True: włącz trening w 16-bitowej precyzji zmiennoprzecinkowej
        # save_total_limit: liczba zachowywanych checkpointów modelu
        clf = DistilBertClassifier(
            labels,
            max_length=256,
            training_args={
                "output_dir": str(out_dir / "checkpoints"),
                "learning_rate": 2e-5,
                "per_device_train_batch_size": 8,
                "per_device_eval_batch_size": 8,
                "num_train_epochs": 2,
                "fp16": True,
                "save_total_limit": 1,
            },
        )

    # Trenuj na zbiorze źródłowym i testuj na zbiorze docelowym
    clf.fit(source_ds["train"], source_ds["validation"])
    y_pred = clf.predict(target_ds["test"])
    metrics = evaluate(target_ds["test"]["label"], y_pred, labels)

    # Zapisz predykcje, metryki i raport klasyfikacyjny
    pd.DataFrame(
        {"y_true": target_ds["test"]["label"], "y_pred": y_pred}
    ).to_csv(out_dir / "predictions.csv", index=False)
    (out_dir / "metrics.json").write_text(
        json.dumps(
            {k: v for k, v in metrics.items() if k != "classification_report"},
            indent=2,
        ),
        encoding="utf-8",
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


def _norm(name: str) -> str:
    return "ag_news" if name in {"ag", "agnews", "ag_news"} else "bbc_news"


def _filtered_dataset(name: str, seed: int) -> DatasetDict:
    ds = load_dataset(name, seed=seed)
    return DatasetDict(
        {
            split: filter_ag_bbc_common(part, name)[0]
            for split, part in ds.items()
        }
    )


if __name__ == "__main__":
    main()
