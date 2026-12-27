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

switch=$(cat AGENTS.md CLAUDE.md 2>/dev/null | grep -m1 -E '^[-* ]*App docs:') || switch=""
case "$switch" in
  *"App docs: on"*) ;;
  *) echo "App docs: off"; exit 0 ;;
esac
dir=$(printf '%s\n' "$switch" | sed -nE 's/.*App docs: on \(([^)]+)\).*/\1/p')
dir="${dir:-docs/app}"; dir="${dir%/}"

# The globs under "covers:" in a page's front matter.
covers() {
  awk '{ sub(/\r$/, "") }
       NR==1 { if ($0 != "---") exit; next }
       $0=="---" { exit }
       /^covers:/ { on=1; next }
       /^[^ \t-]/ { on=0 }
       on && /^[ \t]*-[ \t]+/ { sub(/^[ \t]*-[ \t]+/, ""); gsub(/^["\047]|["\047][ \t]*$/, ""); print }' "$1"
}

# Committed, staged, unstaged, and new files, compared with the fork point.
changed=$( { git -c core.quotePath=false diff --name-only --no-renames "$fork"
             git -c core.quotePath=false ls-files --others --exclude-standard; } | sort -u)
matching() { # files that changed and match a glob
  { git -c core.quotePath=false diff --name-only --no-renames "$fork" -- ":(glob)$1"
    git -c core.quotePath=false ls-files --others --exclude-standard -- ":(glob)$1"; } | sort -u
}

covered=""; pages=0
while IFS= read -r page; do
  [ -n "$page" ] || continue
  pages=$((pages + 1)); hits=""
  while IFS= read -r glob; do
    [ -n "$glob" ] || continue
    [ -n "$(git ls-files --cached --others --exclude-standard -- ":(glob)$glob" | head -1)" ] || echo "DEAD $page: $glob"
    hits="$hits$(matching "$glob")"$'\n'
  done < <(covers "$page")
  hits=$(printf '%s' "$hits" | sed '/^$/d' | sort -u)
  [ -n "$hits" ] || continue
  covered="$covered$hits"$'\n'
  if printf '%s\n' "$changed" | grep -qxF -- "$page"; then
    echo "OK $page"
  else
    echo "CHECK $page"
    printf '%s\n' "$hits" | head -5 | sed 's/^/  /'
    n=$(printf '%s\n' "$hits" | wc -l | tr -d ' ')
    [ "$n" -le 5 ] || echo "  ... and $((n - 5)) more"
  fi
done < <(find "$dir" -name '*.md' -type f 2>/dev/null | sort)

rest=$(printf '%s\n' "$changed" | awk -v dir="$dir/" 'NF && index($0, dir) != 1' \
  | grep -vxF -f <(printf '%s\n' "$covered" | sed '/^$/d'; echo '//none//') || true)
if [ -n "$rest" ]; then
  echo "NONE $(printf '%s\n' "$rest" | wc -l | tr -d ' ') changed files have no page:"
  printf '%s\n' "$rest" | head -10 | sed 's/^/  /'
fi
[ "$pages" -gt 0 ] || echo "No pages in $dir yet."
exit 0
