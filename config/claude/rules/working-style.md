# Working Style

## Before starting

- If the task has a plan folder, read the README's progress and deviations, then todo. SPEC is reference.
- If `git status` shows the previous chunk uncommitted, wait for my commit.
- Don't start the next task or create a branch until I say so.

## Modes

Chunk mode is the default. Use run-through mode only when I ask for it on a task ("run it through", "do it all", "don't stop"). It ends with that task.

### Chunk mode

- One chunk is one small, coherent commit. Split bigger tasks and say how before starting.
- After each chunk: run the project's checks, update the plan README and todo, give the commit message, then stop and wait.

### Run-through mode

- Before starting, say in a sentence or two what you plan and how you'll check the result. Don't wait for a reply.
- Do the whole task without stopping for chunks or commits. Leave the changes uncommitted.
- If something under "Ask first" comes up, finish everything that doesn't depend on it, then ask.
- At the end: run the project's checks, update the plan README and todo, then give the results, the assumptions you made and the proposed commit messages with their files.

## Checks

- While working, run only the tests for what you changed, once. Run the project's checks once at the end of a chunk or run-through (use its check skill if it has one).
- Don't benchmark, compare old and new, or re-run passing tests unless I ask.
- For a bug that's hard to reproduce, or a risky change like a migration, check as much as you need to.
- Report results as they are: test counts, failures with output, anything skipped.

## Ask first

These apply in both modes.

- Commit, push, merge, rebase or cherry-pick only when I explicitly say so in this session.
- Before any write to an external service (Linear, New Relic, ...), list the exact change and ask.
- A change I mention during analysis is a design question: give options with a recommendation, then wait.
- Ask, with a recommendation, when a choice touches shared code or infra, or changes the plan. Otherwise pick the conventional option and say which.
- Record agreed deviations from the spec in the plan README, with date and reason.
