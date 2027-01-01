#!/usr/bin/env bash
# Usage: ./scripts/queue.sh [--ad <url>] [applications-dir]
# Lists the unticked links in applications/queue.md, one tab-separated line each. Read-only.
#   new     <url> <ad>       no application yet; <ad> says where the ad text comes from:
#                            pasted (under the link), fetch, or paste (Seek and LinkedIn are never fetched)
#   resume  <url> <folder>   application exists but is not verified yet
#   done    <url> <folder>   already verified or later, or ticked elsewhere in the queue: just tick it
# With --ad, prints the ad text pasted under that link instead; exits 1 if there is none.
# Text between ``` lines (pasted ads, examples) is never read as queue items.
# A link matches an application by the tracker "source" column or the "URL:" line of job-description.md.
set -euo pipefail
want=
if [ "${1:-}" = --ad ]; then want="${2:?--ad needs a URL}"; shift 2; fi
dir="${1:-$(dirname "$0")/../applications}"
queue="$dir/queue.md"
[ -f "$queue" ] || { echo "No queue file: $queue" >&2; exit 1; }

files=()
[ ! -f "$dir/tracker.csv" ] || files+=(kind=tracker "$dir/tracker.csv")
files+=(kind=ad)
for f in "$dir"/*/job-description.md; do [ ! -f "$f" ] || files+=("$f"); done

# The queue is read twice: ticked lines and pasted ads first, so order in the file does not matter.
WANT="$want" awk -v FPAT='([^,]*)|("([^"]|"")*")' '
  # Comparison key only; the original URL is what gets printed.
  function norm(u,   host, path, query, n, i, p, keep) {
    sub(/#.*/, "", u); sub(/^[A-Za-z]+:\/\//, "", u)
    if (i = index(u, "?")) { query = substr(u, i + 1); u = substr(u, 1, i - 1) }
    host = u; sub(/\/.*/, "", host)
    path = substr(u, length(host) + 1); sub(/\/+$/, "", path)
    host = tolower(host); sub(/^www\./, "", host)
    if (host ~ /\.linkedin\.com$/) host = "linkedin.com"
    sub(/^\/([a-z][a-z][-_][A-Za-z][A-Za-z]|en)\//, "/", path)
    # Seek and LinkedIn keep the job id in the path, so the whole query is noise.
    if (host ~ /(^|\.)seek\./ && path ~ /\/job\/[0-9]+$/ || host == "linkedin.com" && path ~ /^\/jobs\/view\//) query = ""
    n = split(query, p, "&")
    for (i = 1; i <= n; i++)
      if (p[i] != "" && tolower(p[i]) !~ /^(utm_[a-z]+|gclid|fbclid|gh_src|lever-source|trk|trackingid|refid)(=|$)/) keep = keep "&" p[i]
    return host path keep
  }
  { sub(/\r$/, "") }
  kind == "tracker" && FNR == 1 { for (i = 1; i <= NF; i++) c[$i] = i; next }
  kind == "tracker" {
    id = $(c["id"]); src = $(c["source"]); gsub(/^"|"$/, "", src)
    status[id] = $(c["status"])
    if (src ~ /^https?:/) folder[norm(src)] = id
    next
  }
  kind == "ad" {
    if (FNR <= 5 && /^URL:[ \t]*http/) {
      sub(/^URL:[ \t]*/, ""); sub(/[ \t]+$/, "")
      n = split(FILENAME, part, "/"); folder[norm($0)] = part[n - 1]
    }
    next
  }
  kind == "open" && FNR == 1 && ENVIRON["WANT"] != "" {
    if (fence) exit
    key = norm(ENVIRON["WANT"]); if (!(key in ad)) { missing = 1; exit }
    printf "%s", ad[key]; exit
  }
  FNR == 1 { fence = 0; under = "" }
  /^[ \t]*```/ { fence = !fence; fence_line = FNR; if (!fence) under = ""; next }
  fence { if (kind == "ticked" && under != "" && (under in ad || /[^ \t]/)) ad[under] = ad[under] $0 "\n"; next }
  match($0, /^[ \t]*- \[[ xX]\][ \t]+https?:\/\/[^ \t]+/) {
    split(substr($0, RSTART, RLENGTH), part, /\][ \t]+/)
    url = part[2]; key = norm(url); ticked = part[1] !~ / $/
    if (kind == "ticked") {
      under = key in ad ? "" : key
      if (ticked) { done[key] = ""; if (match($0, / -> [^ \t]+/)) done[key] = substr($0, RSTART + 4, RLENGTH - 4) }
      next
    }
    if (ticked || seen[key]++) next
    if (key in done) print "done\t" url "\t" done[key]
    else if (!(key in folder)) print "new\t" url "\t" (key in ad ? "pasted" : key ~ /^([^\/]*\.)?(seek\.(com|com\.au|co\.nz)|linkedin\.com|lnkd\.in)(:[0-9]+)?([\/&]|$)/ ? "paste" : "fetch")
    else print (status[folder[key]] ~ /^(verified|ready|exported)$/ ? "done" : "resume") "\t" url "\t" folder[key]
    next
  }
  /[^ \t]/ { under = "" }
  kind == "open" && /https?:\/\/|^[ \t]*- \[ \]/ { print "queue.md:" FNR ": ignored, expected \"- [ ] <url>\"" > "/dev/stderr" }
  END {
    if (missing) { print "No pasted ad under " ENVIRON["WANT"] > "/dev/stderr"; exit 1 }
    if (fence) { print "queue.md:" fence_line ": ``` never closed; links below it were not read" > "/dev/stderr"; exit 1 }
  }
' "${files[@]}" kind=ticked "$queue" kind=open "$queue"
