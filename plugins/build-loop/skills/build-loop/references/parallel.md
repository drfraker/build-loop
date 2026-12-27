# Parallel lane

The lead splits the change, builds the shared parts, runs builders side by side, and joins their work into one branch and one PR.

## 1. Split

Make 2 to 5 pieces. For each: the files it **owns**, its Done-when checks, its tests, and what it **waits on**.

- Two pieces never own the same file. If they must, join them.
- Each Done-when check belongs to one piece.
- **Shared ground** is whatever several pieces need: migrations, routes, dependencies, shared types and interfaces, shared components. The lead owns it all.
- Prefer pieces that wait on nothing. A chain of waiting pieces is one piece.

If fewer than two pieces can start together, use the Normal lane.

Create one sub-issue per piece (`github.md`). Its body is the builder's whole brief.

## 2. Build the shared ground

On the feature branch, the lead commits the shared ground with real signatures and stub bodies, so that every piece compiles against it. Run the tests for it. Builders start from this commit.

## 3. Start the builders

The lead makes each worktree. The agent tool's own worktree option can start from the default branch, which lacks the shared ground.

```bash
git worktree add -b <feature>--<piece> ../<repo>-<piece> <feature>
```

Then run the project's worktree setup command in each one (the `Worktree setup:` line of the rules file). It must give each worktree its own dependencies, test database name, and port. Builders that share a test database break each other's runs. If the project cannot separate them, builders write tests but leave database tests to the lead, and say so.

Start all ready builders in one message, in the background. Each prompt is only this:

> Read `<this skill>/prompts/builder.md` and follow it. Worktree: `<absolute path>`. Piece: issue #<n>. Base commit: `<sha>`.

Use the project's usual model for builders. The lead keeps the strongest one.

While they run, the lead works on something no piece owns, such as the browser flow for the verify step.

## 4. Join

As each builder reports, without waiting for the others:

1. Check that it changed only its own files: `git diff --name-only <base commit>...<feature>--<piece>`.
2. Merge it into the feature branch and run its tests there.
3. Start any piece that was waiting on it, from the new feature branch commit.
4. Remove its worktree and close its sub-issue.

A builder that needs a file it does not own stops and reports. The lead makes that change on the feature branch, and the builder merges it.

A merge conflict means the split was wrong. The lead fixes it once, on the feature branch.

When all pieces are in, go to step 4, Prove, in `SKILL.md`. The full check, browser run, and review happen once there, on the joined branch.
