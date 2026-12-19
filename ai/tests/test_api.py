"""End-to-end checks of the AI service: request in, decision out."""
import pytest
from fastapi.testclient import TestClient

from campusfix_ai.api import app

client = TestClient(app)


def classify(text, area="halls"):
    response = client.post("/classify", json={"text": text, "area": area})
    assert response.status_code == 200, response.text
    return response.json()


def test_health():
    assert client.get("/health").json() == {"status": "ok"}


def test_result_has_every_field():
    result = classify("the oven in our kitchen won't turn on")
    for field in ["category", "priority", "team", "response_target", "rules_fired", "needs_review"]:
        assert field in result


def test_gas_is_always_emergency():
    result = classify("i can smell gas near the cooker")
    assert result["priority"] == "emergency"
    assert result["response_target"] == "attend within 4 hours"
    assert "gas smell" in result["rules_fired"]


def test_halls_go_to_accommodation_and_campus_to_estates():
    assert classify("toilet is blocked", "halls")["team"] == "Accommodation Services"
    assert classify("toilet is blocked", "campus")["team"] == "Estates"


def test_no_repair_goes_to_help_assistant():
    result = classify("i forgot my uwe password and can't log in", "campus")
    assert result["category"] == "no_repair_needed"
    assert result["priority"] == "none"
    assert result["team"] == "Help assistant"


def test_emergency_is_never_sent_to_help_assistant():
    result = classify("water is pouring out of the computer room ceiling", "campus")
    assert result["priority"] == "emergency"
    assert result["team"] != "Help assistant"


@pytest.mark.parametrize("payload", [
    {"text": "", "area": "halls"},                 # empty text
    {"text": "oven broken", "area": "library"},    # unknown area
    {"area": "halls"},                             # missing text
])
def test_bad_requests_are_rejected(payload):
    assert client.post("/classify", json=payload).status_code == 422
