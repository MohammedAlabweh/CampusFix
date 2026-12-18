# AI service

Python service that classifies a fault description into a category and a UWE repair priority.

Planned models, compared on the same test set:

1. Baseline: a simple text classifier (built for the PiP demo)
2. Fine-tuned model
3. General AI API (for comparison)

Safety rules force Emergency for keywords such as fire, flooding, gas or exposed wiring. Emergency recall is the key safety metric.

Folders:

- `data/`: labelled descriptions (see `data/README.md` for the format)
- `notebooks/`: experiments and evaluation
- `scripts/`: dataset checking and splitting
- `campusfix_ai/`: reusable code (safety rules now, the classifier service later)
- `models/`: saved trained models
- `results/`: scores and charts for the poster and report

## Baseline results (dataset v0.1, test set of 59 descriptions)

| Priority | Accuracy | Macro F1 | Emergency recall | Emergency precision |
| --- | --- | --- | --- | --- |
| Model only | 0.80 | 0.79 | 0.67 (6 of 9) | 0.75 |
| Model + safety rules | 0.83 | 0.82 | **1.00 (9 of 9)** | 0.75 |

Category accuracy: 0.63. Model: TF-IDF (words and word pairs) + logistic regression, chosen on the validation set. Full details in `notebooks/01_baseline_classifier.ipynb`.

These are early numbers on generated, unchecked data. Expect them to change.

## Running it

```
pip install -r ai/requirements.txt
python ai/scripts/split_dataset.py
jupyter notebook ai/notebooks/01_baseline_classifier.ipynb
```

In VS Code you can open the notebook directly and press **Run All**.
