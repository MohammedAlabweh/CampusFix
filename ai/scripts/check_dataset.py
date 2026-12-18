"""Checks descriptions.csv for mistakes before training.

Run from the repo root:  python ai/scripts/check_dataset.py
It stops with a clear message if something is wrong, otherwise prints a summary.
"""
import sys
from collections import Counter
from pathlib import Path

import pandas as pd

DATA = Path(__file__).resolve().parents[1] / "data" / "descriptions.csv"

CATEGORIES = {
    "plumbing_water", "heating_hot_water", "electrical_lighting",
    "kitchen_appliances", "doors_windows_locks", "furniture_fittings",
    "it_av", "cleaning_pests", "safety", "no_repair_needed",
}
PRIORITIES = {"emergency", "urgent", "routine", "none"}
AREAS = {"halls", "campus", "both"}
SOURCES = {"uwe_example", "survey", "generated", "own"}
COLUMNS = ["id", "text", "category", "priority", "area", "source", "group", "checked"]


def main() -> None:
    df = pd.read_csv(DATA)
    problems = []

    if list(df.columns) != COLUMNS:
        problems.append(f"columns should be {COLUMNS}, found {list(df.columns)}")
    else:
        if df["id"].duplicated().any():
            problems.append("some ids are used twice")
        if df["text"].isna().any() or (df["text"].str.strip() == "").any():
            problems.append("some rows have no text")
        dup_text = df["text"].str.lower().str.strip().duplicated(keep=False)
        if dup_text.any():
            problems.append(f"duplicate descriptions in rows {df.loc[dup_text, 'id'].tolist()}")
        for col, allowed in [("category", CATEGORIES), ("priority", PRIORITIES),
                             ("area", AREAS), ("source", SOURCES), ("checked", {"yes", "no"})]:
            bad = df.loc[~df[col].isin(allowed), "id"].tolist()
            if bad:
                problems.append(f"unknown {col} in rows {bad}")
        # "none" priority only makes sense when nothing needs fixing, and the other way round
        mismatch = (df["category"] == "no_repair_needed") != (df["priority"] == "none")
        if mismatch.any():
            problems.append(f"category/priority don't match in rows {df.loc[mismatch, 'id'].tolist()}")
        # every version of one fault should share the same labels
        for col in ["category", "priority"]:
            mixed = df.groupby("group")[col].nunique()
            if (mixed > 1).any():
                problems.append(f"groups with mixed {col}: {mixed[mixed > 1].index.tolist()}")

    if problems:
        print("Problems found:")
        for p in problems:
            print(" -", p)
        sys.exit(1)

    print(f"OK: {len(df)} descriptions in {df['group'].nunique()} fault groups")
    for col in ["priority", "category", "area", "source", "checked"]:
        print(f"\n{col}:")
        for value, n in Counter(df[col]).most_common():
            print(f"  {value:<22}{n:>4}  ({n / len(df):.0%})")


if __name__ == "__main__":
    main()
