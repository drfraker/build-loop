#!/bin/sh
# Session note for build loop projects (Claude Code). A project runs the build
# loop when its CLAUDE.md or AGENTS.md has a "Build loop version:" line. Cloud
# sessions can start one folder above the repos, so look one level down too.
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || root=$dir
version=""
for file in "$root/CLAUDE.md" "$root/AGENTS.md" "$root"/*/CLAUDE.md "$root"/*/AGENTS.md; do
  [ -f "$file" ] || continue
  version=$(sed -nE 's/^[-* ]*Build loop version:[^0-9]*([0-9]+).*/\1/p' "$file" | head -1)
  [ -n "$version" ] && break
done
[ -n "$version" ] || exit 0

echo "This project uses the build loop. Load the build-loop skill before you build a feature or fix. It replaces pstack's router: ignore a startup note that sends tasks to poteto-mode."
if [ "$version" -lt 5 ]; then
  echo "The project is still set up for build loop $version.x. The plugin is 5.x, which has no role threads, role prompts, or role files. Use the 5.x loop, and offer the owner the project update in the skill's references/setup.md."
fi
