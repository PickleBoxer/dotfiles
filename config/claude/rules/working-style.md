# Working Style

## Before starting

- If the task has a plan folder, read the README's progress and deviations, then todo. SPEC is reference.
- If `git status` shows the previous chunk uncommitted, wait for my commit.
- Don't start the next task or create a branch until I say so.

## Chunks

- One chunk is one small, coherent commit. Split bigger tasks and say how before starting.
- After each chunk: run the project's checks (use its check skill if it has one), update the plan README and todo, give the commit message, then stop and wait.
- Report results as they are: test counts, failures with output, anything skipped.

## Ask first

- Commit, push, merge, rebase or cherry-pick only when I explicitly say so in this session.
- Before any write to an external service (Linear, New Relic, ...), list the exact change and ask.
- A change I mention during analysis is a design question: give options with a recommendation, then wait.
- Ask, with a recommendation, when a choice touches shared code or infra, or changes the plan. Otherwise pick the conventional option and say which.
- Record agreed deviations from the spec in the plan README, with date and reason.
