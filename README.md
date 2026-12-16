# Build Loop

A plugin for Claude and Codex for running a software project with one human owner and a few AI agent threads (Builder, Planner, Reviewer, Designer, Docs, Walkthrough tester). Every change goes around the same loop:

Ask → Spec → Design path → Build and design → **Verify, then push** → Notify → Check → Return

Each change runs end to end in a real browser before the push. Each commit says how it was verified. The reviewer checks against the rules as they were before the change.

Each change gets a design path: new work ships plain first, and a visible change to a page that already has a design starts with design. Each role keeps its state in a role file in the repo, so its thread can be replaced when it gets long or slow. A big slice can be split by a Planner thread into pieces that several builders build at once, with the Planner checking main as the pieces merge.

## Install

You install the plugin once, and it serves all your projects. Each project then keeps only its own facts in its repo (see "Use in a project"). Pick the install that fits where you work.

Build Loop needs the pstack plugin. Install it in the same place (see "pstack").

| Where you work | Install | Reaches |
| --- | --- | --- |
| The Claude desktop app or claude.ai | On your account | Chat, cloud tasks, and Claude Code signed in to the same account |
| Claude Code on one computer | In Claude Code | Every project on that computer, or one repo |
| Codex on one computer | In Codex | Codex on that computer |
| Another agent tool | Copy the skill folder | That tool |

### On your Claude account (desktop app or claude.ai)

This is the install to use for cloud tasks. A cloud session does not load plugins that you installed on your computer, or plugins that a repo turns on.

1. Open **Customize > Plugins**.
2. Choose **Add > Add marketplace** and enter `drfraker/build-loop`.
3. Add the **build-loop** plugin from that marketplace.
4. Turn on **Sync automatically** for the marketplace, so new versions arrive with no step from you.

### In Claude Code

```text
/plugin marketplace add drfraker/build-loop
/plugin install build-loop@build-loop
```

The install asks for a scope:

- **Install for you** (user scope): every project on this computer. Use this unless you have a reason not to.
- **Install for all collaborators on this repository** (project scope): this repo only. Each collaborator also installs it once.
- **Install for you, in this repo only** (local scope).

In the desktop app's Code tab, for a local session: click **+** next to the prompt box, then **Plugins > Add plugin**.

If the plugin is already on your Claude account, do not also install it here. The copy installed in Claude Code wins over the account copy and can hide its updates.

### In Codex

Add this repo as a plugin marketplace:

```bash
codex plugin marketplace add drfraker/build-loop
```

Then open the Plugins Directory in the ChatGPT desktop app, choose the **Build Loop** marketplace, and install the **build-loop** plugin. To turn it on for one trusted project only, add this to that project's `.codex/config.toml`:

```toml
[plugins."build-loop@build-loop"]
enabled = true
```

Or skip the plugin and link the skill folder. Codex reads skills from `~/.agents/skills` and follows links:

```bash
git clone https://github.com/drfraker/build-loop ~/code/build-loop
mkdir -p ~/.agents/skills
ln -s ~/code/build-loop/plugins/build-loop/skills/build-loop ~/.agents/skills/build-loop
```

Three limits in Codex:

- Codex gets the playbook skill. The `Verified:` trailer hook was written for Claude Code and is not tested in Codex. Codex skips a plugin's hooks until you review and trust them.
- The Codex docs do not say that plugins load in Codex cloud tasks or in GitHub code review. For those, rely on what is in the project's repo: `AGENTS.md` and the files under `.agents/skills`.
- The Codex files in this repo follow the Codex docs but have not been run in Codex yet. Open an issue if the install fails.

### Another agent tool

Copy `plugins/build-loop/skills/build-loop/` into your agent's skills folder, or give it `references/playbook.md` as a project document.

## Use in a project

The plugin holds the process: the playbook, the prompt for each role, and the pstack glue. A project's repo holds only what is specific to that project: its rules file with a `Build loop version:` line, and its role files in `docs/roles/` with the project's rules, state, and notes for each role. There is nothing to install per project, and no pstack file goes into the repo.

