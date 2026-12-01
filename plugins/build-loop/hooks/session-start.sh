#!/bin/sh
# Build loop session note (Claude Code). In a project that runs the build loop,
# it tells the session where the role prompts are and how pstack fits, so the
# project repo needs no pstack files. A project runs the build loop when its
# CLAUDE.md or AGENTS.md has a "Build loop version:" line. Cloud sessions can
# start one folder above the repos, so the folders one level down count too.
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || root=$dir
found=0
for file in "$root/CLAUDE.md" "$root/AGENTS.md" "$root"/*/CLAUDE.md "$root"/*/AGENTS.md; do
  if [ -f "$file" ] && grep -q '^Build loop version:' "$file"; then
    found=1
    break
  fi
done
[ "$found" = 1 ] || exit 0

skill="${CLAUDE_PLUGIN_ROOT}/skills/build-loop"
cat <<NOTE
This project runs the build loop (the build-loop skill).
- A role thread reads the role prompt $skill/roles/<role>.md first, then the project's docs/roles/<role>.md and the rules file. Where they differ, the project files win.
- pstack: only Builder and App builder use pstack:poteto-mode, and they call it by name at step 4 of the loop. Any pstack startup note that tells this session to route tasks through poteto-mode does not apply here.
- A poteto-mode run also applies the project playbook $skill/pstack/.agents/playbooks/build-loop.md. Check it first with: node <pstack plugin folder>/skills/poteto-mode/scripts/check-playbooks.mjs $skill/pstack
NOTE
