#!/usr/bin/env bash
# Lists the app docs pages that a branch may have made wrong.
# Usage: app-docs.sh <base ref>     (run anywhere inside the project)
# Reports only: exit 0 when it ran, 2 on a usage error. Needs git, nothing else.
set -uo pipefail

base="${1:-}"
[ -n "$base" ] || { echo "usage: app-docs.sh <base ref>" >&2; exit 2; }
root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "not in a git repository" >&2; exit 2; }
cd "$root" || exit 2
fork=$(git merge-base "$base" HEAD 2>/dev/null) || { echo "no common commit with '$base' (fetch it first)" >&2; exit 2; }

switch=""
for f in CLAUDE.md AGENTS.md; do
  [ -f "$f" ] || continue
  switch=$(grep -iE '^[[:space:]]*([-*][[:space:]]+)?([*`]+)?App docs:([*`]+)?' "$f" 2>/dev/null | head -n 1 || true)
  [ -n "$switch" ] && break
done
clean=$(printf '%s\n' "$switch" | tr -d '*`')
if ! printf '%s\n' "$clean" | grep -iqE 'App docs:[[:space:]]*on([^[:alnum:]_-]|$)'; then
  echo "App docs: off"
  exit 0
fi
dir=$(printf '%s\n' "$clean" | sed -nE 's/.*[Aa][Pp][Pp] [Dd][Oo][Cc][Ss]:[[:space:]]*[Oo][Nn][[:space:]]*\(([^)]+)\).*/\1/p')
dir=$(printf '%s' "$dir" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//; s#^(\./)+##; s#/*$##')
dir="${dir:-docs/app}"

# The globs under "covers:" in a page's front matter.
covers() {
  awk '{ sub(/\r$/, "") }
       NR==1 { if ($0 != "---") exit; next }
       $0=="---" { exit }
       /^covers:[ \t]*$/ { on=1; next }
       /^[^ \t-]/ { on=0 }
       on && /^[ \t]*-[ \t]+/ {
         sub(/^[ \t]*-[ \t]+/, "")
         sub(/[ \t]+$/, "")
         if (length($0) >= 2 &&
             ((substr($0, 1, 1) == "\"" && substr($0, length($0), 1) == "\"") ||
              (substr($0, 1, 1) == "\047" && substr($0, length($0), 1) == "\047"))) {
           $0 = substr($0, 2, length($0) - 2)
         }
         print
       }' "$1"
}

# Committed, staged, unstaged, and new files, compared with the fork point.
changed=$( { git -c core.quotePath=false diff --name-only --no-renames "$fork"
             git -c core.quotePath=false ls-files --others --exclude-standard; } | sort -u)
matching() { # files that changed and match a glob
  { git -c core.quotePath=false diff --name-only --no-renames "$fork" -- ":(glob)$1" 2>/dev/null
    git -c core.quotePath=false ls-files --others --exclude-standard -- ":(glob)$1" 2>/dev/null; } | sort -u
}

covered=""; pages=0
while IFS= read -r page; do
  [ -n "$page" ] || continue
  pages=$((pages + 1)); hits=""
  while IFS= read -r glob; do
    [ -n "$glob" ] || continue
    [ -n "$(git ls-files --cached --others --exclude-standard -- ":(glob)$glob" 2>/dev/null | head -1)" ] || echo "DEAD $page: $glob"
    hits="$hits$(matching "$glob")"$'\n'
  done < <(covers "$page")
  hits=$(printf '%s' "$hits" | sed '/^$/d' | sort -u)
  [ -n "$hits" ] || continue
  covered="$covered$hits"$'\n'
  if grep -qxF -- "$page" <<<"$changed"; then
    echo "OK $page"
  else
    echo "CHECK $page"
    printf '%s\n' "$hits" | head -5 | sed 's/^/  /'
    n=$(printf '%s\n' "$hits" | wc -l | tr -d ' ')
    [ "$n" -le 5 ] || echo "  ... and $((n - 5)) more"
  fi
done < <(find "$dir" -name '*.md' -type f 2>/dev/null | sed 's#^\./##' | sort)

rest=$(printf '%s\n' "$changed" | awk -v dir="$dir/" 'NF && index($0, dir) != 1' \
  | grep -vxF -f <(printf '%s\n' "$covered" | sed '/^$/d'; echo '//none//') || true)
if [ -n "$rest" ]; then
  echo "NONE $(printf '%s\n' "$rest" | wc -l | tr -d ' ') changed files have no page:"
  printf '%s\n' "$rest" | head -10 | sed 's/^/  /'
fi
[ "$pages" -gt 0 ] || echo "No pages in $dir yet."
exit 0
