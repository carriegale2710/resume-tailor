#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT
apps="$tmp_dir/applications"

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

mkdir -p "$apps/2026-01-half"
printf '# Job description\n\nURL: https://jobs.test/half\n' > "$apps/2026-01-half/job-description.md"
cat > "$apps/tracker.csv" <<'CSV'
id,company,role,source,status
2026-01-half,Half,Dev,,pending
2026-01-seek,"Seek, Co",Dev,https://www.seek.com.au/job/111?ref=search,exported
2026-01-tail,Tail,Dev,https://jobs.test/tail,tailored
2026-01-quoted,Quoted,Dev,https://jobs.test/quoted,"verified"
2026-01-shared,Shared,Dev,https://jobs.test/shared,exported
2026-02-shared,Shared,Dev,https://jobs.test/shared,pending
2026-01-utm,Utm,Dev,https://jobs.test/utm?id=1,exported
CSV

cat > "$apps/queue.md" <<'MD'
# Queue
- [ ] https://jobs.test/a?id=1&utm_source=x
- [ ] https://www.JOBS.test/en-au/a/?id=1#apply
- [ ] https://jobs.test/a?id=2 (failed: login page)
```
- [ ] https://jobs.test/inside-ad
```
````
```
- [ ] https://jobs.test/ad-only
```
````
- [ ] https://jobs.test/half/
- [ ] https://jobs.test/tail
- [ ] https://seek.com.au/job/111?tracking=abc
- [ ] https://jobs.test/quoted
- [ ] https://jobs.test/shared
- [ ] https://jobs.test/utm?id=1&utm_source_platform=email
- [ ] https://jobs.test/job&code=2
- [ ] https://jobs.test/job?code=2
- [ ] https://jobs.test/again
- [x] https://jobs.test/again -> 2026-01-again
- [x] https://jobs.test/finished -> 2026-01-finished
https://jobs.test/no-checkbox
MD

expected="$(printf '%s\n' \
  $'new\thttps://jobs.test/a?id=1&utm_source=x' \
  $'new\thttps://jobs.test/a?id=2' \
  $'resume\thttps://jobs.test/half/\t2026-01-half' \
  $'resume\thttps://jobs.test/tail\t2026-01-tail' \
  $'done\thttps://seek.com.au/job/111?tracking=abc\t2026-01-seek' \
  $'done\thttps://jobs.test/quoted\t2026-01-quoted' \
  $'done\thttps://jobs.test/shared\t2026-01-shared' \
  $'done\thttps://jobs.test/utm?id=1&utm_source_platform=email\t2026-01-utm' \
  $'new\thttps://jobs.test/job&code=2' \
  $'new\thttps://jobs.test/job?code=2' \
  $'done\thttps://jobs.test/again\t2026-01-again')"

check() {
  actual="$(bash "$repo_root/scripts/queue.sh" "$apps" 2> "$tmp_dir/err")" || fail "queue.sh failed ($1)"
  [[ "$actual" == "$expected" ]] || fail "Unexpected list ($1):"$'\n'"$actual"
  [[ "$(cat "$tmp_dir/err")" == 'queue.md:23: ignored'* ]] || fail "Link without a checkbox should warn ($1)"
}
check LF
for f in "$apps/queue.md" "$apps/tracker.csv" "$apps/2026-01-half/job-description.md"; do
  sed 's/$/\r/' "$f" > "$f.crlf" && mv "$f.crlf" "$f"
done
check CRLF

printf '```\n- [ ] https://jobs.test/lost\n' > "$apps/queue.md"
if bash "$repo_root/scripts/queue.sh" "$apps" >/dev/null 2>&1; then fail "Unclosed fence should fail"; fi

rm -r "$apps"
if bash "$repo_root/scripts/queue.sh" "$apps" >/dev/null 2>&1; then fail "Missing queue should fail"; fi

cp -r "$repo_root/applications-example" "$apps"
[[ -z "$(bash "$repo_root/scripts/queue.sh" "$apps" 2>&1)" ]] || fail "Example queue must hold no active links"

echo "PASS: queue.sh lists new, half-finished and finished links once each"
