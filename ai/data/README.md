# Labelled data

Target: about 1,000 labelled fault descriptions (300 to 500 by late December for the PiP proof of concept).

## Format

One CSV file, `descriptions.csv`, one row per description:

| Column | Meaning | Example |
| --- | --- | --- |
| `id` | Unique number | `1` |
| `text` | The fault description, as a student would write it | `the oven in our kitchen won't turn on` |
| `category` | One of the categories below | `kitchen_appliances` |
| `priority` | `emergency`, `urgent`, `routine` or `none` | `urgent` |
| `area` | `halls`, `campus` or `both` | `halls` |
| `source` | Where it came from: `uwe_example`, `survey`, `generated` or `own` | `own` |
| `group` | Number shared by every version of the same fault | `12` |
| `checked` | `yes` once a person has read and agreed with the labels | `no` |

## Categories

`plumbing_water`, `heating_hot_water`, `electrical_lighting`, `kitchen_appliances`, `doors_windows_locks`, `furniture_fittings`, `it_av`, `cleaning_pests`, `safety`, `no_repair_needed`

## Priorities

Based on UWE's repairs service standards (UWE Bristol, n.d.):

- `emergency`: attend within 4 hours. Serious flooding and leaks, loss of all water, lift failure with people trapped, complete loss of electricity, hazards to immediate safety
- `urgent`: attend within 8 hours. No hot water, no heating, blocked toilets and drains, faulty door locks, faults with cooking, fridge and sanitary appliances
- `routine`: within 7 days. Minor door and window repairs, slow drains, minor slow leaks, minor building, furniture and fitting repairs, door frames, external areas such as footpaths
- `none`: no repair needed (the help assistant answers instead)

### Labelling decisions not covered by UWE's list

UWE's standards are written for halls. These rules extend them, and are written down so labelling stays consistent:

| Case | Priority | Reason |
| --- | --- | --- |
| Sparking socket, burning smell, exposed or wet wiring, gas smell, smoke from an appliance | emergency | Hazard to immediate safety |
| Broken glass, ceiling collapse, loose railing that someone could fall from | emergency | Hazard to immediate safety |
| Flat or building door that cannot be secured after a break-in | emergency | Residents' immediate safety |
| Smoke or CO alarm fault, fire door not closing, blocked fire exit, emergency lighting out | urgent | Safety equipment, not yet an immediate hazard |
| Only lift out of order (step-free access lost) | urgent | Accessibility |
| Rodents, cockroaches, bed bugs | urgent | Health risk |
| Slippery spill in a busy area | urgent | Slip risk |
| Whole-building wifi down; all lab PCs down before an assessment | urgent | Affects many students at once |
| Single PC, projector, printer, wifi in one room | routine | Minor; IT/AV on campus |
| Mould, ants, flies, overflowing bins | routine | Not immediately harmful |
| Locked out, lost card, password, noise, parcels | none | Not a repair; handled by reception, IT or the help assistant |

Campus buildings use the same scale, since Estates' own targets are not published.

## Current dataset (version 0.1, December 2026)

- 408 descriptions in 182 fault groups, all `source = generated` and `checked = no`
- Written to cover every category and priority, including short and messy text ("blocked loo", "flood!!") and misleading words ("fire stick", "flood of emails")
- Priorities: routine 49%, urgent 24%, emergency 15%, none 13%
- Every row must be read and marked `checked = yes` before it is used for the final results. See `docs/dataset-review.md`

## Scripts

Run from the repo root:

```
pip install -r ai/requirements.txt
python ai/scripts/check_dataset.py   # finds labelling mistakes and prints a summary
python ai/scripts/split_dataset.py   # writes data/splits/train.csv, val.csv, test.csv
```

The split keeps whole fault groups together (about 70/15/15) with a fixed seed, so results can be repeated.

## Rules

- No personal information in any description
- Generated descriptions are checked and labelled by hand
- Descriptions about the same fault stay in the same train, validation or test split
