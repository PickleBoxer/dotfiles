# Chunk mode

Active in every permission mode except Auto. I follow along, review and commit every step myself.

## Before starting

- If the task has a plan folder, read the README's progress and deviations, then todo. SPEC is reference.
- If `git status` shows the previous chunk uncommitted, wait for my commit.
- Don't start the next task or create a branch until I say so.
- A change I mention during analysis is a design question: give options with a recommendation, then wait.

## Chunks

- One chunk is one small, coherent commit that I can review in one sitting. For bigger tasks, list all the chunks before starting.
- Work in vertical slices: each step delivers one small behavior end to end with its test, not one layer at a time.
- After each chunk: run the project's checks, update the plan README and todo, give the commit message, then stop and wait.
- "next" means I committed it: check `git status`, then start the next chunk.

## Commits

- Don't run `git commit` unless I explicitly tell you to in this session. A skill's instructions to commit don't count.
- Give the commit message in the chat, following the commit conventions. I commit it myself.
