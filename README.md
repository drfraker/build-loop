# Build Loop

A plugin for Claude and Codex that takes a software change from ask to pull request. One session leads. It starts parallel builders when the work splits cleanly, and a fresh reviewer when the change needs one.

Ask → Pick a lane → Spec → Build → Prove → Pull request

| Lane | For | Who works |
| --- | --- | --- |
| **Small** | A clear change in one area | One session |
| **Normal** | A new behavior, or a choice the owner must make | One session, then one fresh reviewer |
| **Parallel** | Pieces that share no files | One lead, 2 to 5 builders at once, then one fresh reviewer |

Every change gets the full check. A change that a user can see also runs in a real browser. The owner approves the pull request.

## Where things live

| What | Where |
| --- | --- |
| Ideas | GitHub issues with the `idea` label |
| Specs and decisions | The feature issue |
| Long plans | An artifact on that issue |
| Parallel pieces | Sub-issues |
| Test results, screenshots, review | The pull request |
| How the app works | `docs/app/` in the repo, when `App docs: on` |
| Project values and rules | `CLAUDE.md` or `AGENTS.md` |

GitHub artifacts are in preview. When they cannot be written, the text goes in the issue or pull request body.

## Install

You install the plugin once, and it serves all your projects. Each project then keeps only its own facts in its repo (see "Use in a project"). Pick the install that fits where you work.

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

The Codex files follow the Codex docs but have not been run in Codex yet. Codex does not get the startup note, and its docs do not say that plugins load in Codex cloud tasks. For those, rely on the project's `AGENTS.md`. Open an issue if something fails.

### Another agent tool

Copy `plugins/build-loop/skills/build-loop/` into your agent's skills folder.

## Use in a project

- **A new project.** Say: **"Set up this project with the build loop."**
- **A project on an older version.** Say: **"Update this project to the latest build loop."**
- **A change.** Ask for it. In a project whose rules file has a `Build loop version:` line, a startup note tells Claude Code to use the loop.
- **Parallel work.** The lead picks the lane. You can also ask: "Split this across parallel builders."

Keep your project's own notes on the loop in its rules file. A second skill named `build-loop` clashes with the plugin's.

### App docs

`App docs: on` in the rules file makes the loop keep `docs/app/` current. Each page lists the code it covers. Before a pull request, a script lists the pages whose code changed, and the session updates them or says why they are still right. `App docs: off` turns this off.

## Update

**1. Update the plugin.**

- On your Claude account: nothing to do when **Sync automatically** is on. Otherwise open **Customize > Plugins**, select the marketplace, and choose **Check for updates**.
- In Claude Code: auto-update is off by default for this marketplace. Run `/plugin marketplace update build-loop`, then `claude plugin update build-loop@build-loop` in a shell, then restart Claude Code or run `/reload-plugins`. To skip these steps next time, turn on auto-update for the marketplace under `/plugin`, Marketplaces.
- In Codex: run `codex plugin marketplace upgrade build-loop`, then restart the app. With a linked skill folder, run `git -C ~/code/build-loop pull`.
- A copied skill folder: copy `plugins/build-loop/skills/build-loop/` again.

**2. Update each project, when the [changelog](plugins/build-loop/skills/build-loop/references/changelog.md) says "Project steps".** Say in the project: **"Update this project to the latest build loop."**

### From 4.x to 5.0

5.0 has project steps. With automatic sync on, the plugin changes in every project at once, before those projects are updated. Until then, their role files and role threads point to prompts that no longer exist. In Claude Code, a startup note says so and tells the session to use the 5.0 loop.

The update lists everything first and waits for your OK. It then moves the open work in `docs/spec.md`, `docs/decisions.md`, `docs/plans/`, and the role files to GitHub issues, and opens one pull request that removes the old files. One issue links to each old file as it was, so nothing is lost.

## What the plugin includes

| Part | What it does |
| --- | --- |
| `skills/build-loop/SKILL.md` | The loop |
| `skills/build-loop/references/` | Read only when needed: the Parallel lane, specs for risky flows, GitHub commands and templates, app docs, setup and update, changelog |
| `skills/build-loop/prompts/` | The prompts for a builder and a reviewer |
| `skills/build-loop/scripts/app-docs.sh` | Lists the app docs pages that a branch may have made wrong |
| `skills/build-loop/templates/` | The rules block and the review lessons file |
| `hooks/session-start.sh` | The startup note (Claude Code) |

[pstack](https://github.com/michael-denyer/pstack-claude) is optional. When it is installed, the loop uses a few of its skills for risky changes, and not its router.

## Release

Set the same version in `plugins/build-loop/.claude-plugin/plugin.json`, `plugins/build-loop/.codex-plugin/plugin.json`, and a new first entry in the changelog, marked "No project steps" or "Project steps". Claude Code picks up a new copy only when the version changes.

## License

MIT
