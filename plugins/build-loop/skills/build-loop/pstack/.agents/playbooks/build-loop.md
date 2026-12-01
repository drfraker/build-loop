---
extends: feature, bug-fix, refactoring, perf-issue, hillclimb, visual-parity, authoring-a-skill
when: Any change that a builder builds at step 4 of the build loop.
---

# Build loop

The goal of the run is the spec section. Its "Done when" checks are the success criteria. The build loop owns the push and the merge.

- **In** "Run **Opening a PR**": do not run Opening a PR. Stop here and go to step 5 of the build loop, "Verify, then push", in the `build-loop` skill. The project's merge gate decides between a push to main and a pull request.
