<!-- Paste into AGENTS.md, and make CLAUDE.md import that file (references/setup.md, "Rules block"). Fill in <...>. Keep each "Name:" label as it is: scripts read them. -->

## Build loop

The `build-loop` skill has the process. Without the plugin, read https://github.com/drfraker/build-loop/blob/main/plugins/build-loop/skills/build-loop/SKILL.md. This block has only what is specific to this project.

- Build loop version: <first entry in the skill's references/changelog.md>
- App docs: on
- Check command: `<command>`
- Base branch: `<main>`
- Worktree setup: `<command that gives a worktree its own dependencies, database, and port>`
- Review lessons: `docs/review-lessons.md`
- Run the `verify` skill only at the build loop's Prove step, not before each commit. Do not rerun a check that already passed on the same commit.
- Ship: <`pull request`, or `direct push until the first real user, real data, or live payment`>
- Merges: <the owner>
- Production: <what it is>. Deploys and changes to production data need the owner's approval each time.
- <a rule that only this project has>
