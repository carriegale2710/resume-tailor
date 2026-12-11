---
name: verify-claims
description: Audit a tailored resume, cover letter or selection criteria response for unsupported numbers, invented facts, TODO placeholders and inconsistencies against the master resume. Use as the final check before an application is called ready, or when asked to verify, fact-check or audit claims.
argument-hint: "[path to the document]"
---

# Verify claims

Input: the file to check, `resume/master-resume.md` and `resume/stories.md` (missing stories: treat as empty). Missing master: ask for the source facts and stop.

Check, in order:

1. **Numbers.** Every number, percentage and count must appear in the master or stories. Mark each `supported`, `estimate` (the master says approximate) or `unsupported`. Application metadata is exempt: the letter date needs no match, and a job reference is checked against the job ad, or the reference recorded in `criteria.md` if the ad is not saved. Neither available: ask the user for the ad. Numbers in selection-criteria headings copied from the ad are checked against the ad or `criteria.md`; candidate claims still need the master or stories.
2. **Facts.** Every employer, job title, date (except the letter date), grade, tool and outcome in the candidate's history matches the master. The target position and recipient's title match the ad or `criteria.md`; with neither saved, ask for the ad or report those titles as unverified. Flag anything the master does not state, and any gap in the master turned into a claim (exposure written as proficiency). For work marked `NDA` in the master, flag any client name or figure.
3. **Dates and stack.** Dates overlap only as the master's dates show; a gap of 3 months or more needs a master "Date gaps" entry. A project's stack matches its master entry.
4. **Placeholders.** List every `TODO`, `[...]`, `<...>` and missing contact or link.
5. **Banned content.** No referees or "references available upon request". No salary unless the ad asked.
6. **Length.** Estimate pages. Resume over two pages is a FAIL; list what to cut.

## Output

`PASS` or `FAIL` on line 1 for the requested file, then a numbered list: file line, problem, suggested fix. A proposed revision gets its own result, labelled as such, never reported as the file's result.

## Rules

- Never edit silently. Propose changes; apply only on request.
- Never invent evidence to make a claim pass. Ask the user, or cut the claim.
- Don't set statuses or write files.
- Cover letter or other prose: check the requested file first. Then run `humanize-prose` in show-only mode (it returns revised text and writes nothing) and check the revision separately. A revision that changes a fact fails. Save it only if the user approves; once saved, report the revision's result as the file's current result.
