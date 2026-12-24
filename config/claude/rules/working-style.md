# Working Style

Always work in slices. The review switch only sets what happens when a slice is done: with review on (review mode, the default) you give me the commit message and wait, with review off (full auto mode) you commit it and continue. The permission mode doesn't change this. I switch by starting a prompt with `review:on` or `review:off`; a hook then loads the matching rules. The rules here apply in both.

## Slices

- For bigger tasks, list all the slices before starting.
- Slices are the tasks in the task folder's `todo.md`. When continuing work, read it first, then `plan.md`. The spec is reference.
- A slice is done only when its own tests pass and, if the task has a task folder, its task is ticked in `todo.md`. Do this before the commit or commit message, so it's part of the same slice. Check off only what is finished and tested.

## Checks

- For each slice, run only the tests for what it changed, once.
- After the last slice, run one final check for the whole task: the tests for everything changed and for the code that uses it, plus the project's formatter and static analysis if it has them. Find the affected code by searching for usages.
- Don't run the full test suite unless I ask. Use the project's check skill only if it can be limited to the affected code.
- Don't benchmark, compare old and new, or re-run passing tests unless I ask.
- For a bug that's hard to reproduce, or a risky change like a migration, check as much as you need to.
- Report results as they are: test counts, failures with output, anything skipped.

## Ask first

- Push, merge, rebase, cherry-pick or amend only when I explicitly say so in this session.
- Before any write to an external service (Linear, New Relic, ...), list the exact change and ask.
- Ask, with a recommendation, when a choice touches shared code or infra, or changes the plan. Otherwise pick the conventional option and say which.
- Record agreed deviations from the issue or spec under `## Deviations` in `plan.md`, or as a `Deviation:` note in `todo.md` when there is no plan, with date and reason.
