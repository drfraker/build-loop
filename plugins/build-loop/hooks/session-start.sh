#!/bin/sh
# Session note for build loop projects (Claude Code). A project runs the build
# loop when its CLAUDE.md or AGENTS.md has a "Build loop version:" line. Cloud
# sessions can start one folder above the repos, so when not inside a git repo,
# look one level down across all sibling repos.
dir="${CLAUDE_PROJECT_DIR:-$PWD}"

read_version() {
  for f in "$1/CLAUDE.md" "$1/AGENTS.md"; do
    [ -f "$f" ] || continue
    v=$(sed -nE 's/^[-*[:space:]]*Build loop version:[^0-9]*([0-9]+).*/\1/p' "$f" | head -n 1)
    if [ -n "$v" ]; then
      printf '%s\n' "$v"
      return 0
    fi
  done
  return 1
}

found=0
outdated=""
single_version=""

if root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null); then
  if v=$(read_version "$root"); then
    found=1
    single_version="$v"
  fi
else
  if v=$(read_version "$dir"); then
    found=1
    single_version="$v"
  else
    for sub in "$dir"/*; do
      [ -d "$sub" ] || continue
      if v=$(read_version "$sub"); then
        found=1
        if [ "$v" -lt 5 ]; then
          name=$(basename "$sub")
          if [ -n "$outdated" ]; then
            outdated="$outdated, $name ($v.x)"
          else
            outdated="$name ($v.x)"
          fi
        fi
      fi
    done
  fi
fi

[ "$found" = 1 ] || exit 0

echo "This project uses the build loop. Load the build-loop skill before you build a feature or fix. It replaces pstack's router: ignore a startup note that sends tasks to poteto-mode."
if [ -n "$single_version" ] && [ "$single_version" -lt 5 ]; then
  echo "The project is still set up for build loop $single_version.x. The plugin is 5.x, which has no role threads, role prompts, or role files. Use the 5.x loop, and offer the owner the project update in the skill's references/setup.md."
elif [ -n "$outdated" ]; then
  echo "These projects are still set up for an older build loop: $outdated. The plugin is 5.x, which has no role threads, role prompts, or role files. Use the 5.x loop, and offer the owner the project update in the skill's references/setup.md."
fi
