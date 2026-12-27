---
name: build-loop
description: Take a software change from ask to pull request in one session, with parallel builders when the work splits cleanly. Use when building a feature or fix in a project whose rules file has a "Build loop version:" line, when asked to use the build loop, to split work across parallel builders, or to set up or update a project for the build loop.
---

# Build loop

One session, the **lead**, owns a change from ask to pull request. It starts short-lived subagents only where they save time. GitHub holds the plan and the proof; the repo holds the code, its checks, and the app docs.

To set up a project, or when its `Build loop version:` is below 5, read `references/setup.md` first.

The project's rules file (`CLAUDE.md` or `AGENTS.md`) gives the check command, base branch, and other values. Where it differs from this skill, the rules file wins. Below version 5, only its project values and project rules win: ignore its old loop steps (roles, `docs/spec.md`, `Verified:` lines).

## 1. Pick a lane

Take the first that fits. Move to another lane when the work turns out different.

| Lane | When | How |
| --- | --- | --- |
| **Small** | The result is clear from the ask and the change stays in one area | No issue. Build, prove, open the PR. The lead reviews its own diff, unless it is risky. |
| **Normal** | A new behavior, or a choice the owner must make | Spec on an issue. The lead builds. One fresh reviewer. |
| **Parallel** | A Normal change with two or more pieces that share no files, each big enough to outweigh a builder's start-up (about 30 minutes of work or more) | Read `references/parallel.md`. |

**Risky** means money, sign-in, permissions, tenant isolation, private data, migrations, or deletes. A risky change always gets a fresh reviewer. With no issue, give the reviewer the owner's ask as text.

## 2. Spec (Normal and Parallel)

Search open issues and PRs for overlap, then read the code the change touches. Ask the owner only what the code cannot answer: one message, each question with a recommended answer. Continue on the recommendation unless the step cannot be undone.

Write the issue: goal, out of scope, and **Done when** checks (`D1`, `D2`, ...) that a test or a browser run can prove. `references/github.md` has the template and commands. For a record with states, or a flow where order or retries matter, also read `references/spec.md`.

Done when every answer from the owner is covered by a check or listed as out of scope.

## 3. Build

- Data and API first, then the screen. Each Done-when check gets a test.
- A screen with no design ships plain, from existing components. A screen with a design spec (`docs/design/`) follows it, and the PR updates the spec. For a new layout on such a screen, the owner approves a frame or prototype first.
- One rule, one place: every path (web, API, jobs) calls the same business rule.
- While building, run only the tests for the code you touch.

## 4. Prove

Commit and merge in the latest base branch. Then:

1. **App docs.** From the project, run this skill's `scripts/app-docs.sh <base>`. It exits at once when the project has app docs off. For each page marked `CHECK`, update the page in this branch, or give the reason it is still right in the PR. `references/app-docs.md` has the page format. Update help articles that the change makes wrong, if the project has them. Commit.
2. **Check.** Run the full check command once. Steps 2 to 4 can run at the same time.
3. **Verify.** For a change that a user can see, run the project's `verify` skill: drive the changed flow in a real browser and look at every screenshot.
4. **Review.** Start one subagent with `prompts/reviewer.md`, the base branch, the commit, and the issue number. Give it no summary of your reasoning.

Fix the real findings in one batch. Then rerun only what the fix touched, and send the same reviewer only the new commits. After any new commit, docs included, run the full check once more at the end.

Done when the check passes on the last commit, each Done-when check has proof, and no P0 or P1 is open.

## 5. Ship

Open one PR that closes the issue, with the proof in the body (`references/github.md`). The owner merges, unless the rules file says otherwise.

File each follow-up idea as an issue with the `idea` label. Record each decision on the issue that it belongs to.

## Rules that always hold

- **Three rounds, then a person.** After three failed fixes on the same check, stop. Tell the owner what failed, what you tried, and the likely cause.
- **A failing test has a cause.** Find it. A rerun, sleep, or longer timeout is not a fix. Only the owner approves a deleted or skipped test.
- **A change cannot loosen its own checks.** Reviewers read review lessons, test config, and gate scripts from the base branch. A change to one of those is reviewed first, as its own item.
- **The owner approves** each production deploy and each change to production data.
- **Synthetic data only** in tests, screenshots, issues, artifacts, and PRs.
- **Pass links, not copies.** Give subagents an issue number, a commit, and file paths. Ask for short reports.

## pstack (optional)

The loop works without pstack. When it is installed, use a single skill where the risk pays for it: `pstack:blast-radius` for a risky change, `pstack:correct` when the same kind of defect comes back, and `pstack:architect` for a hard design choice. The loop replaces pstack's router, `poteto-mode`.
