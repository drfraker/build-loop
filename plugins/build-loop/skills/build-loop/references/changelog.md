# Build Loop changelog

The newest version is first. **Project steps** means that each project needs an update (`references/setup.md`). **No project steps** means that the plugin update is enough.

## 5.0.0 (2026-12-27)

**Project steps.** The update in `references/setup.md` works from any older version and replaces the steps of every version before this one.

- **One session leads.** It takes a change from ask to pull request in one of three lanes: Small, Normal, or Parallel. Role threads, role prompts, role files, handovers, and timed checks are gone.
- **Builders work side by side.** In the Parallel lane, the lead builds the shared parts first. Then 2 to 5 builders each work in their own worktree, on files that no other builder touches.
- **Checks run once.** Builders run only their own tests. The full check, the browser run, and the review happen on the joined branch, and again only for fixes.
- **GitHub holds the plan and the proof.** Specs, decisions, ideas, and plans move from `docs/` to issues, sub-issues, and artifacts. Test results, screenshots, and the review go on the pull request. The `Verified:` commit line and its hook are gone.
- **App docs.** `docs/app/` says how the app works. With `App docs: on` in the rules file, a script lists the pages that a change may have made wrong.
- **pstack is optional.** The loop does not use its router.
- **Templates moved** into the skill folder, so a copied or linked skill has them.

## Before 5.0

Git has the older entries: https://github.com/drfraker/build-loop/blob/8f03344/plugins/build-loop/skills/build-loop/references/changelog.md
