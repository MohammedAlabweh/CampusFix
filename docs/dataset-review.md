# Dataset review guide

The first version of the dataset (`ai/data/descriptions.csv`, 408 rows) was generated as a starting point. Before any results go in the report, every row needs a human check. This is also what makes the labels defensible in the viva.

## How to review

1. Open `ai/data/descriptions.csv` in Excel or Numbers. Rows are ordered by fault group, so similar sentences sit together.
2. For each row, read the text and ask:
   - **Would a UWE student really write this?** If not, reword it or delete it.
   - **Is the category right?**
   - **Is the priority right**, using the table in `ai/data/README.md`?
3. If you change a label, change it for every row in the same `group`.
4. Set `checked` to `yes`.
5. Run `python ai/scripts/check_dataset.py` to catch typos in labels.

About 20–30 minutes per 100 rows.

## Decisions worth a second look

These were judgement calls. Agree or change them, and note your reasoning in the diary, since it is good material for the report:

- Pests (mice, bed bugs) as **urgent**: not in UWE's list
- Smoke alarm beeping as **urgent**, not routine
- One broken projector or PC as **routine**, even just before a lecture
- Broken paving as **routine**: UWE lists external footpaths as routine, even though it is a trip hazard
- "Locked out of my room" as **no repair needed**: halls reception handles it, not maintenance

## Making it stronger

- Add **real descriptions**: ask flatmates or coursemates to write how they would report 5 faults (a short anonymous form), `source = survey`
- Add your **own** experiences, `source = own`
- Ask David whether UWE Accommodation could share anonymised past repair requests (`source = uwe_example`). This may need ethics approval
- Target: about 1,000 rows by the final report, with fewer than half `generated`

## Limitation to state in the report

Generated text tends to be cleaner and more similar than real reports, so accuracy on this data will probably be higher than in real use. The test set should include as many real (`survey`, `own`) descriptions as possible.
