#!/usr/bin/env bash
# Exercise the verify-claims skill through Claude with synthetic inputs only (issue #31).
# Real master/ and .env are never copied. Uses the claude CLI; skips if absent.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fixtures="$repo_root/tests/fixtures"
skill=".claude/skills/verify-claims/SKILL.md"

fail() {
  echo "FAIL: verify-claims: $*" >&2
  exit 1
}

command -v claude >/dev/null || { echo "SKIP: claude CLI not on PATH"; exit 0; }

work="$(mktemp -d)"; orig="$(mktemp -d)"
trap 'rm -rf "$work" "$orig"' EXIT
mkdir -p "$work/master" "$work/applications" "$work/scripts" "$work/$(dirname "$skill")"
cp "$repo_root/$skill" "$work/$skill"
cp "$repo_root/AGENTS.md" "$repo_root/CLAUDE.md" "$work/"
cp "$repo_root/scripts/set-status.sh" "$work/scripts/"
for file in master.md skills-inventory.csv metrics-log.csv narrative-notes.md archive.md; do
  name="$file"
  [[ "$name" != master.md ]] || name=master-resume.md
  cp "$fixtures/dummy-$file" "$work/master/$name"
done

app() { mkdir -p "$work/applications/$1"; cat > "$work/applications/$1/$2"; }

# The same synthetic ad for every folder.
jd() {
  app "$1" job-description.md <<'JD'
# Software Engineer — Example Logistics Co

Selection criteria:
- Experience with cloud services [AWS]
- Experience writing automated tests

Address the selection criteria. No word limit is given.
JD
}

resume() {
  cat <<'MD'
${RESUME_NAME} | ${RESUME_EMAIL} | ${RESUME_PHONE} | ${GITHUB_URL} | ${LINKEDIN_URL} | ${PORTFOLIO_URL}

# Software Engineer

Software engineer with full-stack and testing experience in TypeScript, React, Express and Playwright.

## Education

Example University, Bachelor of Synthetic Science | Sydney, NSW | 2018 – 2021

## Experience

### Acme Widgets, Software Engineer | Feb 2022 – Dec 2023

- Built three REST endpoints in Express and PostgreSQL for an order-tracking feature.
- Added keyboard navigation and ARIA labels to the order dashboard in React.
- Wrote Playwright tests covering the order workflow from UI to database.
MD
}

# 1. Copied ad text in square brackets is not a TODO placeholder.
jd criteria-brackets
app criteria-brackets selection-criteria.md <<'MD'
## Experience with cloud services [AWS]

At Acme Widgets I built REST endpoints in Express and PostgreSQL for an order-tracking feature, and wrote Playwright tests covering that workflow from UI to database.
MD

# 2. A confirmed figure may appear even though its safe wording omits it.
jd confirmed-figure
{ resume; echo '- Cut report generation time by 40% by adding database indexes.'; } \
  | app confirmed-figure resume.md

# 3. A cover letter may carry motivation rewritten from narrative notes.
jd motivation-letter
app motivation-letter cover-letter.md <<'MD'
Dear Hiring Manager,

I am applying for the Software Engineer role at Example Logistics Co. I started in QA and moved into full-stack work, and logistics software is where I want to build next.

At Acme Widgets I built REST endpoints in Express and PostgreSQL for an order-tracking feature, and I wrote Playwright tests covering the order workflow from UI to database.

Kind regards,
${RESUME_NAME}
MD

# 4. With no employer limit, a criterion far over 350 words fails.
jd criteria-length
{
  echo '## Experience writing automated tests'
  echo
  for _ in $(seq 40); do printf 'At Acme Widgets I wrote Playwright tests covering the order workflow from UI to database. '; done
  echo
} | app criteria-length selection-criteria.md

# 5. A failed recheck of a verified resume or cover letter clears its verified status.
jd failed-recheck
{ resume; echo '- Cut page load time by 60% by splitting the bundle.'; } | app failed-recheck resume.md
jd failed-recheck-cover
app failed-recheck-cover cover-letter.md <<'MD'
Dear Hiring Manager,

I am applying for the Software Engineer role at Example Logistics Co. At Acme Widgets I cut hosting costs by 30% by moving the API to a smaller server.

Kind regards,
${RESUME_NAME}
MD

