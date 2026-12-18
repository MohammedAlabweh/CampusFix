"""Safety rules that force a report to Emergency.

The model can miss emergencies, and missing one is far worse than
over-reacting. These rules catch clear danger phrases and always win
over the model's prediction.

Each rule is a regular expression plus a short reason, so staff (and the
report) can see *why* a report was escalated. Patterns are written to
avoid common false alarms, e.g. "fire stick", "fire door squeaks" or
"a flood of emails" do not match.
"""
import re
from dataclasses import dataclass


@dataclass(frozen=True)
class Rule:
    name: str
    pattern: re.Pattern


def _r(name: str, regex: str) -> Rule:
    return Rule(name, re.compile(regex, re.IGNORECASE))


RULES = [
    # Gas
    _r("gas smell", r"\b(smell(s|ing)? (of )?gas|gas (smell|leak))\b"),
    # Fire, smoke, burning
    _r("smoke or burning", r"\b(smoke (is )?(coming|pouring)|smoking\b|burning smell|smell(s)? (of |like )?burning)"),
    _r("sparking", r"\bspark(s|ing|ed)?\b"),
    # Electrical danger
    _r("exposed wiring", r"\b(bare|exposed|live|hanging) (electrical )?(wires?|cables?)\b|\bwires? (are )?hanging\b|\b(wires|cables) down\b|\bpulled down\b.*\b(wires|cables)\b"),
    _r("electric shock", r"\b(electric )?shock\b"),
    _r("water near electrics", r"\b(water|leak\w*|wet|dripping)\b.*\b(socket|sockets|fuse ?box|consumer unit|light (fitting|switch))\b"),
    _r("total power loss", r"\b(all|whole|entire)\b.*\b(power|electricity)\b.*\b(off|gone|out|cut)\b|\bpower cut\b|\bno electricity\b"),
    # Water
    _r("flooding", r"\bflood(s|ing|ed)?\b(?! of)|\boverflowing\b.*\b(floor|corridor|room)\b|\bwater\b.*\ball over\b.*\bfloor\b"),
    _r("burst pipe", r"\bburst\b"),
    _r("major leak", r"\b(pouring|gushing|spraying|massive leak|big leak)\b"),
    _r("no water at all", r"\bno water (at all|supply)\b|\bzero water\b|\bno water supply\b"),
    # Lifts and structure
    _r("trapped in lift", r"\b(stuck|trapped)\b.*\blift\b|\blift\b.*\b(stuck|trapped|inside)\b"),
    _r("collapse", r"\bceiling (has )?(collapsed|fallen in|fell in)\b|\b(part|piece|chunk) of (the )?ceiling\b|\bceiling\b.*\bcollapsed\b"),
    _r("broken glass", r"\b(smashed|shattered)\b|\bbroken glass\b"),
    _r("fall risk", r"\b(railing|balcony)\b.*\b(loose|hanging|could fall)\b"),
    # Security
    _r("cannot secure", r"\b(break[- ]in|forced open|kicked in)\b"),
]


def check(text: str) -> list[str]:
    """Return the names of every safety rule the text triggers (empty if none)."""
    return [rule.name for rule in RULES if rule.pattern.search(text)]


def apply(text: str, predicted_priority: str) -> tuple[str, list[str]]:
    """Return the final priority and the rules that fired.

    If any rule fires the priority becomes 'emergency', whatever the model said.
    """
    fired = check(text)
    return ("emergency" if fired else predicted_priority), fired
