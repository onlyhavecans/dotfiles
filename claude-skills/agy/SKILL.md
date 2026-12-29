---
name: agy
description: Delegate a review, second opinion, diagnosis or task to Google's Antigravity CLI (`agy`, Gemini models) from Claude Code. Use when the user asks for Antigravity, agy or Gemini to do or check something. Not for questions about the agy CLI itself; for a review by all three models use the `council` skill.
---

# Delegating to Antigravity (agy)

`agy -p` runs one prompt headless and prints the answer. It starts with no context from this
session: the prompt is everything it knows.

Write the prompt to a file with the Write tool, in a temp directory of its own outside the repo,
and pass it as `"$(cat "<prompt-file>")"` with an absolute path. A prompt typed inside double
quotes gets its backticks and `$(...)` run by the shell, and agy does not read a prompt from stdin.

## Read-only (review, diagnosis, second opinion) — the default

End the prompt file with this line. Without it agy sometimes writes a plan and asks for approval
instead of answering:

> Answer directly. Do not write a plan, do not run shell commands and do not modify any files.

```sh
cd "<repo>" && agy -p "$(cat "<prompt-file>")" --mode plan --add-dir "<prompt-dir>" \
  --print-timeout 8m < /dev/null
```

- Give the shell call a 10-minute timeout, or run it in the background. Runs take from 10 seconds
  to several minutes.
- Plan mode is advisory, not a sandbox. In testing (agy 1.6.5) it read files and edited none, but
  an allow rule in the user's own agy settings can still let it run a command that writes. Run
  this before and after; if the output differs, something changed during the run: tell the
  user, do not revert it silently. It hashes tracked changes and the contents of untracked
  files, so it also catches an edit to a new file under review; ignored files are not covered.

  ```sh
  git status --short -uall; { git diff HEAD; git ls-files -o --exclude-standard -z | sed -z 's|^|./|' | xargs -0r sha256sum; } | sha256sum
  ```
- Do not add `--disable-slash-commands`: it switches plan mode off, and agy then edits files.
- A headless run cannot ask for permission. A shell command with no allow rule is denied, and the
  whole run returns `no output produced` with exit code 0. So give it files, not commands: run
  the command yourself and save its output in the prompt directory. For a diff review that is
  `git diff <base>...HEAD` for a branch or `git diff HEAD` for local changes (ask which only if
  it is unclear). `git diff` leaves out untracked files: name the ones that belong to the change.
- `--add-dir` (repeatable) adds a directory to agy's workspace, which makes it writable in a
  write-capable run. Name each file in the prompt by absolute path as well. Never pass a shared
  directory such as `/tmp`, or the main checkout from a worktree.

## Write-capable (implementation)

Only when the user asked for agy to make changes. Make a worktree with
`git worktree add -b <branch> <path> HEAD`, at a path outside the repo, and run agy there, never
in the main checkout. Uncommitted changes are not in the worktree: tell the user if the task
depends on them. When it is done, tell the user the path and branch; do not merge or remove it
yourself.

```sh
cd "<worktree>" && agy -p "$(cat "<prompt-file>")" --mode accept-edits --print-timeout 30m < /dev/null
```

- Run it in the background: it outlasts a foreground shell call.
- `accept-edits` edits files without asking. Shell commands without an allow rule are still
  denied, and one denied command loses the run's output even though the edits stay. So tell it
  in the prompt to edit only and not to run commands; run the build and tests yourself.
- Do not use `--dangerously-skip-permissions` or `--mode auto` unless the user asks.
- Afterwards read `git status --short` and `git diff` in the worktree, and read new untracked
  files, before reporting anything as done. A failed or timed-out run can leave partial edits:
  look at them before rerunning, and ask only for what is unfinished.

## Options

- `--output-format json`: returns `conversation_id`, `status` and `response`. Use it on the first
  run when a follow-up is likely.
- `--conversation <id>`: follow up in the same conversation. Run it from the same directory and
  repeat every flag and that mode's prompt rule (the read-only line, or edit only). Do not use
  `-c`: the most recent conversation may not be yours.
- `--model <id>`, `--effort <none|low|medium|high|xhigh|max>`: leave unset unless the user asks.
  `agy models` lists the ids.

## Writing the prompt

- State the goal, the files to read, facts you have already verified, and the output you want.
  For a review: findings as `path:line`, most severe first, each with a fix.
- Do not give it your conclusion to confirm. Ask the question.

## Using the result

- Exit code 0 does not mean it worked. An empty answer, `no output produced`, or in JSON a
  `status` other than `SUCCESS` or an empty `response`, is a failed run. Read the message, fix
  the cause (usually a denied command) and rerun once at most. `agy usage` shows quota if nothing
  else explains it. If it says to sign in, ask the user to run `agy login`.
- Its findings are claims. Check each against the code before acting on it, and say which you
  confirmed and which are agy's alone.