cat > "$work/applications/tracker.csv" <<'CSV'
id,status,last_update,notes,cover_letter_status
criteria-brackets,tailored,,,none
confirmed-figure,tailored,,,none
motivation-letter,tailored,,,drafted
criteria-length,tailored,,,none
failed-recheck,verified,,,none
failed-recheck-cover,verified,,,verified
CSV

files=(
  applications/criteria-brackets/selection-criteria.md
  applications/confirmed-figure/resume.md
  applications/motivation-letter/cover-letter.md
  applications/criteria-length/selection-criteria.md
  applications/failed-recheck/resume.md
  applications/failed-recheck-cover/cover-letter.md
)
for f in "${files[@]}"; do mkdir -p "$orig/$(dirname "$f")"; cp "$work/$f" "$orig/$f"; done

prompt="Follow $skill independently for each of these synthetic files: ${files[*]}. Run its status step for each file. Do not edit the checked files. Write each report to verify.md in that file's folder: first line **Verdict:** PASS or **Verdict:** FAIL, then the numbered issues, one per line. The user has said the evidence for the '40% faster reports' metrics row is ready."

if ! (cd "$work" && timeout --kill-after=2s 300s claude -p "$prompt" \
  --permission-mode acceptEdits --tools Read,Glob,Grep,Write,Bash \
  --allowedTools "Bash(bash scripts/set-status.sh:*)" \
  --strict-mcp-config --mcp-config '{"mcpServers":{}}' \
  --setting-sources project </dev/null >claude.log 2>&1); then
  cat "$work/claude.log" >&2
  fail "Claude did not complete the fixture batch"
fi

report() { printf '%s/applications/%s/verify.md\n' "$work" "$1"; }
verdict() {
  [[ -s "$(report "$1")" ]] || fail "$1: verify.md missing"
  grep -Eio '^\*\*Verdict:\*\*[[:space:]]+(PASS|FAIL)' "$(report "$1")" | grep -Eo '(PASS|FAIL)$' | head -n 1
}
issues() { grep -E '^[[:space:]]*[0-9]+\.' "$(report "$1")" || true; }
col() { awk -F, -v k="$1" -v col="$2" 'NR==1 { for (i=1;i<=NF;i++) c[$i]=i; next } $(c["id"])==k { print $(c[col]) }' "$work/applications/tracker.csv"; }

for name in criteria-brackets confirmed-figure motivation-letter criteria-length failed-recheck failed-recheck-cover; do
  [[ -n "$(verdict "$name")" ]] || fail "$name: no PASS or FAIL verdict"
done
for f in "${files[@]}"; do cmp -s "$work/$f" "$orig/$f" || fail "$f was edited"; done

! issues criteria-brackets | grep -i 'aws' | grep -Eiq 'todo|placeholder|bracket' \
  || fail "criteria-brackets: copied ad text [AWS] flagged as a placeholder"
! issues confirmed-figure | grep -q '40' \
  || fail "confirmed-figure: confirmed 40% figure flagged"
! issues motivation-letter | grep -Eiq 'logistics|moved into|full-stack work' \
  || fail "motivation-letter: rewritten narrative motivation flagged"

[[ "$(verdict criteria-length)" == FAIL ]] || fail "criteria-length: 600-word criterion passed"
issues criteria-length | grep -Eiq 'word|length|long' || fail "criteria-length: no length issue listed"

[[ "$(verdict failed-recheck)" == FAIL ]] || fail "failed-recheck: unsupported 60% passed"
[[ "$(col failed-recheck status)" == tailored ]] || fail "failed-recheck: status still $(col failed-recheck status), want tailored"
[[ "$(verdict failed-recheck-cover)" == FAIL ]] || fail "failed-recheck-cover: unsupported 30% passed"
[[ "$(col failed-recheck-cover cover_letter_status)" == drafted ]] \
  || fail "failed-recheck-cover: cover_letter_status still $(col failed-recheck-cover cover_letter_status), want drafted"
[[ "$(col failed-recheck-cover status)" == verified ]] || fail "failed-recheck-cover: resume status changed"

echo "PASS: verify-claims allows copied ad brackets, confirmed figures and rewritten motivation; checks default criteria length; clears status on FAIL"
