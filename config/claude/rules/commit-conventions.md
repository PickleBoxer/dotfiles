# Commit Conventions

Use Conventional Commits for every commit message, in any project: `<type>(<scope>): <title>`, then an optional body and an optional `Tags:` line.

- Types: `feat` (add, adjust or remove a feature), `fix` (a bug from an earlier `feat`), `refactor`, `perf`, `style`, `test`, `docs`, `build`, `ops` (infrastructure, deployment, CI/CD) and `chore`.
- The scope is mandatory: `fix(auth):`, `docs(readme):`.
- Title: imperative ("add", not "added"), lowercase first letter, no period, about 50 characters at most.
- Body: for larger commits, the why and how. Use `-` bullets when it makes more than one point.
- `Tags:` holds important metadata, such as `breaking`, `needs-tests` or `docs-only`.
- No AI attribution ("Generated with Claude Code", "Co-Authored-By: Claude") and no emojis.
