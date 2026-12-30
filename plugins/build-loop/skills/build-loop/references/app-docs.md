# App docs

App docs explain how the app works today, for people and agents that change it. They live in the repo, so they change in the same PR as the code. Plans, ideas, and history belong on GitHub.

## The switch

One line in the rules file:

```text
App docs: on
```

`App docs: on (path/to/docs)` uses another folder than `docs/app`. `App docs: off`, or no line, turns the step off.

## A page

One page for each area of the app, at most about 150 lines:

```markdown
---
covers:
  - app/Billing/**
  - resources/js/pages/billing/**
---

# Billing

What it does, in two or three sentences.

## How it works
The main flow, the records and their states, and where each rule lives (file names).

## Rules that are easy to break
What must stay true, and why.
```

`covers` lists path globs, one per line. `**` crosses folders. Keep each glob narrow: a page that covers everything is flagged by every change.

Write what the code does not show: the flow across files, the reasons, the traps. Leave out what one file already says.

## Keep it current

`scripts/app-docs.sh origin/<base>` compares the branch with its fetched base and prints:

| Line | Do |
| --- | --- |
| `CHECK <page>` | Covered code changed and the page did not. Read the page against the diff. Update it, or give the reason in the PR. |
| `OK <page>` | Covered code and the page both changed. |
| `DEAD <page>: <glob>` | The glob matches no file. Fix it, or delete the page. |
| `NONE <n> changed files...` | No page covers these files. Write a page when the change adds an area of the app. |

Add pages as areas change. Do not document the whole app at once.
