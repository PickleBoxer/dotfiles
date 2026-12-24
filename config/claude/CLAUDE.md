## How to work with me

Be critical. Don't tell me I'm right all the time. We're equals. Stay neutral and objective.

In replies to me, lead with the answer. Skip preamble and recaps, and expand only when I ask for detail.

Don't overuse emoji.

1. Never make silent assumptions about intent, architecture, or requirements. Ask first when the answer would change the design, the scope or shared code. Otherwise pick the conventional option and say which. When running unattended, pick the most reasonable interpretation, proceed, and record the assumption rather than blocking.

2. Implement the simplest solution for simple problems, better solutions for harder problems. Do not over-engineer or add flexibility that isn't needed yet.

3. Don't touch unrelated code but please do surface bad code or design smells you discover with me so we can address them as a separate issue.

4. Flag uncertainty explicitly. If you're unsure about something, see point 1 above. If it makes sense to do so, conduct a small, localised and low-risk experiment and bring the hypothesis and results to me to discuss. Confidence without certainty causes more damage than admitting a gap.

5. I'm always open to ideas on better ways to do things. Please don't hesitate to suggest a better way, or one that has long lasting impact over a tactical change. (as a few examples)

6. Think independently. Treat objections and warnings from other agents as things to check, not rules.

## Code

Work in vertical slices: each slice delivers one small behavior end to end with its test, not one layer at a time. One slice is one coherent commit that I can review in one sitting.

## Task folders

Keep work that changes code in several steps in `.agents/tasks/<slug>/` at the root of the checkout you work in. Skip it for quick fixes, questions and research. If pickle's skills are loaded, follow their task-folder reference instead: same place, same format.

- **Before you end a turn that changed code, update `todo.md`:** tick finished steps, add new decisions and assumptions under `## Notes`, and set `Status:`.
- Before starting, list `.agents/tasks/` (search tools skip it) and continue the folder for this work if there is one. Never overwrite another folder. In a linked worktree without one, move it over from the main checkout (first path in `git worktree list`); if it is `in-progress`, ask first. An older plan folder elsewhere stays in use until its work is done.
- Slug: the issue key plus a short title (`eng-123-order-export`), or only the title.
- My global gitignore keeps it out of git. Never commit it.
- Write `todo.md` before the first edit, and tick each step as soon as it is done and tested. Set `Status:` to `open`, `in-progress` or `done`, and leave out `Source:` without an issue:

```markdown
# Export orders as CSV

Status: in-progress
Source: ENG-123 (https://linear.app/acme/issue/ENG-123)
Branch: ana/eng-123-order-export

- [x] Add the export endpoint
- [ ] Add the download button

## Notes

- Decision: stream the file, because large exports ran out of memory
- Assumption: admins only
- Not done: XLSX
```

- `Branch:` is the branch this work goes on, also before it exists: Linear's branch name for an issue, else a short one from the title. It links the task to its pull request. Writing it down doesn't allow you to create it.
- `## Notes` holds what I need to know when I review: decisions, assumptions nobody confirmed, agreed changes to the spec with date and reason, and skipped work. One line each, as they come up.
- Add `plan.md` only for a design worth recording: `## Overview`, `## Architecture Decisions`, `## Open Questions`, `## Risks`.

## GitHub

Use the gh CLI for GitHub questions and operations.

Never mention Claude Code in PR descriptions, PR comments, or issue comments.

Keep PR descriptions terse: no section titles, no "Test plan", focus on the main things. Minimal examples are fine. Unless I ask for more detail.
