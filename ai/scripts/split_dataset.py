"""Splits descriptions.csv into train / validation / test files.

Run from the repo root:  python ai/scripts/split_dataset.py

- About 70% train, 15% validation, 15% test.
- Whole fault groups go to one split, so the test set never contains a
  reworded copy of something the model trained on.
- Priorities are kept roughly in the same proportions in every split.
- A fixed seed means the split is the same every time (repeatable results).
"""
from pathlib import Path

import pandas as pd
from sklearn.model_selection import StratifiedGroupKFold

DATA_DIR = Path(__file__).resolve().parents[1] / "data"
SEED = 42


def take_one_fold(df: pd.DataFrame, n_splits: int):
    """Return (rest, held_out): held_out is about 1/n_splits of the groups."""
    splitter = StratifiedGroupKFold(n_splits=n_splits, shuffle=True, random_state=SEED)
    rest_idx, held_idx = next(splitter.split(df, df["priority"], df["group"]))
    return df.iloc[rest_idx], df.iloc[held_idx]


def main() -> None:
    df = pd.read_csv(DATA_DIR / "descriptions.csv")

    rest, test = take_one_fold(df, n_splits=7)          # ~15% test
    train, val = take_one_fold(rest.reset_index(drop=True), n_splits=6)  # ~15% of total for validation

    out = DATA_DIR / "splits"
    out.mkdir(exist_ok=True)
    for name, part in [("train", train), ("val", val), ("test", test)]:
        part.sort_values("id").to_csv(out / f"{name}.csv", index=False)

    assert not set(train["group"]) & set(test["group"]), "group leaked into test"
    assert not set(val["group"]) & set(test["group"]), "group leaked into test"
    assert not set(train["group"]) & set(val["group"]), "group leaked into validation"

    print(f"{'split':<8}{'rows':>6}   emergency  urgent  routine  none")
    for name, part in [("train", train), ("val", val), ("test", test)]:
        c = part["priority"].value_counts()
        print(f"{name:<8}{len(part):>6}   {c.get('emergency', 0):>9}  {c.get('urgent', 0):>6}"
              f"  {c.get('routine', 0):>7}  {c.get('none', 0):>4}")


if __name__ == "__main__":
    main()
