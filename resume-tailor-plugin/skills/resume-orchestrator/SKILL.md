---
name: resume-orchestrator
description: Run the whole resume tailoring step for one application in one session - decode the ad, draft, lint, review edits with the user, then verify. Use when asked to tailor a resume end to end. For the full application (cover letter, forms, export), use the job-hunter agent.
argument-hint: "[application folder]"
---

# Resume orchestrator

Input: `applications/<folder>/` and a job ad in it or pasted. Master facts only; never edit `resume/` except by master write-back.

1. `job-ad-decoder` writes `criteria.md`. Keep must-haves and role family. No match percentage. Never add gaps as claims.
2. `resume-drafter` writes `resume.md`. If one already exists, keep it as `resume.prev.md` (if that exists, use the next free `resume.prev-N.md`, N from 2; never overwrite a backup) and ask before replacing it. If the user declines, stop and report that the replacement was declined; do not lint or verify the old file.
3. `application-lint` is run by the drafter. Propose each ERROR fix and apply only if approved. If the user declines, stop and report the open ERROR.
4. Use `achievement-statements` or `section-architect` only where lint or the user's feedback calls for it. No new numbers.
5. Show all proposed edits as location, old, new, master source. Apply only approved ones. Repeat on feedback until the user says done.
6. Run `application-lint` on `resume.md` and fix every ERROR. If the user declines a lint ERROR fix, stop before `verify-claims` and report the open lint ERROR. Then `verify-claims`. On FAIL, show issues as proposed edits, apply approved ones, re-lint, verify again. If the user declines a fix, stop and report the unresolved FAIL.

Report: what was cut, reworded, claims still needing evidence, and which skills ran. End on PASS, on the open lint ERROR if the user declined a lint fix, or on the unresolved verification FAIL if the user declined a verify fix.
