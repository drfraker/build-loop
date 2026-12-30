# Set up or update a project

Work on a branch and open one pull request. The repo gets few files: the rules block, the check command, seed data and fakes, the `verify` skill, review lessons, and app docs when they are on.

## New project

1. **Ask**, in one message, with a recommended answer for each: what the product does and for whom; what the first version must do and must not do; the stack, database, and outside services; personal, health, or payment data and the laws that apply; user roles; who merges; direct push to the base branch or pull requests (recommend direct push until the first real user, real data, or live payment, and pull requests if the app already has any of these); app docs on or off (recommend on). Read the code and any spec first, and skip what they answer.
2. **Check command.** One command runs lint, types, and all tests, and CI runs the same one. Prove it: break one test, run it, see a non-zero exit code, and put the test back. Repeat for lint and types. Docs, scripts, and config changes run it too.
3. **Seed data and fakes.** One command rebuilds a local database with synthetic users for each role and sample records. Each outside service (payments, mail, AI) sits behind one interface with a fake, so the app runs with no outside account. Production hosting waits until the app is ready for real users.
4. **Verify skill.** See below.
5. **Worktree setup.** One command that gives a new worktree its own dependencies, database name, and port (manual worktrees go in a git-ignored `.worktrees/` folder inside the repo root; harnesses with native isolated workspaces such as Antigravity `/swarm` or `/teamwork` handle isolation automatically). Prove it: run the tests in two worktrees at the same time.
6. **Rules block.** Copy `templates/agent-rules-snippet.md` into `AGENTS.md` at the repo root and fill it in. Codex and Antigravity read `AGENTS.md`, not `CLAUDE.md`. For Claude Code, put the line `@AGENTS.md` at the top of `CLAUDE.md` (create it if needed), outside any code block, and keep only Claude-specific rules below it. Never keep the block in both files: the scripts read `CLAUDE.md` first, so an old copy there wins. The version is the first entry in `references/changelog.md`. If a rules file is generated, change its source.
7. **Review lessons.** Copy `templates/review-lessons.md` to the path that the rules block names.
8. **GitHub.** Create the `idea` label: `gh api 'repos/{owner}/{repo}/labels' -f name=idea -f color=c5def5` (422 means that it exists). Write the first feature issue, and one issue for each idea that came up.
9. **App docs**, when on: write a page for each area that exists and works now (`references/app-docs.md`). Optionally wire `scripts/app-docs.sh` into CI or a harness lifecycle hook (for example `.agents/hooks.json` in Antigravity) so doc checks run automatically.

Done when the check command has failed on purpose and then passed, the verify skill has run once, and the owner has the PR and a list of open questions.

## The verify skill

It lives in the repo, at `.agents/skills/verify/SKILL.md` with its scripts beside it. Because Claude Code scans `.claude/skills/` for project skills, link it there when using Claude Code (`mkdir -p .claude/skills && ln -s ../../.agents/skills/verify .claude/skills/verify`). Existing Claude-only projects may keep `.claude/skills/verify/` directly. Set `disable-model-invocation: true` in `verify/SKILL.md` frontmatter: it stops Claude Code from injecting its built-in "run `verify` before each commit" instruction, while humans can still run `/verify` and Step 4 (`SKILL.md` / `prompts/walkthrough.md`) reads `verify/SKILL.md` directly. In Claude Code, run `/run-skill-generator` first to empirically discover and record clean-environment build/start/stop steps (`.claude/skills/run-<name>/`), then build `.agents/skills/verify/SKILL.md` on top of that recipe so it satisfies every bullet below. Outside Claude Code (or when installed), `pstack:create-verification-skill` can write it directly. It must:

- **Start** the database, the fakes, fresh seed data, built assets, the app, and a queue worker if the app has one. End with `ready`, or the log to read. Refuse to rebuild a database that is not local or for tests.
- **Drive** a real browser. Sign in a seed user once and keep the session. Find elements by role and label. Wait for an element or the network, never for a fixed time.
- **Fail** on a page error, a console error, an unexpected HTTP response of 400 or more, and a phone page that scrolls sideways.
- **Save** full-page screenshots at desktop width in light mode and at 390 px in dark mode, when the app has one, in a git-ignored folder.
- **List** each user flow: how to reach it and what proves that it works. A change that adds or moves a flow updates this list.
- **Stop** what it started. Use a port from the environment, so that two worktrees can run at once.

