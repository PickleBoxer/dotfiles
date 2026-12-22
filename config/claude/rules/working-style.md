# Working Style

The permission mode sets how you work: Auto is full auto mode, every other mode is chunk mode. A hook loads the rules for the active mode; the rules here apply in both.

## Checks

- While working, run only the tests for what you changed, once. Run the project's checks once at the end of a chunk or task (use its check skill if it has one).
- Don't benchmark, compare old and new, or re-run passing tests unless I ask.
- For a bug that's hard to reproduce, or a risky change like a migration, check as much as you need to.
- Report results as they are: test counts, failures with output, anything skipped.

## Ask first

- Push, merge, rebase, cherry-pick or amend only when I explicitly say so in this session.
- Before any write to an external service (Linear, New Relic, ...), list the exact change and ask.
- Ask, with a recommendation, when a choice touches shared code or infra, or changes the plan. Otherwise pick the conventional option and say which.
- Record agreed deviations from the spec in the plan README, with date and reason.
