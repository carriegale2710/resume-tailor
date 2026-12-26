#!/usr/bin/env bash
# Usage: ./scripts/queue.sh [applications-dir]
# Lists the unticked links in applications/queue.md, one tab-separated line each. Read-only.
#   new     <url>            no application yet
#   resume  <url> <folder>   application exists but is not verified yet
#   done    <url> <folder>   already verified or later, or ticked elsewhere in the queue: just tick it
# Text between ``` lines (pasted ads, examples) is never read as queue items.
# A link matches an application by the tracker "source" column or the "URL:" line of job-description.md.
set -euo pipefail
dir="${1:-$(dirname "$0")/../applications}"
queue="$dir/queue.md"
[ -f "$queue" ] || { echo "No queue file: $queue" >&2; exit 1; }

files=()
[ ! -f "$dir/tracker.csv" ] || files+=(kind=tracker "$dir/tracker.csv")
files+=(kind=ad)
for f in "$dir"/*/job-description.md; do [ ! -f "$f" ] || files+=("$f"); done

# The queue is read twice: ticked lines first, so order in the file does not matter.
gawk -v FPAT='([^,]*)|("([^"]|"")*")' '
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
      if (p[i] != "" && tolower(p[i]) !~ /^(utm_[a-z_]+|gclid|fbclid|gh_src|lever-source|trk|trackingid|refid)(=|$)/) keep = keep "&" p[i]
    return host path (keep == "" ? "" : "?" substr(keep, 2))
  }
  function done_status(id) { return status[id] ~ /^(verified|ready|exported)$/ }
  # Several applications can share a URL: keep the most advanced one.
  function link(key, id) { if (!(key in folder) || done_status(id) || !done_status(folder[key])) folder[key] = id }
  { sub(/\r$/, "") }
  kind == "tracker" && FNR == 1 { for (i = 1; i <= NF; i++) c[$i] = i; next }
  kind == "tracker" {
    id = $(c["id"]); src = $(c["source"]); gsub(/^"|"$/, "", src)
    st = $(c["status"]); gsub(/^"|"$/, "", st); status[id] = st
    if (src ~ /^https?:/) link(norm(src), id)
    next
  }
  kind == "ad" {
    if (FNR <= 5 && /^URL:[ \t]*http/) {
      sub(/^URL:[ \t]*/, ""); sub(/[ \t]+$/, "")
      n = split(FILENAME, part, "/"); link(norm($0), part[n - 1])
    }
    next
  }
  FNR == 1 { fence = 0 }
  match($0, /^[ \t]*(```+|~~~+)/) {
    run = $0; sub(/^[ \t]*/, "", run); mark = substr(run, 1, 1); len = match(run, "[^" mark "]") ? RSTART - 1 : length(run)
    if (!fence) { fence = 1; fch = mark; flen = len; fence_line = FNR; next }
    if (mark == fch && len >= flen && run ~ "^" mark "+[ \t]*$") { fence = 0 }
    next
  }
  fence { next }
  match($0, /^[ \t]*- \[[ xX]\][ \t]+https?:\/\/[^ \t]+/) {
    split(substr($0, RSTART, RLENGTH), part, /\][ \t]+/)
    url = part[2]; key = norm(url); ticked = part[1] !~ / $/
    if (kind == "ticked") {
      if (ticked) { done[key] = ""; if (match($0, / -> [^ \t]+/)) done[key] = substr($0, RSTART + 4, RLENGTH - 4) }
      next
    }
    if (ticked || seen[key]++) next
    if (key in done) print "done\t" url "\t" done[key]
    else if (!(key in folder)) print "new\t" url
    else print (done_status(folder[key]) ? "done" : "resume") "\t" url "\t" folder[key]
    next
  }
  kind == "open" && /https?:\/\/|^[ \t]*- \[ \]/ { print "queue.md:" FNR ": ignored, expected \"- [ ] <url>\"" > "/dev/stderr" }
  END { if (fence) { print "queue.md:" fence_line ": ``` never closed; links below it were not read" > "/dev/stderr"; exit 1 } }
' "${files[@]}" kind=ticked "$queue" kind=open "$queue"
