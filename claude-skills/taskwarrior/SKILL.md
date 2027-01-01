---
name: taskwarrior
description: Read and change Taskwarrior tasks (`task`) and Timewarrior time (`timew`) with the user's areas (personal, work), contexts, tags, estimates and timer hook. Use for any ad hoc task or time request (add, find, update, reschedule, complete or delete tasks, start or stop work, fix tracked time), before task edits in the daily, weekly, morning or evening review, and when changing the Taskwarrior config.
---

# Taskwarrior and Timewarrior

This skill has the data model and the safe commands. A review skill decides what to collect, propose
and approve. If a review skill is running, its scope, approval and failure rules win.

## Every command

```bash
task rc.context= rc.verbose=nothing <filter> export </dev/null | jq ...              # read
task rc.context= rc.confirmation=0 <uuid> modify <changes> </dev/null                # write
task rc.context= rc.confirmation=0 rc.bulk=0 <uuid> <uuid> <uuid> modify ... </dev/null  # 3 or more
```

- **`rc.context=`** always. The active context changes under you, and it is applied unevenly: reports
  and `count` use it, `export` and `modify` ignore it, and `add` in `work` sets `area:work`. Put the
  scope in the filter instead: `area:work` or `area:personal`. Tasks completed before 2026-12-27 can have
  the old areas: `dnsimple` (work), `music`, `streaming`, `home` (personal).
- **`</dev/null`** always. Without it a prompt hangs; with it a prompt means no.
- **`rc.bulk=0`** for 3 or more tasks. `rc.confirmation=0` alone changes nothing there and exits 1.
  Run the same filter as a read first and check the list.
- **UUIDs, not IDs**, for writes. IDs are renumbered after `done` and `delete`. If the user gives an ID,
  resolve it once: `task rc.context= rc.verbose=nothing <id> export`. Show IDs to the user, read fresh
  after the last edit.
- **Check the attribute name.** `modify projct:foo` does not fail: it replaces the description with
  `projct:foo`. To change a description, write `description:"..."` or `/old/new/`.

## Data model

The rules for the fields (what each value means, estimates, the daily aim) are in `notes/System Flow.md` of the
personal vault, `~/Documents/Obsidian/Vault`. The allowed values are in `~/.config/task/taskrc`
(`task _get rc.uda.area.values`). Do not copy them here. This table is what you need for a command:

| Field | Meaning |
| --- | --- |
| `area` | One per task. None = inbox |
| `project` | The slug of a project note, with sub-projects as `nnn.setup`. None = single action |
| `+next` | Selected for today |
| `+waiting` | Waits on another person. Description `Who: what`. `due` is the next follow-up. Each follow-up is an annotation |
| `+claude` | An agent is working on it now: the "In progress" column of `task_kanban`. Add it when you begin work on a task, remove it when you stop or complete it. Do not `start` the task: that runs the user's timer |
| `estimate` | Pomodoros. Only on `+next` tasks |
| `value` | None counts as high |
| `url` | The primary link: issue, PR, website or `obsidian://`. Not in an annotation |
| `due` | A hard deadline (do or drop), the next follow-up of a `+waiting` task, or the date of a recurring task. Never add or guess one: set it only if the user gives a deadline. "Do it Friday" is `scheduled` |
| `scheduled` | The first day the task can start (office closed, part not here yet), or a day the user names. `+READY` reports hide it until then, but the weekly review still shows it. Never use it to spread work over days: that is `+next`, set in each daily review |
| `wait` | Hides the task everywhere until the date, the weekly review too. Only for reminders that are months away and tasks of a held project (its `revisit` date). Not together with `scheduled` |
| `depends` | Another task blocks it. Use this, not a guessed date |

- `+waiting` is the user's tag. `+WAITING` and `task waiting` are different: tasks hidden by a `wait` date.
- `+READY` hides blocked tasks and future `wait` or `scheduled` dates, but not `+waiting` tasks.
- Project scope and Someday Maybe live in Obsidian, not in Taskwarrior.

## Find

Reports to show the user: `today`, `next`, `stale`, `inbox`, `waitingfor`, `proj`, `lastweek`. For
anything you process, use `export`. Useful filters:

```bash
+PENDING area.none:                                         # inbox
+READY -waiting '( +next or +ACTIVE or +OVERDUE or +TODAY )'  # today, without waiting
+PENDING url:<url>                                          # the task of a PR or issue
+PENDING description.has:<word>
status:completed end.after:<YYYY-MM-DD>
```

Export dates are UTC. `task_stalled` lists active personal projects with no ready task.
`task_kanban [filter]` prints the board: backlog, in progress (`+ACTIVE` or `+claude`), done in the last 7 days.
`task_untag -n` previews a reset of all `next` tags and estimates, in the two areas; without `-n` it applies it.

