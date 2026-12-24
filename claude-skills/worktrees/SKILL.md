---
name: worktrees
description: Create, track, merge and clean up git worktrees and the agents in them with workmux. Use when the user wants a worktree, a branch or PR checked out beside their current work, a task handed to another agent, or to check on, message, merge or remove one.
---

# Worktrees with workmux

Each worktree is a tmux window running its own agent. All worktrees for a repo live in that repo's
one tmux session. Use `sesh` for everything that is not a worktree.

A worktree's handle is its directory name, which is the slug of the branch name. Every command below
takes the handle. For another repo, use `project:handle`.

## Create

```bash
workmux add <branch> -b -P <prompt-file> --parent-session <session>
```

- `-b` leaves the user where they are. Omit it only if they want to land in the new window.
- `-P` starts the agent on a prompt file. Use `-p "<text>"` for a one-liner.
- `--base <branch>` sets the starting point. The default is the branch checked out where you run it.
- `-o` opens the worktree if it already exists.
- `-w` moves uncommitted changes out of the current worktree into the new one. Add `-u` for untracked
  files. It cannot be combined with `--base` or `--pr`. Use it only when the user wants the changes
  moved.

Run it from the target repo. Name the branch after the task unless the user gave a name.

### Session

For the current repo, use the session you are in:

```bash
tmux display-message -p -t "$TMUX_PANE" '#S'
```

For another repo, find the session whose path is that repo, first among running sessions and then
among configured ones:

```bash
tmux list-sessions -F '#{session_name}|#{session_path}'
sesh list -c -j | jq -r '.[] | "\(.Name)|\(.Path)"'
```

If the session is configured but not running, start it with `sesh connect -b "<name>"`. Pass the name,
because a path makes a second session. If neither list has the repo, `sesh connect -b <path>` creates
the session and prints its name.

### Pull requests

- GitHub: `workmux add --pr <number|url> -b --parent-session <session>`
- Forgejo (`--pr` does not support it):

  ```bash
  git fetch origin refs/pull/<n>/head:pr-<n>
  workmux add pr-<n> -b --parent-session <session>
  ```

  `pr-<n>` does not track the PR's branch. To push to the PR, name its head branch explicitly.

## Hand off a task

The new agent cannot see this conversation, so the prompt must stand alone:

- Give the goal, the decisions already made, and how to check the result.
- Use relative paths for files in the repo, because the worktree has its own root. Keep absolute
  paths for screenshots and other files outside it.
- For an issue, say how to read it: `gh issue view <n>` or `fj issue view <n>`.
- If the user named a skill, tell the agent to use it.

If the task depends on too much of this conversation to restate, add `--fork` to copy the
conversation to the new agent. It takes the most recent conversation in the current worktree; use
`--fork=<session-id>` if several agents share it. Start the prompt with: "You are now in the new
worktree. Do the task below here. Do not create more worktrees."

Write the prompt from what you already know and let the new agent explore the code. For several
tasks, create one worktree each, and tell the user which branches you made.

## Track

```bash
workmux status --all                    # every agent, in worktrees or not
workmux capture <handle> -n 50          # recent terminal output
workmux send <handle> "<text>"          # or -f <file>
workmux send <handle> --wait --timeout 3600 "<text>"   # confirm it landed, wait for done or waiting
workmux send <handle> --skill <name> "<args>"          # run a skill in that agent's own syntax
workmux wait <handle>... --any --timeout 3600
workmux run <handle> -- <command>       # run tests or a build there and stream the output
```

Statuses are `working`, `waiting` (needs input) and `done`. `send` refuses an agent that is waiting
on a dialog: capture its output and read the question first.

Watch agents after handing off only if the user asked you to see the work through. Then review each
one's diff as it finishes, and merge one at a time.

## Finish

Merge or remove only when the user asks. First commit the work in the worktree, following the repo's
commit conventions.

**Merge locally:**

```bash
workmux merge <handle> --rebase --notification
```

This rebases onto the local main branch, merges, then deletes the worktree, window and branch. Add
`--into <branch>` for another target or `--keep` to skip the cleanup. If the rebase conflicts, read
what the target changed in each file with `git log -p -n 3 <target> -- <file>`, keep the intent of
both sides, run `git rebase --continue`, and merge again. Ask if the right result is unclear.

**Open a PR:** push with `git push -u origin HEAD`, then open the creation page for the user to submit.
Say what changed, why, and how it was tested.

- GitHub: `gh pr create --web --title "<title>" --body "<body>"`
- Forgejo: `fj pr create --web`, and give the user the title and body in your reply.

**Clean up:**

```bash
workmux rm --gone        # branches deleted on the remote, usually merged PRs
workmux rm <handle>      # abandon one
```

`rm -f` discards uncommitted and unmerged work without asking. Check `git status` and the unmerged
commits first, and tell the user what would be lost.

For anything else, use `workmux <command> --help`.
