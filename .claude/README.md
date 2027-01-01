# resume-tailor

The Claude Code skills and agent behind the [Resume Tailoring Toolkit](../README.md), packaged as a plugin. They research a company, decode a job ad, tailor a resume and cover letter from one master file, answer selection criteria and forms, and prepare for interviews. Every claim is checked against the master before a file is called ready.

They follow the UNSW Careers guides to resumes, cover letters and selection criteria, tuned for graduate tech roles and Australian applications.

**This plugin is repo-specific.** The skills read and write this repo's layout: `master/`, `applications/`, `tailoring-rules/`, `templates/`, `scripts/` and `AGENTS.md`. Outside that layout they stop or fail.

## Use

### In a clone of this repo (recommended)

Clone the repo and follow [Setup](../README.md#setup). Claude Code loads the skills from `.claude/skills/` and the agent from `.claude/agents/` automatically, so there is nothing to install. Do not also install the plugin in the clone, or every skill loads twice.

### As a plugin

Install it to reuse the skills in another workspace that has the same layout:

```text
/plugin marketplace add carriegale2710/resume-tailor
/plugin install resume-tailor@resume-tailor
```

Installing needs read access to the GitHub repo. Only `.claude/` is installed: `master/` and `applications/` are gitignored and never ship.

## Workflow

Run the skills in this order (see `AGENTS.md` and the repo's [Workflow](../README.md#workflow)). `scripts/tailor.sh` automates steps 1, 3 and 4 and the cover letter, but skips `job-fit`, `humanize-prose` and `interview-prep`:

1. `tracker-intake` fills the application's row in `applications/tracker.csv` from the job ad.
2. `job-fit` gives a quick apply, stretch or skip verdict.
3. `resume-orchestrator` decodes the ad, drafts with `resume-drafter`, lints, checks the `tailoring-rules/` checklists and reviews edits with you.
4. `verify-claims` audits the draft. It must pass before the user-run `scripts/build.sh` exports the `.docx`.
5. Optional: `cover-letter`, then `humanize-prose`, then `verify-claims` on the letter.
6. `interview-prep` after you apply.

`AGENTS.md` holds the rules every skill follows and wins over any skill. In short:

- `master/master-resume.md` is the only source of facts. Numbers come only from `master/metrics-log.csv`, using its safe wording.
- Private notes and contact details never reach an output. Drafts keep the `${RESUME_*}` placeholders; `build.sh` fills them from `.env`.
- Agents never run the docx build or set the `ready` and `exported` statuses.
- Facts you confirm in any skill's questions go into `master/` first, with your approval.

## What's inside

| Component                          | What it does                                                                                                          |
| ---------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| `agents/job-hunter.md`             | Runs a full application end to end. Its export step conflicts with `AGENTS.md`; use `scripts/build.sh` instead        |
| `agents/ad-fetcher.md`             | Fetches one job ad word for word. No file access; never used for Seek or LinkedIn                                    |
| `skills/tracker-intake`            | Fills an application's `tracker.csv` row from the job ad                                                              |
| `skills/job-fit`                   | Quick apply, stretch or skip verdict on a job ad against the master                                                   |
| `skills/resume-orchestrator`       | Runs decode, draft, lint, checklist review and verify for the resume                                                  |
| `skills/resume-drafter`            | Drafts a tailored resume from the tag-filtered master and the job ad                                                  |
| `skills/verify-claims`             | Final audit for unsupported numbers, invented facts, leaked private content, placeholders and length; sets `verified` |
| `skills/master-resume`             | Builds the master resume, selling points and story bank, and runs gap interviews                                      |
| `skills/resume-import`             | Merges up to 5 existing resumes into the master files, confirming every edit                                          |
| `skills/star-stories`              | Writes STAR stories into `master/stories.md`, or answers a list of behavioural questions                              |
| `skills/company-research`          | Researches the organisation, its terminology and cover letter hooks, with sources                                     |
| `skills/job-ad-decoder`            | Finds the vital criteria, evidence level, keywords, gaps, risks and application facts                                 |
| `skills/section-architect`         | Chooses resume sections, order, cuts, length and formatting                                                           |
| `skills/achievement-statements`    | Writes bullets as action verb + task + outcome, using only evidenced numbers                                          |
| `skills/career-profile`            | Writes the 3-5 point profile                                                                                          |
| `skills/cover-letter`              | Writes job-ad, speculative, follow-up and referral letters, plus the email                                            |
| `skills/humanize-prose`            | Removes AI writing patterns from letters and other prose; never used on the resume                                    |
| `skills/selection-criteria`        | Writes 3-part criteria responses                                                                                      |
| `skills/application-form`          | Writes answers to online application form questions, within each field's limit                                        |
| `skills/portfolio-curator`         | Picks the case studies to feature, and drafts new ones from a template                                                |
| `skills/application-lint`          | Checklists plus `lint.py` for resumes, cover letters, criteria and keyword coverage                                   |
| `skills/docx-export`               | `export_docx.js` and Word templates. Not used in this repo: `scripts/build.sh` exports                                |
| `skills/interview-prep`            | Likely questions, matched stories, gap answers, hard questions and questions to ask                                   |
| `skills/interview-script`          | Turns interview answers into a spoken script with breath, pause and emphasis marks                                    |
| `skills/linkedin-profile`          | Writes the LinkedIn headline, About, experience, skills and Featured items                                            |
| `skills/github-portfolio-builder`  | Reviews a GitHub profile or repo as portfolio evidence                                                                |
| `skills/career-changer-translator` | Translates skills and experience from one industry into the target field's language                                   |
| `skills/cold-email-writer`         | Writes personalised cold outreach emails to hiring managers and founders                                              |
| `skills/creative-portfolio-resume` | Balances visual design with ATS compatibility for creative roles                                                      |
| `skills/reference-list-builder`    | Formats professional references and prepares reference materials                                                      |
| `skills/salary-negotiation-prep`   | Researches market rates, builds a negotiation strategy and writes counter-offer scripts                               |

In a clone, `hooks/block-secrets.sh` and `settings.json` keep agents away from `.env`. See [Private header](../README.md#private-header). The plugin install does not apply them: copy both into the other workspace's `.claude/` yourself.

## Development

Run from the repo root.

```bash
# Check the plugin and marketplace manifests
claude plugin validate .claude
claude plugin validate .

# Lint a resume and check it covers the ad's keywords
python3 .claude/skills/application-lint/scripts/lint.py --type resume --keywords applications/<folder>/criteria.md applications/<folder>/resume.md

# Repo tests, including the job-fit and tailor skill tests
bash tests/run-all.sh
```

Manifests: `.claude-plugin/marketplace.json` (repo root) lists the plugin with `"source": "./.claude"`; `.claude/.claude-plugin/plugin.json` holds its name and version.

### GitHub Copilot

The skills are plain `SKILL.md` folders. Copy `.claude/skills/*` into `.github/skills/`, and copy `.claude/agents/job-hunter.md` to `.github/agents/job-hunter.agent.md`.

## Credits

Based on UNSW Careers and Employment resources: _Resume / C.V. Guide with Examples_, _Cover Letter Guide_, _Addressing Selection Criteria_, and _Building a Professional Resume, Cover Letter and Portfolio_.

The gap interview, reframing strategies, gap options, terminology map and interview prep are adapted from [resume-tailoring-skill](https://github.com/varunr89/resume-tailoring-skill), MIT License, Copyright (c) 2025 Varun Ramesh.

The application form answers, keyword coverage check, number-finding guide, application tracker, hard interview questions, LinkedIn profile and case study template are adapted from [ResumeSkills](https://github.com/Paramchoudhary/ResumeSkills), MIT License, Copyright (c) 2026 Resume Skills.
