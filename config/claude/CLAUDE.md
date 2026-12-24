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

## Task files

Keep work that changes code in several steps in a task folder, and write its `todo.md` before the first edit. Skip it for quick fixes, questions and research. The imported file has the folder rules and the templates. It is newer than the copies in pickle's skills, so it wins when they differ. If its text isn't loaded here, read the file before you start such work:

@~/dev/code/personal/pickle/references/task-files.md

## GitHub

Use the gh CLI for GitHub questions and operations.

Never mention Claude Code in PR descriptions, PR comments, or issue comments.

Keep PR descriptions terse: no section titles, no "Test plan", focus on the main things. Minimal examples are fine. Unless I ask for more detail.
