# Parallel lane

The lead splits the change, builds the shared parts, runs builders side by side, and joins their work into one branch, which ships once (`SKILL.md` step 5).

## Use the harness first

When the harness provides native parallel orchestration or isolated workspaces that can branch from `<feature>` (for example Antigravity `/swarm`, `/teamwork`, `/run-workflow`, or built-in isolated subagent workspaces), use it for spawning, isolation, messaging, and milestone handovers instead of hand-rolling worktrees below. Keep the split, ownership, and join rules the same.

## 1. Split

Make 2 to 5 pieces. For each: the files it **owns**, its Done-when checks, its tests, and what it **waits on**.

- Two pieces never own the same file. If they must, join them.
- Pieces must be independent at runtime too. If Piece B needs Piece A's real runtime behavior (not just a type signature) to pass non-mocked tests, chain B after A or keep them as one piece.
- Each Done-when check belongs to one piece.
- **Shared ground** is whatever several pieces need: migrations, routes, dependencies, shared types and interfaces, shared components. The lead owns it all.
- Prefer pieces that wait on nothing. A chain of waiting pieces is one piece.

If fewer than two pieces can start together, use the Normal lane.

Create one sub-issue per piece (`github.md`). Its body is the builder's whole brief.

## 2. Build the shared ground

On the feature branch, the lead commits the shared ground with real signatures — and minimal real implementations where practical — so every piece compiles and runs against it. Do not stub behavior that parallel pieces' tests must exercise. Run the tests for it. Builders start from this commit.

## 3. Start the builders

When the harness cannot give each builder an isolated workspace starting from `<feature>` (built-in worktree options often start from the default branch, which lacks the shared ground), create worktrees inside a git-ignored directory in the repo root so sandboxed harnesses and containers allow writes:

```bash
git worktree add -b <feature>--<piece> .worktrees/<piece> <feature>
```

Ensure `.worktrees/` is listed in `.gitignore` or `.git/info/exclude`.

Then run the project's worktree setup command in each one (the `Worktree setup:` line of the rules file). It must give each worktree its own dependencies, test database name, and port. Builders that share a test database break each other's runs. If the project cannot separate them, builders write tests but leave database tests to the lead, and say so.

Start all ready builders in one message, in the background. Each prompt is only this:

> Read `<this skill>/prompts/builder.md` and follow it. Worktree: `<absolute path>`. Piece: issue #<n>. Base commit: `<sha>`.

Use the project's usual model for builders. The lead keeps the strongest one.

While they run, the lead works on something no piece owns, such as preparing walkthrough flows or non-overlapping checks.

## 4. Join

As each builder reports, without waiting for the others:

1. Check that it changed only its own files: `git diff --name-only <feature>...<feature>--<piece>`.
2. Merge it into the feature branch and run its tests there.
3. Start any piece that was waiting on it, from the new feature branch commit.
4. Remove its worktree and close its sub-issue.

A builder that needs a file it does not own stops and reports. The lead makes that change on the feature branch, then tells that builder and any other active builder that depends on that shared file to merge `<feature>` (or holds dependent updates until the current wave joins if updating mid-flight would churn running builders).

A merge conflict means the split was wrong. The lead fixes it once, on the feature branch.

When all pieces are in, go to step 4, Prove, in `SKILL.md`. The full check, walkthrough, visual check (when applicable), and review happen once there, on the joined branch.
