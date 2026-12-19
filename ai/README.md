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
- `campusfix_ai/`: the AI service: `safety_rules.py`, `classifier.py` (model + rules + routing) and `api.py` (FastAPI)
- `tests/`: automated tests (`python -m pytest ai`)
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


## AI service (API)

```
python ai/scripts/train_baseline.py                 # only if ai/models/baseline.joblib is missing
uvicorn campusfix_ai.api:app --reload --app-dir ai
```

Open http://127.0.0.1:8000/docs, choose **POST /classify → Try it out**, and send:

```json
{"text": "the oven in our kitchen won't turn on", "area": "halls"}
```

Reply:

| Field | Meaning |
| --- | --- |
| `category`, `priority` | The final decision (after safety rules) |
| `priority_from_model` | What the model said before the rules |
| `rules_fired` | Which safety rules forced Emergency, if any |
| `team` | Accommodation Services (halls), Estates (campus) or Help assistant (no repair) |
| `response_target` | UWE's target, e.g. "attend within 8 hours" |
| `needs_review` | `true` when the model is unsure (confidence below 0.40) and no rule fired, so a person should check |

Consistency rules: an emergency is never sent to the help assistant, and a repair category never gets priority `none`.

Tests: `python -m pytest ai` (23 tests: safety rules, routing, emergencies, bad input).
