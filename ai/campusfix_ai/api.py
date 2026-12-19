"""CampusFix AI service.

Run from the repo root:
    uvicorn campusfix_ai.api:app --reload --app-dir ai
Then open http://127.0.0.1:8000/docs to try it in the browser.
"""
from typing import Literal

from fastapi import FastAPI
from pydantic import BaseModel, Field

from .classifier import Classifier

app = FastAPI(
    title="CampusFix AI service",
    description="Classifies a UWE fault report into a category and repair priority, "
                "and says which team should handle it.",
    version="0.1.0",
)

classifier = Classifier()


class Report(BaseModel):
    text: str = Field(..., min_length=3, max_length=1000,
                      examples=["the oven in our kitchen won't turn on"])
    area: Literal["halls", "campus"] = Field(..., examples=["halls"])


class Result(BaseModel):
    text: str
    area: str
    category: str
    category_confidence: float
    priority: Literal["emergency", "urgent", "routine", "none"]
    priority_from_model: str
    priority_confidence: float
    rules_fired: list[str]
    team: str
    response_target: str
    needs_review: bool


@app.get("/health")
def health() -> dict:
    """Quick check that the service is running."""
    return {"status": "ok"}


@app.post("/classify", response_model=Result)
def classify(report: Report) -> dict:
    """Classify one fault description."""
    return classifier.classify(report.text, report.area).to_dict()