## Change

Look for an existing task (by `url` or description) before you add one.

```bash
task rc.context= rc.verbose=new-uuid add area:<area> project:<slug> url:<url> -- "<description>" </dev/null
task rc.context= rc.verbose=new-uuid add area:<area> +waiting due:<follow-up> -- "Who: what" </dev/null
```

`rc.verbose=new-uuid` prints the UUID of the new task. Text after `--` is literal. If the area is not
clear, leave it out: the task goes to the inbox. Use a project slug that exists
(`task rc.context= rc.verbose=nothing +PENDING _unique project`).

These go after `task rc.context= rc.confirmation=0 <uuid>`:

| Goal | Command |
| --- | --- |
| Plan for today | `modify +next estimate:<1\|2\|b>` |
| Remove from today | `modify -next estimate:` |
| Set or clear the first day it can start | `modify scheduled:<date>`, `modify scheduled:` |
| Clear a false deadline | `modify due:` |
| The deadline itself moved | `modify due:<date>` |
| Log a follow-up | `annotate -- "Followed up: <how>"`, then `modify due:<next>` |
| Hide until a date, or show again | `modify wait:<date>`, `modify wait:` |
| Block on another task | `modify depends:<uuid>` |
| Work is complete | `done` |
| Not necessary | `delete` |

- For a recurring task, the `</dev/null` answer limits the change to that one instance. To change the
  whole series, ask the user first.
- Apply what the user asked for. Ask before a delete they did not name, or a bulk change they have not
  seen the list for.
- `echo y | task undo` reverts only the newest change, and does not run the timer hook. Read what
  `task undo </dev/null` prints first: the newest change can be from the user or a sync.
- After ad hoc edits, run `task sync` once so the other machines get them.

## Timer

An `on-modify` hook links the two tools: `task <uuid> start` runs `timew start` with the area, project,
value and description as tags, and `stop`, `done` or `delete` stops it. Start and stop work through `task`, so
both agree. Do not start or stop a task unless the user asks.

- Before you start a task, `stop` the one in `+ACTIVE`. The hook does not: the old task stays active, and
  stopping either one later stops the timer.
- An edit to an active task does not change its interval. Retag `@1` with `timew` if it matters.
- The lock screen stops the active tasks and the timer. To resume, `start` the task again.
- `timew stop` alone leaves the task active, and `task start` then fails. `stop` the task first.

Read with `timew export <range> [tag]` (JSON), `timew summary :ids <range>`, or `timew review :week`
(hours by area and value). `timew get dom.active` prints 1 if the timer runs.

Correct the time log only when the user asks. Read `timew summary :ids` immediately before each change,
because `@N` counts back from the newest interval and moves.

```bash
timew tag @N <area> <high|low>         # an interval needs one area and one value
timew untag @N <tag>
timew modify end @N <time>             # a timer left on; add :adjust only to overwrite a neighbour
timew track <start> - <end> <area> <project> <high|low> "<description>"
timew undo                             # reverts the last timew command
```

## Review tasks

The recurring `+review` tasks ("Morning review", "Evening review", "Weekly review") track the time of the reviews. They are not work items: leave them out of lists, totals and estimates.

- The user starts each one before the review and completes it after. The review skills do not start, stop, or complete them.
- Missed review: the user does nothing. The next run of that review deletes the older instances (`review-task.sh` of the morning review) and records their dates.

## Configuration

| File | Content |
| --- | --- |
| `~/.taskrc` | This machine only, in no repo: the include of the shared config, the active `context`, `recurrence` |
| `~/.config/task/taskrc` | Shared, in the dotfiles repo: UDAs, contexts, reports, urgency, colors |
| `~/.config/task/secrets.rc` | Sync credentials. Do not read or print it |
| `~/.config/task/hooks/`, `~/.config/timewarrior/` | The timer hook, `timewarrior.cfg`, the `review` extension. In the dotfiles repo |

- `task context <name>` and `task config` write to `~/.taskrc`. That is the purpose of the file: it keeps
  context changes out of the repo. Do not move its lines to the shared config or commit it.
- Do not run `task context <name>` for your own work. It also changes the user's terminal and bar.
- Edit the shared file directly for a UDA, report or shared context; `task config` would put it on one
  machine only.
- `recurrence=1` belongs on one machine only. More than one makes duplicate recurring tasks.
- The area list is `uda.area.values` in `taskrc`. `reports.review.areas` in `timewarrior.cfg` has the same
  areas and the old names, so that reports on old time stay correct.
