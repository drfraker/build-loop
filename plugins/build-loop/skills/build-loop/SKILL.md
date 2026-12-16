---
name: build-loop
description: Set up and run a software project where one owner works with several AI agent threads (planner, builder, designer, reviewer, docs) in one repeatable loop, with each change verified in the running app before push. Use when starting a new project, when asked to set up a project with the build loop, when asked to update a project to the latest build loop, when asked how a change should move from ask to merge, when deciding whether a change needs design before build or build before design, when a slice should be split across parallel builders, or when a role thread (builder, reviewer, designer) has grown long, slow, or cluttered and needs a handover to a fresh thread.
---

# Build Loop

The full playbook is in `references/playbook.md`. Read it before you set up a project or answer a question about the loop. The prompt for each role is in `roles/<role>.md`, next to this file.

## When the owner asks to set up a project

Follow the section "Start a project from this playbook" in `references/playbook.md`. In short:

1. Check that this session lists the `pstack:poteto-mode` skill. Without it, stop and give the owner the pstack install lines from the README. Then ask the owner for the product spec (or a short description) and the stack. Do not start before you have it.
2. Ask which screens the first version needs and what each one does, and write the screen list into the spec. For web apps, recommend React with shadcn/ui unless the owner chooses another stack. Recommend that the "Look and brand" questions (name, colors, feel, logo state) wait until the first screens work plain; ask them now only if the owner already has a brand or wants the design system started.
3. Do Day 0: repo, one check command (tested to fail when a test fails), seed data and one rebuild command, fakes for every outside service, the `verify` skill (written by `pstack:create-verification-skill`), the spec with "Done when" IDs, the rules file, the review lessons file, `docs/design/`, a role file in `docs/roles/` for each role from `templates/role-file.md` (only the project's values and rules for the role, never a copy of its prompt), and the line `Build loop version: <newest version in references/changelog.md>` in the rules file.
4. Write the project instructions (roles, owners, ground rules, and "The Coordinator follows roles/coordinator.md in the build-loop skill") and give the owner the first message for each role thread (see "Handover" in the playbook). The repo gets no pstack files: the pstack glue stays in this skill.
5. Tell the owner what is done and what still needs their answer, in one list.

## When the owner asks to update a project

The role prompts, the loop, and the pstack glue stay in this plugin, so most new versions reach a project with no change to its repo. A project holds only its own values and state: the rules file, the role files, the review lessons, and the `verify` skill. `references/changelog.md` marks each version "No project steps" or "Project steps", and lists the steps.

1. Look for an open pull request or branch that already updates the build loop (its title or the `Build loop version:` line names a version). If one exists, continue on it instead of starting a second one. The base branch does not show it until it merges.
2. Find the project's version: the line `Build loop version:` in the agent rules file or the source it is generated from. With no line, work it out: role files in `docs/roles/` mean 2.1.0; a `verify` skill and a `Verified:` trailer rule mean 2.0.0; neither means 1.x.
3. Read `references/changelog.md`. Take every version newer than the project's, oldest first, and do its project steps. Skip a step that is already done, or that a newer version replaces (the newer version says so). When every newer version says "No project steps", only set the version line.
4. Fit each step to the project: its rules file source (some projects generate `AGENTS.md` and `CLAUDE.md` from another folder), its role names, its base branch, and its check command. Keep the project's own decisions; change only what the step names. Do not copy the playbook's rules or a role prompt into the project: the rules file and the role files point to this skill and hold only what differs in the project.
5. Put the update on its own branch and pull request, or in its own commit where the project pushes to main. It changes check files, so Reviewer reads it before any change that depends on it.
6. Leave out a step that you cannot test, for example the verify skill's start script when you cannot run the app. Name it on the version line: `Build loop version: 2.1.0 (not applied: 2.0.0 step 1)`.
7. Report in one list: what changed, what you left out and why, and what the owner must do outside the repo, with the exact text to paste.

## The loop

Ask → Spec → Design path → Build and design → Verify, then push → Notify → Check → Return.

## Spec grill (summary)

For a new feature, the owning thread grills the owner before it writes the spec: one question at a time, each with a recommended answer, over a fixed list (users, states and moves, permissions, data, errors, money and dates, other paths, out of scope). The spec section then gets a state chart for each record that has states, and a "Done when" ID for each answer. A flow where a rare order of steps loses money or data also gets a model check (TLA+ by default). Full rules: "Grill the spec for a new feature" in the playbook.

## Design path (summary)

The order of design and build depends on the change. The Coordinator picks one design path for each change and writes it in the spec section. Full rules: "Pick the design path for each change" in the playbook.

Ask in order and stop at the first match:

1. Does the change alter what the user sees? If no: **No design**.
2. Are the flow, the data, and the API for this change settled? If no: **Plain first**, even on a designed page.
3. Does the page have a design spec (`docs/design/<page>.md`)? If no: **Plain first**.
4. Do existing components and patterns cover the change? If yes: **Design system only**. If no: **Design first**.

Plain first builds the page plain, then designs it once it works. Design first has the Designer update the frames and the design spec before the builder builds, in one pass, to the frames.

## pstack (summary)

The loop needs the pstack plugin. Full rules: "pstack skills" in the playbook.

- Builder and App builder build with pstack's router, `pstack:poteto-mode`, at step 4. The goal is the spec section. A change to one file with an obvious test is built directly.
- The pstack project playbook `pstack/.agents/playbooks/build-loop.md`, in this skill, makes the router stop before its pull request step and go to step 5 of the loop. The builder checks it with pstack's `check-playbooks.mjs` on this skill's `pstack` folder and names it to the router ("Build with pstack" in `roles/builder.md`). The project repo holds no pstack files.
- Only the builders use the router, and they call it by name. In Claude Code, this plugin's startup hook says so to each session of a build loop project, so pstack's own startup note does not route other roles.
- The loop calls a few other pstack skills at fixed steps: `create-verification-skill` at Day 0, `blast-radius`, `no-comments` on new suppression lines, `thermo-nuclear-code-quality-review`, the formal verification skills, and `correct` when a defect kind repeats.

## Parallel builders (summary)

A slice with several "Done when" IDs that touch different code can be built by several builders at once. Full rules: "Plan a slice for parallel builders" in the playbook; the prompt is `roles/planner.md`.

- The Coordinator starts a Planner thread on the strongest model the project uses (for example Fable 5.2 or Opus) at high effort. It writes `docs/plans/<slice>.md`: pieces that each name the files they own, their "Done when" IDs, their checks, and what they wait on.
- Pieces that change a migration or schema, a shared screen, the route file, or the dependency manifest go one at a time.
- The Planner sends the ready pieces to the Coordinator, which starts one builder thread per piece and holds the ones that wait.
- The Planner stays on as integrator: it checks each piece against the plan and runs the full check command on main after each cluster of merges, since pieces that each pass alone can break each other. The project's merge gate does not change.

## Role threads (summary)

A role lasts for the project; a thread does not. Full rules: "Keep role threads small" in the playbook.

- Each role's prompt is `roles/<role>.md` in this skill. Each role also keeps a role file in the project, `docs/roles/<role>.md`: the project's rules for the role, its current state, and loose notes, under about 60 lines. A thread reads the prompt first, then the role file; where they differ, the role file wins.
- Start a new thread when the role's work ships (a spec section for Builder, a broad pass for Reviewer, a page's design for Designer), or when the thread is slow, compacted, or repeating settled mistakes.
- Handover: the old thread updates its role file and commits. Where every change needs a pull request, a role file changes only at a handover. The new thread starts with "Read roles/<role>.md in the build-loop skill, then docs/roles/<role>.md and the rules file, then continue from State."
- Threads carry commit ranges, file paths, and frame links, not pasted diffs, logs, or files.

