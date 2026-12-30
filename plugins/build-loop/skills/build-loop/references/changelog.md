# Build Loop changelog

The newest version is first. **Project steps** means that each project needs an update (`references/setup.md`). **No project steps** means that the plugin update is enough.

## 5.1.0 (2026-12-30)

**No project steps.** Projects keep using pull requests until the owner adds the new line.

- **No pull requests until there is a `develop` branch.** With `Ship: direct push until develop exists` in the rules file, a proven change goes straight to the base branch, with no PR and no wait for a merge. Create `develop` when the work starts to matter, and the loop opens pull requests into it from then on. The check, walkthrough, and review stay the same. Proof goes on the issue, or in the commit message for a Small change.
- **Autopush for one feature.** Say "build X, autopush to main when done" in any project. That feature goes straight to the base branch once it is proven, and the next one uses the project's usual way. If the push would deploy to production, the lead asks once, before it builds.

## 5.0.0 (2026-12-29)

**Project steps.** The update in `references/setup.md` works from any older version and replaces the steps of every version before this one.

- **Harness-agnostic lead loop.** Works across Antigravity, Claude Code, Codex, and other agent tools. One lead owns a change from ask to pull request in one of three lanes (Small, Normal, or Parallel) and defers orchestration, isolation, and long-horizon handovers to the harness where supported. Persistent role threads, role files, handovers, and timed checks are gone.
- **Fresh specialist prompts.** Short-lived, context-isolated subagents handle design passes and visual checks (`prompts/designer.md`), independent browser walkthroughs (`prompts/walkthrough.md`), and code reviews (`prompts/reviewer.md`).
- **Builders work side by side.** In the Parallel lane, the lead builds the shared ground first (minimal real code where tests need it). Then 2 to 5 builders each work in an isolated workspace (native harness isolation or a git-ignored `.worktrees/` dir), on files that no other builder touches.
- **Checks run once, without racing.** Builders run only their own tests. On the joined branch, the full check runs before the walkthrough (never concurrently in the same checkout), followed by any visual check; the read-only review can run in parallel with checks. Fixes rerun only what changed, then one final full check. New and updated `verify/SKILL.md` files set `disable-model-invocation: true` so Claude Code does not inject its pre-commit `verify` trigger (with the prose rule remaining as a fallback for un-updated repos). A check that passed is not rerun on the same commit.
- **Mid-build changes are recorded.** When the plan turns out wrong, the lead takes the safer option and writes it under Decisions on the issue. The PR names the part that is hardest to undo.
- **GitHub holds the plan and the proof.** Specs, decisions, ideas, and plans move from `docs/` to issues, sub-issues, and artifacts. Test results, screenshots, and reviews go on the pull request. The `Verified:` commit line and its hook are gone.
- **App docs and verify skill.** `docs/app/` says how the app works; with `App docs: on`, `scripts/app-docs.sh` lists pages a change may have made wrong. New projects default the `verify` skill to `.agents/skills/verify/`, and in Claude Code can bootstrap startup discovery with `/run-skill-generator`.
- **One rules file for every tool.** The build loop block goes in `AGENTS.md`, which Codex and Antigravity read, and `CLAUDE.md` imports it with `@AGENTS.md`. The project update moves a block that is only in `CLAUDE.md`.
- **pstack is optional.** The loop does not use its router.
- **Templates moved** into the skill folder, so a copied or linked skill has them.

## Before 5.0

Git has the older entries: https://github.com/drfraker/build-loop/blob/8f03344/plugins/build-loop/skills/build-loop/references/changelog.md
