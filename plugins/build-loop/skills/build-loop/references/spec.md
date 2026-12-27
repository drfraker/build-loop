# Spec for records with states and risky flows

**Questions to settle** (skip what the code already answers): who uses it and where; each state and who can move it to the next; permissions and tenant limits; what is stored and must never be stored; what the user sees on each error; money, dates, and time zones; other paths that do the same thing (API, jobs, commands, native app).

**State chart.** Put a Mermaid `stateDiagram-v2` in the issue for each record with states. Each arrow names the action and who may take it. Each arrow gets a test. Each important missing arrow gets a refusal test.

**Property tests.** For a rule that must always hold (balances, ledgers, idempotent retries), send seeded random commands through the real entry point, repeat some with the same idempotency key, and check the rule after each one. Use a fixed seed in CI and print the seed on failure. Then break the rule in the code once to see the test fail. Use the test library that the project has.

**Model check.** Only for a flow where a rare order of steps loses money or data, and with the owner's approval: `pstack:create-formal-verification-skill`. Replay each broken path against the real code before you call it a bug.
