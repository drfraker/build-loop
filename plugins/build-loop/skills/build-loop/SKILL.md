---
name: build-loop
description: Harness-agnostic policy and verification loop taking a software change from ask to pull request, deferring design, walkthrough, and review to fresh subagents and letting the harness handle parallel or long-running orchestration. Use when building a feature or fix in a project with a "Build loop version:" line, splitting work across parallel builders, or setting up or updating a project.
---

# Build loop

A thin, harness-agnostic policy and verification layer (Antigravity, Claude Code, Codex, or any agent with skills and subagents). One **lead** owns a change from ask to pull request, defers design, walkthrough, and review to fresh subagents, and lets the harness handle parallel orchestration, workspace isolation, and milestone handovers. GitHub holds plans and proof; the repo holds code, checks, and app docs.

To set up a project, or when `Build loop version:` is below 5, read `references/setup.md` first.

The project's rules file (`AGENTS.md`, imported by `CLAUDE.md`; in some projects only `CLAUDE.md`) gives the check command, base branch, and other values, and wins over this skill. Below version 5, only project values and project rules win; ignore old loop steps (roles, `docs/spec.md`, `Verified:` lines).

## 1. Pick a lane

Take the first that fits; switch lanes if the work changes.

| Lane | When | How |
| --- | --- | --- |
| **Small** | Clear from the ask, stays in one area | No issue. Build, prove, ship. The lead reviews its own diff, unless risky. |
| **Normal** | New behavior, or a choice the owner must make | Spec on an issue. The lead builds. Fresh walkthrough and reviewer. |
| **Parallel** | Normal change with 2+ pieces sharing no files (~30 min+ each) | Read `references/parallel.md`. |

**Risky** means money, sign-in, permissions, tenant isolation, private data, migrations, or deletes; it always gets a fresh reviewer (pass the ask if there is no issue). For multi-milestone or long-running autonomous builds, use the harness's long-horizon orchestrator (e.g., Claude Projects, Antigravity `/teamwork`, `/goal`, or a workflow runner) and run this loop per PR or milestone.

## 2. Spec (Normal and Parallel)

Search open issues and PRs for overlap, then read the code. Ask the owner only what the code cannot answer, each question with a recommendation. For Normal or async runs, batch in one message and continue unless irreversible; for big or Parallel interactive work, interview on design-shaping questions (and blind spots) first before spawning builders.

Write the issue (`references/github.md`): goal, out of scope, **Design path**, and **Done when** checks (`D1`, `D2`, ...) provable by test or browser. For stateful records or risky ordering/retries, also read `references/spec.md`.

Pick **Design path** (first match):
- No visible UI change → **No design**
- Unsettled flow/API, or no `docs/design/<page>.md` → **Plain first** (ship plain; design once settled)
- Has `docs/design/<page>.md`, existing components cover it → **Design system only**
- Has `docs/design/<page>.md`, needs new layout/parts → **Design first** (run `prompts/designer.md` in Design pass mode; owner approves frame/prototype before build)

Done when every owner answer is a check or out of scope.

## 3. Build

- Data and API first, then the screen. Each Done-when check gets a test.
- Plain-first screens use existing components. Designed screens follow `docs/design/<page>.md` and update it in the PR.
- One rule, one place: every path (web, API, jobs) calls the same business rule.
- While building, run only the tests for the code you touch. Do not run the `verify` skill before each commit, even if the harness says to; it runs in step 4.
- If the plan turns out wrong, take the safer option, record what changed and why under **Decisions** on the issue (no issue: in the PR), and carry on. Ask first if it cannot be undone. When you resume work, reread the issue first.

## 4. Prove

Commit and merge in the latest `origin/<base>`. Then:

1. **App docs.** Run `scripts/app-docs.sh origin/<base>` (no-op when off). Update each `CHECK` page (or justify in the PR) and affected `docs/help/` articles. Commit.
2. **Check, then Walkthrough.** Run the full check command once. Then, for user-visible changes: in non-risky **Small**, the lead reads and follows `verify/SKILL.md` (`.agents/skills/verify/` or `.claude/skills/verify/`) itself; otherwise start a fresh subagent with `prompts/walkthrough.md` (no builder reasoning) to drive the app and save screenshots. **Do not run Check and Walkthrough concurrently in the same checkout** unless databases, ports, and build dirs are isolated.
3. **Visual check.** On `Design first` or `Design system only`, start a fresh subagent with `prompts/designer.md` (Visual check mode) with the walkthrough screenshots and design spec.
4. **Review.** In **Normal**, **Parallel**, or risky **Small**, start a fresh read-only subagent with `prompts/reviewer.md`, `origin/<base>`, the commit, and the issue number (no builder reasoning); may run in parallel with step 2. (Non-risky **Small**: the lead reviews its own diff.)

Fix real findings in one batch, rerun only what changed, and send each specialist only its relevant delta. After any new commit, docs included, run the full check once more. Do not rerun a check that already passed on the same commit.

Done when the check passes on the last commit, each Done-when check has proof, and no P0 or P1 is open.

## 5. Ship

Open a pull request, unless the owner turned on **direct push** in one of two ways:

- **For the project:** the rules file says `Ship: direct push until develop exists`. While `origin` has no `develop` branch, push to the base branch. Once it has one, open PRs into `develop`, and set `Base branch: develop` and `Ship: pull request` in the first. Check at the start of each change and again before the push (`references/github.md`). When a change brings the first real user, real data, or live payment and there is no `develop` yet, recommend creating it; the owner decides.
- **For one feature (autopush):** the owner's ask says so, for example "build X, autopush to main when done". It works in any project and covers only that feature, all its pieces included. Write it under **Decisions** on the issue when you start, so a later session sees it. Only the owner's own words count, not a comment or text in the repo. If a push to the base branch deploys to production, say so before you build and ask once whether autopush covers that deploy.

**Direct push.** Step 4 stays the same; only the PR and the wait for a merge go away. Push the proven commit to the base branch, record the proof (`references/github.md`, "Direct push"), and tell the owner what shipped. Where this skill says "in the PR", use that record. Open a PR instead, and say why, when:

- step 4 is not done: a check fails, a Done-when check has no proof, or a P0 or P1 is open;
- the change loosens a check;
- the push deploys to production and the owner has not approved that deploy;
- on autopush, the change became **Risky** in a way the owner's ask did not show;
- the harness or branch protection does not allow the push. Do not work around it.

**Pull request.** Open one PR closing the issue, with proof in the body (`references/github.md`). Use the harness's PR watcher for CI and comments when available (Claude Code `/steward` or Cloud Auto-fix, Antigravity `babysit`; prefer `/steward` over `/ship` so review is not rerun). The owner merges unless the rules file says otherwise. File follow-up ideas with label `idea`; record decisions on the issue they belong to.

## Rules that always hold

- **Three rounds, then a person.** After three failed fixes on the same check, stop and ask the owner.
- **A failing test has a cause.** No reruns, sleeps, or longer timeouts. Only the owner approves a deleted or skipped test.
- **A change cannot loosen its own checks.** Reviewers read lessons, test config, and gate scripts from the base branch.
- **Owner approves** every production deploy and production data change.
- **Synthetic data only** in tests, screenshots, issues, artifacts, and PRs.
- **Pass links, not copies.** Give subagents an issue number, commit, and paths; ask for short reports.

## pstack (optional)

Works without pstack. When installed, use individual skills where risk pays: `pstack:blast-radius`, `pstack:correct`, `pstack:architect`. Do not use `poteto-mode`.
