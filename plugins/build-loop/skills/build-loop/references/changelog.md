# Build Loop changelog

The newest version is first. Each version lists what changed, and the project steps that bring a project from the version before it up to date. "Update a project" in `SKILL.md` says how to use this file.

Each version is marked **No project steps** or **Project steps**. A version with no project steps reaches every project as soon as the plugin updates; a project only sets its version line. Since 4.0.0 the role prompts and the pstack glue live in the plugin, so a change to them needs no project steps. A version has project steps only when it adds something that only the repo can hold, such as a new check.

A project records its version in one line in its agent rules file:

```text
Build loop version: 4.0.0
```

## 4.1.0 (2026-12-16)

**No project steps.**

What changed:

- **Planner role and parallel builders.** A new prompt, `roles/planner.md`, and a new playbook section, "Plan a slice for parallel builders". The Coordinator starts a Planner thread for a slice big enough to split. The Planner runs on the strongest model the project uses at high effort and writes `docs/plans/<slice>.md`: pieces that each name the files they own, their "Done when" IDs, their checks, and what they wait on. Pieces that change a migration or schema, a shared screen, the route file, or the dependency manifest go one at a time. The Coordinator starts one builder thread per ready piece and holds the rest. The Planner stays on as integrator: it checks each piece against the plan and runs the full check command on main after each cluster of merges. The merge gate does not change.
- **Coordinator and Builder prompts.** The Coordinator's prompt says when to start a Planner and how to start and hold builders for a plan. The Builder's prompt says how to build one piece of a plan.

A project adds `docs/roles/planner.md` from `templates/role-file.md` the first time it starts a Planner, like any other new role.

## 4.0.0 (2026-11-30)

**Project steps.**

What changed:

- **Role prompts live in the plugin.** Each role's prompt is a file in the skill, `roles/<role>.md`. A role thread reads it first, then the project's `docs/roles/<role>.md` and the rules file. Where they differ, the project files win. A project no longer copies a prompt, so a change to a prompt reaches every project with no project step.
- **Role files hold only the project's part.** The "Job" section of `templates/role-file.md` is now "Project rules for this role": the project's values and extra rules for the role. State and Notes stay.
- **The pstack glue lives in the plugin.** The pstack project playbook moved from `templates/pstack-playbook.md` to `skills/build-loop/pstack/.agents/playbooks/build-loop.md`. pstack reads project playbooks only from the repo and the home folder, so the builder checks this file with pstack's `check-playbooks.mjs` on the skill's `pstack` folder and names it to the router for each run ("Build with pstack" in `roles/builder.md`). A new startup hook in the plugin tells each session of a build loop project that only the builders use pstack's router. Projects no longer need `.agents/playbooks/build-loop.md` or `.claude/pstack-models.md`.
- **Each version says if it has project steps.** See the top of this file.

Project steps, from 3.0.0 (from 2.3.1: also do 3.0.0 steps 5 and 8, and skip its steps 1 to 4 and 6, which this version replaces):

1. **Role files.** In each `docs/roles/<role>.md`, replace the "Job" section with "Project rules for this role" and the pointer line of `templates/role-file.md`. Keep only the lines that give a project value or a project rule for the role. Remove text copied from the role prompt or the playbook, including the note routing list. Keep State and Notes as they are, with each role's last commit processed. Already done when no role file has a "Job" section.
2. **pstack files.** Remove `.agents/playbooks/build-loop.md`. Remove `.claude/pstack-models.md` if it holds only `session hook: off` and its comments; keep it if it sets models for the project, and remove only the `session hook: off` line.
3. **Rules file.** Remove a copied role prompt or a copied pstack rule, if any. Keep project values.
4. **Record the version.** Set `Build loop version: 4.0.0` in the agent rules file.

The owner does these outside the repo:

- In the project instructions, replace a copied Coordinator prompt with "The Coordinator follows roles/coordinator.md in the build-loop skill."
- Start each new role thread with the new first message in "Handover".
- Optional: to turn pstack's startup hook fully off, set `PSTACK_SESSION_HOOK=off` in the environment where the threads run. The plugin's startup hook already tells each session that only the builders use the router.