- **A new project.** Say: **"Set up this project with the build loop."** The agent asks about the product, stack, tools, brand, and approvals, and then does the Day 0 setup with you.
- **A project on an older version.** Say: **"Update this project to the latest build loop."** See "Update".
- **A project with its own notes on the loop.** Keep them in a skill or file with another name (for example `<project>-build-loop`), holding only what differs from the playbook. A second skill named `build-loop` clashes with the plugin's.

## Update

An update has two parts: the plugin, and each project that uses it.

**1. Update the plugin.**

- On your Claude account: nothing to do when **Sync automatically** is on. Otherwise open **Customize > Plugins**, select the marketplace, and choose **Check for updates**.
- In Claude Code: auto-update is off by default for this marketplace. Run `/plugin marketplace update build-loop`, then `claude plugin update build-loop@build-loop` in a shell, then restart Claude Code or run `/reload-plugins`. To skip these steps next time, turn on auto-update for the marketplace under `/plugin`, Marketplaces.
- In Codex: run `codex plugin marketplace upgrade build-loop`, then restart the app. With a linked skill folder, run `git -C ~/code/build-loop pull`.
- A copied skill folder: copy `plugins/build-loop/skills/build-loop/` again.

**2. Update each project, when the version has project steps.** Each version in the changelog is marked "No project steps" or "Project steps". Most versions change only the plugin (the playbook, the role prompts, the pstack glue), and they reach every project as soon as the plugin updates. When a version has project steps, say in the project: **"Update this project to the latest build loop."** The agent reads the `Build loop version:` line in the project's rules file, does the project steps for each newer version, opens one pull request, and lists what you must paste into your project instructions.

The versions and their project steps are in the [changelog](plugins/build-loop/skills/build-loop/references/changelog.md).

## Ask at any time

- "How should this change move from ask to merge?"
- "Does this change need design first?"
- "My Builder thread is slow. Hand it over to a new thread."
- "Grill me on the spec for this new feature."

## What the plugin includes

| Part | What it does |
| --- | --- |
| `skills/build-loop` | The playbook: roles, Day 0 setup, repo starter files, the four design paths, the 8-step loop, the spec grill with state charts and model checks, the pstack calls, role files and thread handover, ground rules, how to verify, and lessons learned. Also the changelog, with the project steps for each version. |
| `skills/build-loop/roles/` | The prompt for each role (Coordinator, Planner, Builder, App builder, Designer, Reviewer, Documentation, Walkthrough tester). A role thread reads it first, then the project's role file. |
| `skills/build-loop/pstack/.agents/playbooks/build-loop.md` | The pstack project playbook. It makes pstack's router stop before its own pull request step and go to step 5 of the loop. It stays in the plugin; the builder names it to the router. |
| `hooks/session-start.sh` | At the start of a Claude Code session in a build loop project (a `Build loop version:` line in `CLAUDE.md` or `AGENTS.md`), tells the session where the role prompts and the pstack playbook are, and that only the builders use pstack's router. |
| `hooks/verified-trailer.sh` | Runs after each `git commit` that the agent makes. If the message has no `Verified:` trailer, it logs the commit to `.claude/logs/verified-trailer.log` in your project and reminds the agent. Observe mode: it never blocks. Needs `jq` and `git`. Add `.claude/logs/` to your `.gitignore`. |
| `templates/review-lessons.md` | A starter review lessons file. Each lesson has a trigger, a check, and a source. |
| `templates/role-file.md` | A role file to copy to `docs/roles/<role>.md` for each role: the project's rules for the role, its current state, and loose notes. It never holds a copy of the role prompt. |
| `templates/agent-rules-snippet.md` | Design path, thread, verification, and simplicity rules to paste into `AGENTS.md` or `CLAUDE.md`. |

The templates live in the plugin folder. Copy them from this repository, or after a Claude Code install find them under `~/.claude/plugins/`. The hooks run in Claude Code.

### pstack