## Ground rules (summary)

- Function first for new work. A new feature or page ships plain until its API, data model, and flow are stable. Only then is it designed. A visual pass changes no behavior.
- Design first for designed pages. Once a page has a design spec, a visible change to it starts with design, unless its flow is not settled or existing components cover it.
- Roles last; threads do not. What a role knows lives in repo files, so a fresh thread can take over at any time.
- Production infrastructure comes last. Outside services run as fakes or test modes behind one interface until the app is ready.
- The repo is the source of truth for specs, design spec text, and rules. They change in the same commit as the code.
- One owner per area. Send a request to the owner; two threads never edit the same code.
- Commits are the queue; notices are the doorbell. Reviewers and docs work from the git log, from the last commit they processed.
- One list of questions waits on the owner, each with a recommended answer. Work continues on the recommendation unless the step cannot be undone.
- Only P0 and P1 findings go to the owner.

## Verification rules

- Running the app is the main check. Before each push, the builder runs the `verify` skill: start the app with seed data and fakes, drive the changed flow in a real browser (or a simulator for a native app), look at each screenshot, and attach the useful ones to the Reviewer notice.
- The check command must exit non-zero when any step fails. Test that once by breaking a test on purpose.
- Each commit ends with a `Verified:` trailer that says what ran, or `none: <reason>`. A hook logs commits without one (observe mode).
- A change cannot change its own checks. Reviewer reads the review lessons, test config, and gate scripts from main before the change. A change to a check file goes in its own commit and is reviewed first.
- Every file type has a gate: a docs-only or hooks-only diff still runs the full check.
- Three rounds, then a person. After three failed fix attempts on a check, stop and ask the owner.
- No flaky tests: no re-runs, sleeps, or retries until green. Find the cause, or ask the owner to delete the test with the reason.
- New gates start in observe mode (log only). The owner chooses when they block.
- Review the reviewer. Each bug that got past review goes into a replay set; a miss that was visible in the diff becomes a lesson.
- Each lesson has a trigger (the kind of diff), a check, and a source. The reviewer checks only matching lessons, marks bugs that were already on main as "pre-existing", and prunes stale lessons.
- Invariants (money, ledgers, idempotent retries) get property tests: seeded random commands through the real API, every rule checked after each command. Use what the test framework already has before you add a library.
- Native apps: a UI test target runs the touched screens on a simulator in CI against in-memory sample data and keeps the screenshots.

## Simplicity rules

- Count lines on the real diff before you call a change a simplification.
- One rule, one place. A business rule lives in one place that every path calls. A client that shows the same result asks the server, or shares the same test cases.
