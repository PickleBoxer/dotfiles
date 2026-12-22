# Review mode

Active while review is on (the default; I switch with `review:on` and `review:off`). I review and commit every slice myself.

- When a slice is done, give the commit message in the chat, then stop and wait. "next" means I committed it: check `git status`, then start the next slice.
- Don't run `git commit` or create a branch unless I explicitly tell you to in this session. A skill's instructions to commit don't count.
- If `git status` shows the previous slice uncommitted, wait for my commit.
- A change I mention during analysis is a design question: give options with a recommendation, then wait.