For a native app: a simulator UI test with in-memory sample data walks the changed screens and saves screenshots.

Prove it with one run on a working flow and one on a flow that you broke on purpose.

## Update a project from 4.x or older

First look for an earlier update that stopped: an open PR, an update branch, or an open issue named "Project record before build loop 5". Continue it.

### 1. List, and get the owner's OK

Change nothing yet. Read these, where they exist:

| Old file | Where its content goes |
| --- | --- |
| `docs/spec.md`, work not finished | A feature issue for each section, with its Done-when checks and design link |
| `docs/spec.md`, work that shipped | App docs, when on: the rules and flows that are still true. Off: only the record issue |
| `docs/decisions.md` | Still open: an issue each. Still binding on new code: a line in the rules file. History: only the record issue |
| Idea lists, backlogs, "later" notes | An `idea` issue each |
| `docs/plans/` | Unfinished: an artifact on its feature issue. Finished: only the record issue |
| `docs/roles/` | Project rules: the rules file. Notes: a rule, a lesson, an app docs page, or an issue. Work in flight and open findings: issues |
| Rules file, old loop sections | Replace them with the new block, in `AGENTS.md` (step 6 of "New project"). Keep every project value and every rule that the skill does not have. Move rules that every tool needs from `CLAUDE.md` to `AGENTS.md`, and leave the import and the Claude-specific rules |
| Project instructions and project memory (outside the repo) | Read them, or ask the owner to paste them. Each rule that the skill does not have: the rules file. Standing approvals: `Merges:`. Each item on the "waiting on owner" list: an issue |
| `docs/review-rules.md` (1.x) | Review lessons, each with a trigger |
| `.agents/playbooks/build-loop.md`, copied role prompts, `.claude/pstack-models.md` with only `session hook: off` | Nowhere |

`docs/review-lessons.md`, `docs/design/`, `docs/help/`, and the `verify` skill stay. Files can have other names; read the rules file and the docs folder to find them.

Then find every other file that names one of the old paths, roles, or the `Verified:` line: `git grep -nE 'docs/(spec|decisions|plans|roles|review-rules)|playbooks/build-loop|pstack-models|Verified:|verified-trailer'`. Tests, CI, scripts, and hooks can depend on them. Also list the open PRs and branches that change an old file. They merge first, or their changes move too.

The 4.x ground rules hold a few rules that the skill does not repeat: a new gate only logs until the owner turns it on; the product name lives in one config value; the owner can freeze features before a launch. Ask the owner which ones to keep in the rules file.

Show the owner the list: what moves where, how many issues it makes, what gets deleted, and what is unclear. If the repo is public, or is more public than its old notes, say so. **Wait for the OK.** This is the one step that does not continue on the recommendation.

### 2. Move

1. **Record issue.** Create one issue, "Project record before build loop 5", with a permalink to each old file at the current commit of the base branch: `https://github.com/<owner>/<repo>/blob/<full sha>/<path>`. Git keeps these files, so nothing is lost. Close it when the update merges.
2. **Issues.** Create the issues, and check each title against the open ones first. Keep the old IDs in the text (`was S4.2`), because tests and commits name them. After each one, add a line to the record issue: old section, new issue. A stopped update continues from that list.
3. **Files.** On the branch: write the new rules block and app docs, fix the files from the grep, and delete the old files.
4. **Check the parts of "New project" that the repo lacks**: a check command that fails, the verify skill (ensure existing `verify/SKILL.md` sets `disable-model-invocation: true`, and symlink `.claude/skills/verify` if moved under `.agents/skills/verify`), worktree setup.

### 3. Prove

- Go through each old file heading by heading at the permalink. Each heading has a new place, or "record only" in the PR.
- Compare the old and new rules file. Each removed line is in the skill, moved, or named in the PR.
- The grep from step 1 finds only what is meant to stay.
- The full check passes.
- Just before the merge, compare the old files at the recorded commit with the tip of the base branch: `git diff <sha> origin/<base> -- <old files>`. Move anything new, and add its permalink.

Give the owner this list for outside the repo: once their rules have moved, remove the ground rules, the Coordinator line, and role prompts from the project instructions, and use "Follow the build-loop skill"; stop the timed Reviewer checks; archive the role threads once their work in flight has an issue. pstack can stay or go.