Build Loop needs [pstack](https://github.com/michael-denyer/pstack-claude), a separate skill plugin, version 0.9.57 or newer. pstack owns how the code gets written: the builders build each change with its router, `poteto-mode`. The loop owns the spec, the design path, the verify step, the push, and the merge. The loop also calls a few pstack skills at fixed steps. "pstack skills" in the playbook has the full table.

Install pstack in each place where a thread runs:

- On your Claude account: follow the Build Loop steps above with the marketplace `michael-denyer/pstack-claude` and the **pstack** plugin.
- In Claude Code: `/plugin marketplace add michael-denyer/pstack-claude`, then `/plugin install pstack@pstack-claude`.
- In Codex: `codex plugin marketplace add michael-denyer/pstack-claude`, then `codex plugin add pstack@pstack-claude`.

Use this port, not the pstack in `cursor/plugins`. That one had no project playbooks and no `thermo-nuclear-code-quality-review` skill at version 0.15.48.

A repo that uses the loop needs no pstack files. The glue is in this plugin:

- **The pstack playbook.** The router's playbooks end with its own pull request step. `skills/build-loop/pstack/.agents/playbooks/build-loop.md` makes the router stop there and go to step 5 of the loop. pstack reads project playbooks only from the repo and from `~/.agents/playbooks/`, so the builder checks this file with pstack's own check, `node <pstack plugin folder>/skills/poteto-mode/scripts/check-playbooks.mjs <build-loop skill folder>/pstack`, and names it to the router for each run. A pstack update that renames the step shows up as an error from the check, not as a wrong pull request.
- **pstack's startup hook.** pstack's hook tells every session to use its router. Only the builders use it, and they call it by name. This plugin's own startup hook tells each session of a build loop project so. To turn pstack's hook fully off, set `PSTACK_SESSION_HOOK=off` in the environment where the threads run (in a cloud environment, its environment variables), or put `session hook: off` in your user `pstack-models.md` (`~/.claude/` or `~/.codex/`). In Codex, this plugin has no startup hook, so use one of these.

The model checks for risky flows use TLA+ with the TLC model checker by default. TLC needs Java on the machines that run the check. Java is a developer tool only.

### The verify skill in a repo

Day 0 setup makes the `verify` skill. To make it by hand:

1. Run `/pstack:create-verification-skill` in the repo. Give it the requirements under "The verify skill" in the playbook: seed data and fakes, what counts as a failure, and the two screenshot sizes.
2. It writes `<repo>/.claude/skills/verify/` for your stack, proves it with one run, and starts a feature map with one file for each user-facing flow.
3. Make Playwright and Chromium available where the agent runs, and git-ignore the folder where the skill saves screenshots.
4. Look at the screenshots of that first run.

## The main ideas

- **Function first for new work.** A new page ships plain and works before anyone designs it.
- **Design first for designed pages.** A visible change to a page that has a design starts with design, unless its flow is not settled or existing components cover it.
- **Roles last; threads do not.** Each role's state lives in a role file, so a fresh thread can take over.
- **Production infrastructure comes last.** Fakes for every outside service until the app is ready for real users.
- **Running the app is the main check.** Tests are necessary but not enough.
- **A change cannot change its own checks.** The reviewer reads the lessons, test config, and gate scripts from main before the change.
- **Lessons have triggers.** Only the lessons that match the diff are checked, and stale ones get pruned.
- **Three rounds, then a person.** No flaky tests, and no retrying until green.
- **New gates start in observe mode.**
- **Invariants get property tests.** Use seeded random commands through the real API, with no new library.
- **Grill the spec.** A new feature starts with one question at a time until the spec has no gaps, and a state chart for each record that has states.
- **pstack writes the code.** Builders build each change with pstack's router. The loop owns the spec, the design path, the verify step, the push, and the merge. See "pstack skills" in the playbook.
- **One rule in one place.**
- **Synthetic data only** in seeds, tests, screenshots, and logs.

## Release

For each release, set the same version in three places: `plugins/build-loop/.claude-plugin/plugin.json`, `plugins/build-loop/.codex-plugin/plugin.json`, and a new first entry in the [changelog](plugins/build-loop/skills/build-loop/references/changelog.md), marked "No project steps" or "Project steps". Keep the process in the plugin, so that most releases need no project steps. Claude Code picks up a new copy only when the version changes.

## License

MIT
