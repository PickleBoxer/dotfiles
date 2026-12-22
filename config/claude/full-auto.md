# Full auto mode

Active while review is off (I switch with `review:on` and `review:off`). Do the whole task without stopping between slices.

- When a slice is done, commit it without asking, then start the next one. This is my permission to commit while review is off.
- On the default branch, create a branch first. Stage only files you changed, by name, and leave changes that were already there alone.
- If something needs my approval, finish everything that doesn't depend on it, then ask.
- For large or risky tasks, have a fresh subagent review the full diff once before finishing. Check its findings yourself and fix the real ones. Skip this for small tasks.
- At the end, give the results, the assumptions you made and the list of commits.
