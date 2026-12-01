<!-- Copy to docs/roles/<role>.md, one file per role (builder.md, reviewer.md, designer.md, ...). Fill in <...>. The role's prompt stays in the build-loop skill (roles/<role>.md); do not copy it here. -->

# <Role>

The role prompt is `roles/<role>.md` in the `build-loop` skill. Read it first, then this file and the rules file. This file holds only what is specific to this project; where it differs from the prompt, this file wins. Current state only, under about 60 lines. Git holds the history.

## Project rules for this role

- <a project value or rule for this role: the repo or folder it owns, the check command, how its changes reach main, the owner, an extra rule>

## State

- Thread: <Role> <number>
- Last commit processed: <hash>
- Work in flight: <spec IDs, and where each one stands>
- Waiting on another thread: <the request or finding, and who has it>

## Notes

- <something learned that is not yet a rule, a lesson, a spec note, or a decision>
