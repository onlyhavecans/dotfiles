---
name: docs-diataxis
description: Audit or restructure a project's docs tree with the Diátaxis framework (tutorials, how-to guides, reference, explanation). Use when the user mentions Diátaxis, asks whether a doc is a tutorial or a how-to, or wants a docs tree reorganized. For routine README, changelog or stale-docs updates, use docs-updater instead.
argument-hint: "[audit|refactor] [path]"
---

Apply Diátaxis (https://diataxis.fr) strictly. There are two modes. If the request does not name
one, run `audit`.

- `audit`: inventory, classify, find gaps. Change nothing. Give the report.
- `refactor`: everything `audit` does, then restructure the docs tree. Give the report plus a
  move map.

## The four quadrants

Classify by what the reader is doing, not by what the text is about.

| quadrant | reader is | text must | text must not |
|---|---|---|---|
| Tutorial | learning by doing, led by the hand | one path, concrete steps, a visible result at each step, finish in one sitting, guarantee success | offer choices, explain why, list options, digress into reference |
| How-to | already competent, has a goal | name the goal in the title ("How to …"), assume knowledge, steps toward that goal only, link out for concepts | teach basics, explain design, be exhaustive |
| Reference | working, needs a fact | austere, complete, consistent shape, mirror the structure of the thing described, state facts | instruct, persuade, explain rationale, walk through tasks |
| Explanation | reflecting, wants understanding | discuss why, trade-offs, history, alternatives, context | give steps, list every option |

A page that serves two readers serves neither. A section can be mis-quadranted inside a page that
is otherwise right; classify at section level. A paragraph of rationale inside a reference page is
still wrong after it is moved to a different reference page: re-classify everything you move.

## Procedure

### 1. Inventory

Find every document a reader can reach: `README*`, `CONTRIBUTING*`, `CHANGELOG*`, `docs/**`,
`examples/**/README*`, man pages, `--help` text, in-app help pages, doc comments that are rendered
(`cargo doc`, `pydoc`, JSDoc sites). Exclude vendored trees (`node_modules`, `target`, `vendor`,
`.git`). Contributor and maintainer docs are in scope: `CONTRIBUTING` is a page like any other.

Learn the repo's doc conventions before touching anything: license headers on doc files, a docs
linter in the build tool (Justfile, Makefile, package.json), a site generator config (mkdocs,
mdbook, sphinx, docusaurus), link style, line width. Note which of these are enforced by
`check`/CI and by what command, and read the linter so you know what it checks.

### 2. Classify

For every page, and every H2/H3 inside it, assign one quadrant and a one-line reason. Flag
sections whose quadrant differs from their page. Flag content that is repeated in more than one
place and name which copy should own it.

### 3. Enumerate the product surface

Gaps are found against the thing documented, not against the docs. From the code, list:

- every CLI command and flag, with defaults
- every config key, including nested ones, with defaults and bounds
- every environment variable read
- every HTTP route and WebSocket/IPC message, and which need auth
- every file format the program reads or writes
- every error code or named failure
- every user-facing surface (UI pages, panels, URL parameters)
- every operational task: install, upgrade, run as a service, run behind a proxy, back up or
  move data, run several instances, rotate credentials
- every integration the README or vision names (a product named as a first-class goal with no
  page is the highest-priority gap)
- every maintainer task the build tool exposes: release, CI replay, regenerate assets
- every audience: who uses this, who extends it, who integrates with it, who maintains it

Then for each item ask: is there a reference entry? A how-to for its common task? Does a tutorial
touch it if a beginner needs it? Is there an explanation if it embodies a design decision?

Where it is cheap, run the program to check what the docs claim: `--help`, `--version`, a dry
start, a request against a running instance. Docs that contradict the binary are bugs; list them
under **Corrections** in the report and fix them in refactor mode.

### 4. Report

Produce, in this order:

1. **Map**: table of page → quadrant → notes on mixing.
2. **Mixing**: sections in the wrong quadrant, with where they should live.
3. **Corrections**: claims the code or the running program contradicts, with `file:line`.
4. **Gaps per quadrant**: what is missing, one line each, ranked by how many readers hit it.
   Split into *filled* (refactor mode, from verified facts) and *open*. For each open gap give
   the proposed page title and one line on what a human must supply, so the next run can fill it.
5. **Structure**: index or landing page present? Navigation by reader intent or by file?
   Audiences distinguished?
6. **Refactor plan** (audit mode: proposed; refactor mode: what was done): the target tree and
   the move map, old section → new page. List every deletion and every deliberate exception,
   with the reason.

Be specific: name files and headings. Do not pad. Do not praise.

### 5. Refactor (refactor mode only)

Target tree, adapted to whatever the repo already uses. Create a directory only when there is
content for it; list an empty quadrant as a gap in the report instead:

```
docs/
  index.md            # one heading per quadrant that has pages, by reader intent; then a "By audience"
                      # section listing each audience's entry points in reading order
  tutorials/
  how-to/
  reference/
  explanation/
```

Rules:

- **Move, do not rewrite.** Every fact in the old docs appears in the new docs. Split and
  re-home text; tighten wording only where the quadrant demands it (strip "why" from reference,
  strip options from tutorials). Keep the author's voice.
- **Never invent facts.** New pages for gaps contain only what you verified in the code, with a
  `file:line` in your report. Where a gap needs knowledge you cannot verify (measurements,
  hardware behaviour, third-party product steps), create the page with the verified skeleton and a
  clearly marked `<!-- TODO(docs): … -->` naming exactly what a human must supply. Never write a
  step you have not confirmed works.
- **One owner per fact.** Where content was duplicated, keep one copy in its correct quadrant and
  link the others to it. After the move, grep for sentences that appear on two pages.
- **Keep every inbound link working.** Grep the whole repo, including code comments, CI, issue
  and PR templates, scripts, and the changelog, for links to moved files and anchors, and update
  them. If the repo has a docs linter, run it until it is clean. Leave no stub or redirect page
  unless the repo's site generator needs one. Do not leave a page outside its quadrant directory
  because something links to it: fix the link.
- **Preserve conventions**: license headers, line width, link style, heading case, index tables,
  anchor names other files depend on.
- **Titles**: tutorials "Your first …" / "Getting started with …"; how-tos "How to …"; reference
  named after the thing ("CLI", "Configuration", "manifest.json"); explanation named after the
  idea ("Why avatars are folders").
- **Reference pages** mirror the structure of what they describe: one entry per command, key,
  route, or field, in the order the code declares them, same shape every entry, with defaults
  and bounds.
- **Tutorials** end with a "What you learned" and a "Where next" pointing into how-to and
  explanation. **How-tos** open with prerequisites and end with related how-tos.
- **README** stays the front door: a short description, install, the shortest example, and a
  documentation table with one row per quadrant that has pages, linking to the index. Move everything
  else out.
- **Changelog**: never edit an entry's content. Updating a link in it to a moved file is required,
  not forbidden.
- Do not touch code or tests except to update doc links in comments.
- Do not commit. Do not delete files the user wrote unless their entire content has been moved;
  list every deletion in the move map.

### 6. Verify (refactor mode)

Run the repo's doc checks (`just docs-check`, `make docs`, `mkdocs build --strict`, whatever
exists) and any header, formatter or lint checks that cover the files you touched, including code
files whose comments you edited. Grep for links to every path you moved. Read each new page top
to bottom once, as its intended reader, and fix anything that breaks the quadrant rules above.
Report the commands you ran and their results verbatim if anything failed.
