"""Safety rules must catch clear danger and ignore look-alike wording."""
import pytest

from campusfix_ai import safety_rules


@pytest.mark.parametrize("text", [
    "i can smell gas in the kitchen",
    "the socket sparked and there's a burning smell",
    "burst pipe under the sink",
    "water is pouring through the ceiling",
    "someone is stuck in the lift",
    "there are exposed wires hanging from the wall",
    "no water at all in the flat",
    "part of the ceiling collapsed",
])
def test_danger_is_caught(text):
    assert safety_rules.check(text), f"should be flagged: {text}"
    assert safety_rules.apply(text, "routine")[0] == "emergency"


@pytest.mark.parametrize("text", [
    "my amazon fire stick won't connect",
    "the fire door squeaks when it opens",
    "getting a flood of junk emails",
    "the lift isn't working today",
    "my desk chair is broken",
])
def test_look_alikes_are_ignored(text):
    assert safety_rules.check(text) == []


def test_no_rule_keeps_model_priority():
    assert safety_rules.apply("the curtain rail fell down", "routine") == ("routine", [])
