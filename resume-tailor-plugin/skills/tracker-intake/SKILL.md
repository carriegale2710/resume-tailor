---
name: tracker-intake
description: Extract company, role, location, source URL, opening and closing dates and eligibility from a job ad and add or fill that application's row in the existing tracker (applications/tracker.csv or tracker.md). Use right after the job ad is pasted, before drafting.
argument-hint: "[application folder]"
---

# Tracker intake

Input: the job ad (`applications/<folder>/job-description.md`, or pasted) and the existing tracker in `applications/` (`tracker.csv` or `tracker.md`; update that one, never create a second; none exists: create `applications/tracker.md` with the header from the `job-hunter` agent). Spreadsheet trackers (`.xlsx`) are not supported; ask the user to export to CSV. Row format is in the `job-hunter` agent.

1. No `<folder>` given (pasted ad): ask for it first. Find the row whose Folder equals `<folder>`. None: if an empty-Folder row looks like this application (same company and role), ask the user to confirm it and, if confirmed, fill its Folder and use that row; never match an empty Folder automatically. Only when no row is confirmed, add one at the top with Folder `<folder>` and Status `drafting`.
2. Extract only what the ad states:
   - **Company**, **Role**: as posted.
   - **Opening**: if the ad states it, add `opens YYYY-MM-DD` to Notes.
   - **Closing**: `YYYY-MM-DD`.
   - **Notes**: location and work mode, source URL copied exactly, and a short `; `-joined summary of stated eligibility (qualifications, working rights, location, availability). Copy the ad; never judge the user against it.
3. Fill only empty cells; for Notes with existing text (e.g. a `job-fit` skip reason), keep it and append, after `; `, only extracted details not already in Notes (including the opening date and URL). Escape `|` as `\|` in Markdown tables. Never change an existing Folder, Status, Applied or Method. Set Follow up to about 2 weeks after Closing.
4. Unknown: leave empty and list it. Never guess a date or infer a location.
5. Report the final row and every empty cell.

Next step: `job-fit`. On apply or stretch, `resume-orchestrator`; on skip or insufficient criteria, ask the user before drafting.
