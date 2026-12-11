---
name: job-fit
description: Quick triage before tailoring - mark each must-have in a job ad as met, partly or not met against the master resume, and give an apply, stretch or skip verdict. Use when the user pastes a job ad and asks "do I fit", "should I apply", "how well do I match", or right after tracker-intake, before resume-orchestrator.
argument-hint: "[application folder, or paste the job ad]"
---

# Job fit

Input: the job ad (`applications/<folder>/job-description.md`, pasted, or a URL to fetch), `resume/master-resume.md` and `resume/stories.md`. No master: ask the user to paste a resume (one question only).
Output: `applications/<folder>/fit.md` if a folder is given, and the verdict in chat.

Keep it fast: no gap interview, no research, no drafting. `job-ad-decoder` does the full analysis later.

## Steps

1. List every must-have the ad marks "required", "essential", "must have", "minimum qualifications" or "you will have". Also count a requirement repeated 3 or more times, as `job-ad-decoder` does. Skip anything preferred, desirable or nice to have. Merge only true near-duplicates. Count all must-haves for the verdict; show at most 10, most important first.
2. For each, find the strongest master bullet or story that proves it:
   - **Met:** shown directly.
   - **Partly:** related or weaker evidence (adjacent tool, smaller scope).
   - **Not met:** no evidence in the master or stories. A skill with a where/how-used note is graded Met or Partly from that note; only a skill listed with no bullet and no usage note counts as not met.
3. Flag hard blockers separately, only where the ad requires them: required degree, licence, clearance, work rights, years of experience well above the master, location. When the ad requires work rights and neither the master nor the user states them, read work rights as unknown. An ad that states no requirement produces no blocker.
4. A blocker clearly fails: verdict **Skip**, even if no must-haves were found. Otherwise, no must-haves found: report "insufficient criteria", ask the user for a fuller ad, and give no verdict. Otherwise verdict (first that holds wins):
   - **Apply:** all blockers clear and at least 70% of must-haves met.
   - **Stretch:** no blocker clearly fails, and met + partly cover at least half.
   - **Skip:** a blocker clearly fails, or fewer than half are met or partly met.
5. With a verdict, report it first, then the top 1-2 reasons. With insufficient criteria, report that and ask for a fuller ad. For apply or stretch, end with one question: "Anyone at <company> you could ask for a referral? I can draft the message."

## Output format

```markdown
# Fit: <Role> — <Company>

**Verdict:** apply | stretch | skip — <one-line reason>
(No must-haves and no failed blocker: write `**Verdict:** insufficient criteria — paste a fuller ad` and omit the table.)

| Must-have | Fit | Proof (master bullet, short) |
| --------- | --- | ---------------------------- |

## Blockers

- <blocker>: clear | fails | unknown

## Next

- apply/stretch: run `resume-orchestrator` (no master yet: save the pasted resume with `resume-import` first; a missing `resume/stories.md` is treated as an empty story bank), or `job-hunter` for the full application
- skip: note the reason in the tracker Notes column (user's choice)
```

## Rules

- Evidence comes only from the master and stories, or, when no master exists, the pasted resume (provisional). Never invent or stretch a match; when unsure, mark `partly`.
- No percentage score in the output. Use counts (e.g. 5/7 met).
- The verdict is a recommendation. The user decides.
- Don't change tracker status.
