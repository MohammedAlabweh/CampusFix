"""Turns a fault description into a CampusFix decision.

This is the piece the API (and later the app) uses. It combines:
1. the trained model (category + priority), saved by the notebook
2. the safety rules (force Emergency for clear danger)
3. routing (which team gets the report) and UWE's response targets
"""
from dataclasses import dataclass, asdict
from pathlib import Path

import joblib

from . import safety_rules

MODEL_PATH = Path(__file__).resolve().parents[1] / "models" / "baseline.joblib"

# UWE repairs service standards (UWE Bristol, n.d.)
RESPONSE_TARGET = {
    "emergency": "attend within 4 hours",
    "urgent": "attend within 8 hours",
    "routine": "within 7 days",
    "none": "no repair needed",
}

# Below this, a person should check the AI's answer before it is trusted.
LOW_CONFIDENCE = 0.40


@dataclass
class Decision:
    text: str
    area: str
    category: str
    category_confidence: float
    priority: str
    priority_from_model: str
    priority_confidence: float
    rules_fired: list[str]
    team: str
    response_target: str
    needs_review: bool

    def to_dict(self) -> dict:
        return asdict(self)


def route(category: str, area: str) -> str:
    """Decide who should deal with the report."""
    if category == "no_repair_needed":
        return "Help assistant"
    if area == "halls":
        return "Accommodation Services"
    return "Estates"


class Classifier:
    def __init__(self, model_path: Path = MODEL_PATH):
        if not model_path.exists():
            raise FileNotFoundError(
                f"No trained model at {model_path}. "
                "Run ai/notebooks/01_baseline_classifier.ipynb or "
                "python ai/scripts/train_baseline.py first."
            )
        self.models = joblib.load(model_path)

    def _predict(self, target: str, text: str) -> tuple[str, float]:
        model = self.models[target]
        label = model.predict([text])[0]
        confidence = float(model.predict_proba([text]).max()) if hasattr(model, "predict_proba") else 1.0
        return str(label), round(confidence, 2)

    def classify(self, text: str, area: str) -> Decision:
        text = text.strip()
        category, category_conf = self._predict("category", text)
        model_priority, priority_conf = self._predict("priority", text)
        priority, fired = safety_rules.apply(text, model_priority)

        # Keep the two answers consistent with each other.
        if priority == "emergency" and category == "no_repair_needed":
            category = "safety"            # danger always needs a repair team
        if category == "no_repair_needed":
            priority = "none"
        elif priority == "none":
            priority = "routine"           # a repair category can't have "no repair" priority

        needs_review = not fired and min(category_conf, priority_conf) < LOW_CONFIDENCE
        return Decision(
            text=text,
            area=area,
            category=category,
            category_confidence=category_conf,
            priority=priority,
            priority_from_model=model_priority,
            priority_confidence=priority_conf,
            rules_fired=fired,
            team=route(category, area),
            response_target=RESPONSE_TARGET[priority],
            needs_review=needs_review,
        )
