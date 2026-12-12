---
name: verify-claims
description: Audit a tailored resume, cover letter or selection criteria response for unsupported numbers, invented facts, estimates presented as facts, leaked private content, TODO placeholders and inconsistencies against the master. Mandatory final step before an application is called ready, or when asked to verify, fact-check or audit claims.
argument-hint: "[path to the document]"
---

# Verify claims

Inputs: the file to check, `master/master-resume.md` (especially section 6 private constraints), `master/stories.md` (missing: treat as empty), `master/metrics-log.csv` (read in full), and `master/narrative-notes.md` and `master/archive.md` (for leak checks only). Missing master: stop and tell the user.

Check, in order:

1. **Numbers.** Every number, percentage and count must match a `master/metrics-log.csv` row. Classify each as Fact, Estimate, Projection, Self-reported or Unlisted. Application metadata is exempt: the letter date needs no match, and a job reference is checked against `job-description.md` or `criteria.md`. Numbers in selection-criteria headings copied from the ad are checked against the ad; candidate claims still need the log.
2. **Unsafe claims.** Estimates, projections, self-reported and unlisted numbers must use the log's safe wording, or be flagged for the user to supply evidence. Exception: an Estimate, Projection or Self-reported number may stand when the user has said its evidence is ready (`AGENTS.md`); ask if unsure.
3. **TODO.** Any remaining `TODO`, `[...]`, `<...>` or missing contact/link must be listed. `${RESUME_NAME}`, `${RESUME_EMAIL}`, `${RESUME_LOCATION}`, `${RESUME_PHONE}`, `${RESUME_WORKRIGHTS}`, `${GITHUB_URL}`, `${LINKEDIN_URL}` and `${PORTFOLIO_URL}` are intentional placeholders filled from `.env` at docx build: do not flag them, and never read `.env`.
4. **Private content.** No text from master section 6, `master/metrics-log.csv` (beyond evidenced numbers in their safe wording), `master/narrative-notes.md` or `master/archive.md`. A resume carries nothing from narrative notes; a cover letter may draw on them only rewritten, never verbatim. No NDA-restricted tool or client names beyond what master section 6 allows. For any story used as evidence, check its NDA note: an NDA story needs generic wording with no client name or figure, unless the note records an exception the user confirmed.
5. **Consistency.** Every employer, job title, date (except the letter date), grade, tool and outcome matches the master or `master/stories.md`. Copied selection-criteria headings are ad text: check them against the ad, not the master; check the master only for tools the response itself claims. Flag anything else the master does not state, and any gap turned into a claim (exposure written as proficiency). The target position and recipient's title match `job-description.md` or `criteria.md`; with neither saved, report them as unverified. Overlapping dates are explainable per master section 6. A project stack in the resume matches the project entry (e.g. database names).
   Project entries must carry no dates or years (master section 4 rule). Flag any project date, except a work-in-progress marker the master supports.
6. **Leftovers.** No tag names, variant labels, or "(see Metrics Log)" notes.
7. **Banned content.** No referees or "references available upon request". No salary unless the ad asked.
8. **Length.** Estimate the page count. For a resume or cover letter, over two pages is a FAIL: list what to cut; between one and two pages is allowed: suggest cuts that would bring it to one page. For a selection-criteria response, FAIL only if it exceeds a length limit the employer set (check `criteria.md` and `job-description.md`); no two-page cap.

Output: PASS or FAIL, then a numbered list of issues with the file line, the problem, and a suggested fix. Do not silently edit; propose changes unless the user asks you to apply them. Never invent evidence to make a claim pass: ask the user, or cut the claim.

On PASS, run `bash scripts/set-status.sh <folder> verified` for `resume.md`, or `bash scripts/set-status.sh <folder> verified cover` for `cover-letter.md` (sets `cover_letter_status`, leaves `status` alone). Other files set no status. `<folder>` is the file's parent directory, never the file path. On FAIL, leave the status unchanged. Never set `ready` or `exported`.
