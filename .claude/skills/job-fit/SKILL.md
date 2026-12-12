---
name: job-fit
description: Quick triage before tailoring - mark each must-have in applications/<folder>/job-description.md as met, partly or not met against the master, and give an apply, stretch or skip verdict. Use when the user asks "do I fit", "should I apply" or "how well do I match", or right after tracker-intake, before resume-orchestrator, to drop poor-fit roles early.
argument-hint: "[application folder, or paste the job ad]"
---

# Job fit

Inputs: the job ad (`applications/<folder>/job-description.md`, pasted, or a URL to fetch), `master/master-resume.md`, `master/stories.md` (missing: treat as empty), `master/skills-inventory.csv`. Never read `.env`.
Output: `applications/<folder>/fit.md` in the format below if a folder is given, and the verdict in chat.

Keep it fast: no gap interview, no research, no drafting. `job-ad-decoder` does the full analysis later.

## Steps

1. List every must-have the posting marks "required", "essential", "must have", "minimum qualifications" or "you will have". Repetition alone does not make a must-have; skip anything marked preferred, desirable, optional or nice to have. Merge only true near-duplicates. Count every must-have for the verdict; show at most 10 in the table, most important first.
2. For each, find the strongest master bullet or story that proves it:
   - **Met:** a master bullet or a `Status: ready` story shows it directly. A `Status: draft` story is not evidence.
   - **Partly:** related or weaker evidence in a master bullet or story (adjacent tool, smaller scope).
   - **Not met:** no master evidence. A skill only in the inventory with no bullet counts as not met.
   For Met and Partly, the Proof cell quotes a short excerpt of the bullet or story, even when another row uses the same one.
3. Flag hard blockers separately, only where the posting requires them: required degree, licence, clearance, citizenship or work rights, years of experience well above the master, location. A posting that states no requirement produces no blocker. Read work rights as unknown; never ask for or write the real value.
4. A blocker clearly fails: verdict **Skip**, even if no must-haves were found. Otherwise, no must-haves found: report "insufficient criteria", ask the user for a fuller ad, and give no verdict. Otherwise verdict (check in this order; the first that holds wins):
   - **Apply:** all blockers clear and met is at least 7 in every 10 must-haves (7/10 yes, 7/11 no).
   - **Stretch:** no blockers clear-fail, and met + partly cover at least half.
   - **Skip:** a blocker clearly fails, or fewer than half are met or partly met.
   The user decides. The verdict is a recommendation only.
5. With a verdict, report it first, then the top 1-2 reasons. For apply or stretch, if no folder was given, ask the user to create one (`bash scripts/new-application.sh company-role`) and save the ad as `job-description.md` before any `resume-orchestrator` handoff. End with one question: "Anyone at `<company>` you could ask for a referral? I can draft the message."

## Output format

```markdown
# Fit: <Role> — <Company>

**Verdict:** apply | stretch | skip — <one-line reason, counts only (e.g. 7/10 met), never a %>
(No must-haves and no failed blocker: write `**Verdict:** insufficient criteria — paste a fuller ad` and omit the table.)

| Must-have | Fit | Proof (master bullet, short) |
| --------- | --- | ---------------------------- |

## Blockers

- <blocker>: clear | fails | unknown

## Next

- apply/stretch: run `resume-orchestrator`
- skip: note the reason in the tracker `notes` column (user's choice)
```

## Rules

- Evidence comes only from `master/`. Never invent or stretch a match; when unsure, mark `partly`.
- Never copy master section 6, `metrics-log.csv`, `narrative-notes.md` or `archive.md` content into `fit.md`.
- No percentage score in the output. Use counts only (e.g. 5/7 met).
- Do not change tracker status.