## 3.0.0 (2026-11-30)

**Project steps.**

What changed:

- **pstack is required.** The loop needs the pstack plugin (michael-denyer/pstack-claude, 0.9.57 or newer). "Optional skills" in the playbook is now "pstack skills", and the "Without pstack" column is gone.
- **Builders build with pstack's router.** At step 4, Builder and App builder run `pstack:poteto-mode` with the spec section as the goal. A change to one file with an obvious test is built directly. The project file `.agents/playbooks/build-loop.md` makes the router stop before its own pull request step and go to step 5 of the loop. pstack's startup hook stays off in the repo, and builders call the router by name.
- **The loop no longer restates what pstack owns.** "Subtract first" is gone: the router applies pstack's own rule. "Lessons move left" is gone: the fixing thread runs `pstack:correct` when a defect kind repeats. The `verify` skill template is gone: `pstack:create-verification-skill` writes the skill for the repo from the requirements in "Verification", with a feature map that stays in the repo.

Project steps, from 2.3.1:

1. **Project playbook.** Copy `templates/pstack-playbook.md` to `.agents/playbooks/build-loop.md`. From the repository root, run pstack's check, `node <pstack plugin folder>/skills/poteto-mode/scripts/check-playbooks.mjs`. Already done when the file is there and the check passes.
2. **pstack hook.** Add `.claude/pstack-models.md` with the line `session hook: off`, if the repo does not have it (the README has the full file).
3. **Builders.** In the Builder and App builder role files, add the router to the Job section and remove "Subtract first" (see the starter prompts).
4. **Reviewer.** In the Reviewer role file, replace "propose a test that makes it impossible, or a lesson with a trigger" with the new sentence, and remove "Where pstack is installed" (see the Reviewer starter prompt).
5. **Rules file.** Remove a copied "Subtract first" line. Keep "Count lines on the real diff before you call a change a simplification." Keep any "Not used:" line.
6. **Review lessons.** At the top of the review lessons file, replace the "Before a text lesson" rule with the `pstack:correct` rule in `templates/review-lessons.md`.
7. **The verify skill.** Keep the `verify` skill the repo has. No step.
8. **Record the version.** Set `Build loop version: 3.0.0` in the agent rules file.

The owner does these outside the repo:

- Install pstack in each place where a thread of the project runs (the README has the lines). A thread that does not list `pstack:poteto-mode` cannot build.
- Replace the ground rules in the project instructions with "Ground rules" from the playbook.

## 2.3.1 (2026-11-27)

**Project steps.**

What changed:

- **No copies of the spec grill or pstack rules in projects.** The 2.3.0 rules snippet had a spec grill line and a pstack line. The skill owns both rules, so a project's rules file holds only its own values, such as which flows get a model check, or a pstack call it does not use.

Project steps, from 2.3.0:

1. **Rules file.** Remove a copied spec grill line or pstack line from the agent rules file. Keep project values.
2. **Record the version.** Set `Build loop version: 2.3.1` in the agent rules file.

## 2.3.0 (2026-11-27)

**Project steps.**

What changed:

- **Spec grill.** A new feature starts with an interview of the owner: one question at a time, each with a recommended answer, over a fixed list. The spec section gets a state chart for each record that has states. A flow where a rare order of steps loses money or data also gets a model check, with TLA+ by default.
- **Optional skills.** Where the pstack plugin is installed, the loop calls a few of its skills at fixed steps: `blast-radius` at Spec and Verify, `no-comments` on new suppressions, `thermo-nuclear-code-quality-review` and `maintain-formal-verification-skill` in the Reviewer's broad pass, and `correct` when a defect repeats. Without pstack, each step runs as before. The loop turns pstack's startup hook off in the repo, because its router replaces the loop's pull request and merge rules.
- **Lessons name their check.** Each review lesson ends with `Enforced by:`. A lesson whose test makes the defect impossible leaves the list.

Project steps, from 2.2.2:

1. **Spec grill.** Add the spec grill line and the pstack line of `templates/agent-rules-snippet.md` to the rules file. In the Builder role file, add the grill to the Job section (see the Builder starter prompt). Already done when the rules file names the spec grill.
2. **Reviewer.** In the Reviewer role file, add the broad pass calls and "propose a test that makes it impossible" (see the Reviewer starter prompt).
3. **Lessons.** Add the `Enforced by:` rule to the top of the review lessons file (see `templates/review-lessons.md`). Do not edit each lesson: a lesson with no `Enforced by:` counts as `none`.
4. **pstack hook.** If pstack is installed on any machine that runs the project's threads, add `.claude/pstack-models.md` with the line `session hook: off`. Skip this step otherwise.
5. **Record the version.** Set `Build loop version: 2.3.0` in the agent rules file.

## 2.2.2 (2026-11-25)

**No project steps.**

What changed:

- **No second update.** "Update a project" in `SKILL.md` now starts by looking for an open pull request or branch that already updates the build loop, and continues on it. Before, an agent read only the base branch, did not see an update waiting for review, and opened a second one.

Project steps, from 2.2.1: none. A project may set `Build loop version: 2.2.2`.

## 2.2.1 (2026-11-25)

**Project steps.**

What changed:

- **Project rules point to the playbook.** The 2.1.0 steps copied the full design path and thread rules into each project's rules file, so the same rules lived in the plugin and in every repo. The rules snippet now says where the shared rules are, names the design path line and the role files, and leaves room only for what differs in the project. "Update a project" in `SKILL.md` says not to copy the playbook's rules into a project.

Project steps, from 2.2.0:

1. **Shared rules.** In the agent rules file (or its source), replace a copy of the design path rules, the thread rules, or the handover steps with the "Build loop" section of `templates/agent-rules-snippet.md`. Keep what differs in the project. Already done when the rules file points to the `build-loop` skill and does not list the four design paths in full.
2. **Record the version.** Set `Build loop version: 2.2.1` in the agent rules file.

## 2.2.0 (2026-11-25)

**No project steps.**

What changed:

- **Codex.** The repo is also a Codex plugin marketplace (`.agents/plugins/marketplace.json`), and the plugin has a Codex manifest (`.codex-plugin/plugin.json`). The playbook skill is the same file for both tools. The README has the install steps.

Project steps, from 2.1.1: none. A project may set `Build loop version: 2.2.0` in its agent rules file.

## 2.1.1 (2026-11-25)

**Project steps.**

What changed:

- **Install.** The README covers the install on a Claude account (desktop app or claude.ai), the install in Claude Code with its three scopes, and what a project keeps in its repo.
- **Wording.** The short form of the design-first rule now names its two exceptions: a flow that is not settled (plain first) and a change that existing components cover (design system only). The playbook says that the Coordinator has no role file and starts from project memory.

Project steps, from 2.1.0:

1. **The design-first rule.** If the rules file gives a short form of the rule ("a visible change to a designed page starts with design"), add the two exceptions. Already done when the rules file lists all four design paths.
2. **A project copy of the loop.** If the repo has a skill or file named `build-loop`, rename it (for example `<project>-build-loop`) and keep in it only what differs from the playbook. Two skills named `build-loop` clash.
3. **Record the version.** Set `Build loop version: 2.1.1` in the agent rules file.

## 2.1.0 (2026-11-25)

**Project steps.**

What changed:

- **Design paths.** The order of design and build now depends on the change. The Coordinator picks one design path for each change: no design, plain first, design first, or design system only. New work still ships plain first. A visible change to a page that has a design spec starts with design.
- **Role files.** A role lasts for the project; a thread does not. Each role keeps a role file in `docs/roles/` with its job, its current state, and loose notes. A thread is replaced when its work ships or it gets slow, and the new thread starts from the role file.
- **Setup.** Setup asks for the screen list. The look and brand questions can wait until the first screens work plain.
- **Updates.** This changelog, the version line, and "Update a project" in `SKILL.md`.

Project steps, from 2.0.0:

