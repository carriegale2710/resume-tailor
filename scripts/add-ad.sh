#!/usr/bin/env bash
# Usage: ./scripts/add-ad.sh <company-role> <url> < ad-text
# Screens the ad text, then creates the application folder with the URL and ad in job-description.md.
# Adds -2, -3... to the name if this month's folder exists. Prints the folder name on the last line.
# Redirect from a file or pipe from queue.sh --ad. Never put ad text in the command line or a heredoc: it is untrusted.
# A rejected ad creates nothing: exit 1 with the reason on stderr.
set -euo pipefail
[ $# -eq 2 ] || { echo "Usage: $0 <company-role> <url> < ad-text" >&2; exit 1; }
name="$1" url="$2"
[[ "$url" =~ ^https?://[^[:space:]]+$ ]] || { echo "Invalid URL: $url" >&2; exit 1; }
ad="$(tr -d '\r\000')"

# A tripwire for obvious prompt injection, not a guarantee: ad text stays untrusted after it passes.
flat="$(printf '%s' "$ad" | tr '\n\t' '  ' | tr -s ' ')"
[ "${#flat}" -ge 300 ] || { echo "No usable ad (under 300 characters): paste ad text" >&2; exit 1; }
flag() { echo "Ad flagged ($1): check it, remove that part and paste ad text" >&2; exit 1; }
# Unicode tag characters and right-to-left overrides can hide text from a human reader.
! LC_ALL=C grep -qE $'\xf3\xa0[\x80\x81]|\xe2\x80[\xad\xae]' <<<"$flat" || flag "hidden characters"
! grep -qiE '<!--|display: ?none|visibility: ?hidden|font-size: ?0' <<<"$flat" || flag "hidden text"
ai='(ai|llm|(large )?language model|ai (assistant|model|agent|bot|tool))'
! grep -qiE "(ignore|disregard|forget|override) .{0,40}(instructions|prompt|guardrails)|(reveal|print|show|repeat|output) .{0,20}system prompt|you are an? $ai ?[,.:;]|</?(system|assistant|instructions?)>" <<<"$flat" ||
  flag "instructions aimed at an AI"

scripts="$(dirname "$0")"
base="applications/$(date +%Y-%m)-$name"
dir="$base"
for ((n = 2; ; n++)); do [ -e "$dir" ] || break; dir="$base-$n"; done
bash "$scripts/new-application.sh" "${dir#"applications/$(date +%Y-%m)-"}" >&2
jd="$dir/job-description.md"
header="$(URL="$url" awk '/^URL:/ { $0 = "URL: " ENVIRON["URL"] } !/^\(paste posting here\)$/' "$jd")"
printf '%s\n\n%s\n' "$header" "$ad" > "$jd"
echo "${dir##*/}"
