#!/usr/bin/env bash
# Behavioral tests for app-docs.sh and session-start.sh using temp git repos.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APPDOCS="$ROOT/plugins/build-loop/skills/build-loop/scripts/app-docs.sh"
SESSION="$ROOT/plugins/build-loop/hooks/session-start.sh"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/build-loop-tests.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }

make_repo() {
  local dir="$1"
  mkdir -p "$dir"
  git init -q -b main "$dir"
  git -C "$dir" config user.email t@example.com
  git -C "$dir" config user.name Test
}

# --- app-docs.sh ---
git init -q --bare "$TMP/origin.git"
make_repo "$TMP/work"
git -C "$TMP/work" remote add origin "$TMP/origin.git"

# Missing arg exits 2
set +e
(cd "$TMP/work" && bash "$APPDOCS") >/dev/null 2>&1
rc=$?
set -e
[ "$rc" -eq 2 ] || fail "missing arg returned $rc, expected 2"

mkdir -p "$TMP/work/app/billing" "$TMP/work/app/auth" "$TMP/work/app/other" "$TMP/work/docs/app" "$TMP/work/docs/custom"
echo "b1" > "$TMP/work/app/billing/calc.js"
echo "a1" > "$TMP/work/app/auth/login.js"
echo "o1" > "$TMP/work/app/other/misc.js"
cat > "$TMP/work/docs/app/billing.md" <<'EOF'
---
covers:
  - app/billing/**
---
# Billing
EOF
cat > "$TMP/work/docs/app/auth.md" <<'EOF'
---
covers:
  - app/auth/**
  - app/nonexistent/**
---
# Auth
EOF
cat > "$TMP/work/docs/custom/other.md" <<'EOF'
---
covers:
  - app/other/**
---
# Other
EOF
cat > "$TMP/work/CLAUDE.md" <<'EOF'
- Build loop version: 5.0.0
- App docs: off
EOF
git -C "$TMP/work" add -A
git -C "$TMP/work" commit -q -m "base"
git -C "$TMP/work" push -q -u origin main

# Off and lookalike values must stay off
for line in \
  "- App docs: off" \
  "- App docs: onboarding" \
  "- App docs: only" \
  "- App docs: on-demand" \
  "- App docs: on_demand"
do
  printf '%s\n' "- Build loop version: 5.0.0" "$line" > "$TMP/work/CLAUDE.md"
  out="$(cd "$TMP/work" && bash "$APPDOCS" origin/main)"
  [ "$out" = "App docs: off" ] || fail "expected off for '$line', got '$out'"
done

# Switch formatting variants (plain, bold, backticked whole line, trailing punctuation)
git -C "$TMP/work" checkout -q -b feat
echo "b2" > "$TMP/work/app/billing/calc.js"
echo "a2" > "$TMP/work/app/auth/login.js"
echo "updated" >> "$TMP/work/docs/app/auth.md"
echo "o2" > "$TMP/work/app/other/misc.js"
git -C "$TMP/work" add -A
git -C "$TMP/work" commit -q -m "feat changes"

# Advance origin/main so merge-base excludes upstream-only commits
git -C "$TMP/work" checkout -q main
echo "upstream" > "$TMP/work/upstream.txt"
git -C "$TMP/work" add upstream.txt
git -C "$TMP/work" commit -q -m "upstream"
git -C "$TMP/work" push -q origin main
git -C "$TMP/work" checkout -q feat

for line in \
  "- App docs: on" \
  "- **App docs:** on" \
  '- `App docs: on`' \
  "- App docs: on." \
  "- App docs: on," \
  "- App docs: on;"
do
  printf '%s\n' "- Build loop version: 5.0.0" "$line" > "$TMP/work/CLAUDE.md"
  printf '%s\n' "- Build loop version: 5.0.0" "- App docs: off" > "$TMP/work/AGENTS.md"
  out="$(cd "$TMP/work" && bash "$APPDOCS" origin/main)"
  grep -qx "CHECK docs/app/billing.md" <<<"$out" || fail "missing CHECK billing for '$line': $out"
  grep -qx "OK docs/app/auth.md" <<<"$out" || fail "missing OK auth for '$line': $out"
  grep -qx "DEAD docs/app/auth.md: app/nonexistent/\*\*" <<<"$out" || fail "missing DEAD glob for '$line': $out"
  grep -q "^NONE " <<<"$out" || fail "missing NONE for '$line': $out"
  grep -q "upstream.txt" <<<"$out" && fail "upstream.txt leaked into NONE for '$line'"
done

# Custom directory
printf '%s\n' "- Build loop version: 5.0.0" "- App docs: on (./docs/custom/)" > "$TMP/work/CLAUDE.md"
out="$(cd "$TMP/work" && bash "$APPDOCS" origin/main)"
grep -qx "CHECK docs/custom/other.md" <<<"$out" || fail "custom dir failed: $out"

# Shared rules file: the block is in AGENTS.md, and CLAUDE.md only imports it
printf '%s\n' "@AGENTS.md" "" "## Claude Code" > "$TMP/work/CLAUDE.md"
printf '%s\n' "- Build loop version: 5.0.0" "- App docs: on" > "$TMP/work/AGENTS.md"
out="$(cd "$TMP/work" && bash "$APPDOCS" origin/main)"
grep -qx "CHECK docs/app/billing.md" <<<"$out" || fail "block in AGENTS.md behind an import was not read: $out"

# Rename handling (--no-renames reports old and new paths)
git -C "$TMP/work" mv app/billing/calc.js app/billing/renamed.js
printf '%s\n' "- Build loop version: 5.0.0" "- App docs: on" > "$TMP/work/CLAUDE.md"
out="$(cd "$TMP/work" && bash "$APPDOCS" origin/main)"
grep -qx "  app/billing/calc.js" <<<"$out" || fail "rename old path missing: $out"
grep -qx "  app/billing/renamed.js" <<<"$out" || fail "rename new path missing: $out"

# --- session-start.sh ---
make_repo "$TMP/s5"
echo "- Build loop version: 5.0.0" > "$TMP/s5/CLAUDE.md"
out5="$(CLAUDE_PROJECT_DIR="$TMP/s5" sh "$SESSION")"
grep -q "Load the build-loop skill" <<<"$out5" || fail "s5 missing startup note: $out5"
grep -q "still set up for" <<<"$out5" && fail "s5 unexpected upgrade warning: $out5"

make_repo "$TMP/shared"
echo "@AGENTS.md" > "$TMP/shared/CLAUDE.md"
echo "- Build loop version: 4.1.0" > "$TMP/shared/AGENTS.md"
outs="$(CLAUDE_PROJECT_DIR="$TMP/shared" sh "$SESSION")"
grep -q "still set up for build loop 4.x" <<<"$outs" || fail "version in AGENTS.md behind an import was not read: $outs"

make_repo "$TMP/s4"
echo "- **Build loop version:** 4.1.0" > "$TMP/s4/CLAUDE.md"
out4="$(CLAUDE_PROJECT_DIR="$TMP/s4" sh "$SESSION")"
grep -q "still set up for build loop 4.x" <<<"$out4" || fail "s4 missing upgrade warning: $out4"

mkdir -p "$TMP/s4/nested"
echo "- Build loop version: 3.0.0" > "$TMP/s4/nested/AGENTS.md"
out4_nested="$(CLAUDE_PROJECT_DIR="$TMP/s4/nested" sh "$SESSION")"
grep -q "still set up for build loop 4.x" <<<"$out4_nested" || fail "git repo subdir did not use repo root: $out4_nested"

mkdir -p "$TMP/parent/repoA" "$TMP/parent/repoB" "$TMP/parent/repoC"
echo "- Build loop version: 5.0.0" > "$TMP/parent/repoA/CLAUDE.md"
echo "- Build loop version: 4.1.0" > "$TMP/parent/repoB/AGENTS.md"
echo "- Build loop version: 3.2.0" > "$TMP/parent/repoC/CLAUDE.md"
outp="$(CLAUDE_PROJECT_DIR="$TMP/parent" sh "$SESSION")"
grep -q "repoB (4.x)" <<<"$outp" || fail "parent missing repoB: $outp"
grep -q "repoC (3.x)" <<<"$outp" || fail "parent missing repoC: $outp"
grep -q "repoA" <<<"$outp" && fail "parent flagged up-to-date repoA: $outp"

echo "OK: all app-docs.sh and session-start.sh tests passed"