1. **Design path rules.** In the agent rules file (or the source it is generated from), replace the rule that every page ships plain before it is designed with the "Design path" rules in `templates/agent-rules-snippet.md`. Already done when the rules file names the four design paths.
2. **Thread rules.** Add the "Threads" rules from the same snippet. Already done when the rules file tells each role to keep its role file current.
3. **Role files.** Add `docs/roles/<role>.md` for each role the project runs, except the Owner and the Coordinator, from `templates/role-file.md`. Fill "Job" from the role's starter prompt in the playbook, with the project's own values. Fill "State" only with facts you can read from the repo. Each running thread writes the rest of its own State before its next handover. Already done when each role has a file.
4. **Ownership.** Add to the ownership rules: `docs/roles/<role>.md` belongs to that role only. Reviewer may commit its own role file, and it skips commits that touch only `docs/roles/`.
5. **Last commit processed.** Reviewer, Documentation, and the Walkthrough tester keep the last commit they processed in their role file, not in memory. Change any rule or prompt that says "in memory". Where every change needs a pull request, leave it in project memory between handovers and write it to the role file at each handover.
6. **Spec sections.** Each new spec section gets a `Design path:` line. Do not change old sections.
7. **The project's own copy of the loop.** If the repo has its own build-loop skill or its own description of the loop, make the same changes there: the design path step, the role files, and the handover.
8. **Record the version.** Set `Build loop version: 2.1.0` in the agent rules file.

The owner does these outside the repo:

- Replace the ground rules in the project instructions with "Ground rules" from the playbook.
- Replace the Coordinator prompt with the one in "Starter prompts".
- Tell each running thread to read the new rules and to write its State in its role file.

## 2.0.0

**Project steps.**

What changed:

- **Running the app is the main check.** A `verify` skill drives the changed flow in a real browser before each push, with screenshots.
- **Every commit says how it was verified.** A `Verified:` trailer, and a hook in observe mode that logs commits without one.
- **The check command must fail when a step fails.** Test it once by breaking a test on purpose.
- **A change cannot change its own checks.** Reviewer reads the lessons, the test config, and the gate scripts from main before the change.
- **Every file type has a gate.** A docs-only or hooks-only diff still runs the full check.
- **Three rounds, then a person. No flaky tests. New gates start in observe mode.**
- **Review lessons have triggers.** `docs/review-rules.md` became `docs/review-lessons.md`: each lesson has a trigger, a check, and a source. Bugs that got past review go into a replay set.
- **Property tests for invariants, and simulator UI tests for native apps.**
- **Simplicity rules.** Subtract first, and one rule in one place.

Project steps, from 1.x:

1. **The verify skill.** Make the repo's `verify` skill with `pstack:create-verification-skill` and the requirements in "Verification" in the playbook. 3.0.0 removed the template. Already done when the repo has a `verify` skill that runs.
2. **The trailer hook.** Add `hooks/verified-trailer.sh` in observe mode. The plugin registers it for Claude Code; another agent tool needs its own hook. Already done when a commit without a `Verified:` trailer is logged.
3. **The check command.** Break one test on purpose and run the check command. Fix the command if it exits 0.
4. **Rules.** Paste "Verify before a push" and "Simplicity" from `templates/agent-rules-snippet.md` into the agent rules file.
5. **Review lessons.** Start `docs/review-lessons.md` from `templates/review-lessons.md`. Move each rule from `docs/review-rules.md` into it and give it a trigger, a check, and a source.
6. **CI.** Make sure CI does not skip tests for docs, skills, scripts, hooks, or config paths.
7. **Record the version.** Set `Build loop version: 2.0.0` in the agent rules file.

The owner does these outside the repo:

- Replace the ground rules in the project instructions with "Ground rules" from the playbook.
- Replace the Builder, App builder, and Reviewer prompts with the ones in "Starter prompts".

## 1.x

The first playbook: roles, Day 0 setup, repo starter files, the loop, ground rules, starter prompts, and lessons. A project with no `verify` skill and no `Verified:` trailer rule is on 1.x.
