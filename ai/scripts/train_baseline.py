"""Trains the baseline model and saves it to ai/models/baseline.joblib.

Same model and settings as the notebook (read from results/baseline_results.json),
so the API can be set up without opening the notebook.

Run from the repo root:  python ai/scripts/train_baseline.py
"""
import json
from pathlib import Path

import joblib
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline
from sklearn.svm import LinearSVC

AI_DIR = Path(__file__).resolve().parents[1]


def build(model_name: str, C: float):
    clf = (LogisticRegression(C=C, max_iter=5000, class_weight="balanced")
           if model_name == "logistic_regression"
           else LinearSVC(C=C, class_weight="balanced"))
    return make_pipeline(TfidfVectorizer(ngram_range=(1, 2), sublinear_tf=True), clf)


def main() -> None:
    settings = json.loads((AI_DIR / "results" / "baseline_results.json").read_text())["chosen_settings"]
    splits = AI_DIR / "data" / "splits"
    data = pd.concat([pd.read_csv(splits / "train.csv"), pd.read_csv(splits / "val.csv")])

    models = {}
    for s in settings:
        models[s["target"]] = build(s["model"], s["C"]).fit(data.text, data[s["target"]])
        print(f"trained {s['target']}: {s['model']} (C={s['C']})")

    out = AI_DIR / "models"
    out.mkdir(exist_ok=True)
    joblib.dump(models, out / "baseline.joblib")
    print(f"saved {out / 'baseline.joblib'}")


if __name__ == "__main__":
    main()
