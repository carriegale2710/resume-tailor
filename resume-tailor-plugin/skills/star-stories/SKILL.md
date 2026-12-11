---
name: star-stories
description: Write and update STAR stories in resume/stories.md from the master resume and the user's answers, to fill gaps in the story bank or answer a list of behavioural questions. Use when the user asks to write, add, fill or review STAR stories or the story bank, pastes behavioural interview questions, or when interview-prep or selection-criteria finds no story that fits.
argument-hint: "[behavioural questions, or leave empty to fill gaps]"
---

# STAR stories

Every fact in a story comes from `resume/master-resume.md` or a confirmed user answer. Write to `resume/` only after the user confirms.

Template: `../master-resume/templates/stories-template.md`. Interview method: `../master-resume/references/gap-interview.md`.

## Modes

- **Coverage** (default): fill missing themes, 1-3 stories per run.
- **Question**: the user gives questions in $ARGUMENTS or a file. One story per question.

## Steps

1. **Intake.** Read `stories.md` (may not exist), the master and `criteria.md` if present. Flag any story whose source is gone or changed.
   - Coverage: table of theme, covering story or none (a story not marked `Status: ready` is incomplete, not coverage: offer to complete it), best master achievement. Themes: problem solving, teamwork, conflict, leadership, failure, learning fast, deadline, feedback, explaining tech to non-tech, customer focus, plus 1-2 from the target role. User picks 1-3.
   - Question: table of question, best existing story, fit (`strong`, `weak`, `none`; a story not marked `Status: ready` is incomplete: offer to complete it). One achievement backs at most 2 questions. User accepts or overrides.
   - Draw from all experience: work, projects, study, volunteering, retail and hospitality.
2. **Draft** each story from the template: first person, past tense, plain, no added claims. Mark unknown parts `TODO`, including a missing `Learned` on a failure or feedback story; `Status: draft` while any remain. If the master marks the achievement `NDA`, keep an `NDA` note on the story and use generic wording with no client name or figure; consumers must keep it generic.
3. **Interview** only if a `TODO` remains or Action says "we" with no personal part. At most 3 questions at a time, prefer one. Ask what the user did, decided and why, and how they know the result. Stop after 2-3 tries on one gap and leave it `TODO`. Never suggest an answer for the user to agree with.
4. **Write back.** New facts go into the master first, in the user's words. Then stories into `stories.md`; `Status: ready` only when no `TODO` remains. Show each edit as file, section, old, new.
5. **Check.** Action is the longest field and names the user's own part. Result states an outcome, with a number only if the master has it. Failure and feedback stories have `Learned`; check before the confirmed write. Total 80-150 words. Australian English.

## Rules

- One achievement per story; keep it neutral, not worded for one question.
- Never add detail the master lacks without write-back.

Report: stories added, reused or changed, stories still `draft` and their `TODO`s, themes or questions uncovered.
