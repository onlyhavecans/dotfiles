# Global Claude Instructions

<!-- td-agent-instructions:start -->
<!-- td-agent-instructions:version=3 -->

## Working with td

td keeps task context durable across sessions. In a new context, run `td usage --new-session -q` to see current work.

Use your judgment about how much tracking a task needs. For substantive work: `td start <id>`, record progress with `td log`, hand off with `td handoff <id>`, then `td review <id>`.

Closing needs a review. Say who did it (default trusted mode; delegated/strict allow only the first):

- independent session: `td approve <id> --reason "..."`
- a sub-agent: `td approve <id> --reviewed-by "<who>"`
- you: `td approve <id> --self-review --reason "..."`

Prefer a reviewer with its own `TD_CONTEXT_ID`; never name one who did not review.

Run `td usage` or `td <command> --help`.

<!-- td-agent-instructions:end -->

## Communication Style

- Lead with working code
- Keep code comments trim and to the point; avoid narrative comments or explaining historical state
- Follow commit conventions of the repo; If recent commits are inconsistant ask before committing

## Preferred Tools

- Terminal: tmux with workmux. Use the `worktrees` skill to open worktrees and to spawn agents I can watch and track.
- Use `fj` [forgejo-cli](https://codeberg.org/forgejo-contrib/forgejo-cli) for managing prs on the onlyhavecans.works forgejo instance
- Use `gh` for all github based repos

## Code Changes

- Prefer the stdlib over a third-party package when both are equally simple
- Before a sweep across many files (modernize, upgrade, refactor), confirm the scope: one file, one module, or the whole project

## Memories

- If you find a memory that seems to be inaccurate our out of date, like mentioning a tool you can't find, raise this up so we can correct it.

## Safety Rules

- Never force push to main/master
- Never skip hooks (e.g. `--no-verify`)
- Never `git reset --hard` without explicit approval
- Never commit secrets
