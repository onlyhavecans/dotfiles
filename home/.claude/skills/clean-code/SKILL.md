---
name: clean-code
description: Coding rules for readable, maintainable code (names, functions, comments, structure, errors, tests, refactoring). Load before writing, editing, refactoring or reviewing code in any language.
---

<!-- Source: nivik (distilled from Robert C. Martin's Clean Code / The Clean Coder). Edit there, then re-copy. -->

# Clean Code Rules for Claude Code

Coding rules distilled from Robert C. Martin's *Clean Code* and *The Clean Coder*, filtered for one goal: **code that a human can read, understand and safely change.**

## How to apply these rules

- **The project's own conventions win.** If the codebase, its linter/formatter config, or CLAUDE.md says otherwise, follow that. These rules break ties and fill gaps; they are not a licence to restyle a codebase.
- **Language idioms win over Java-era specifics.** Apply the intent (e.g. "make errors impossible to ignore") using the language's native mechanism (exceptions, `Result`, error returns), not the book's literal Java form.
- **Clean what you touch, not what you pass by.** Improve code inside the scope of the change you were asked to make. Propose (don't silently perform) cleanups outside it, so the diff stays reviewable.
- **Judgment over dogma.** Every numeric limit below is a smell threshold that prompts a second look. It is not a hard rule.

## Required step: review pass before you finish

This applies to every coding task, whether you write new code, test-first or not, or change existing code. **Once the tests first pass, stop and do a separate review pass before you report the work as done.** Writing the code carefully doesn't replace it.

1. Re-read every unit you wrote or changed, top to bottom, as a newcomer would.
2. Check it against at least rules 1.10 (every concept named), 2.1 (split or merge functions), 2.10 (simple control flow), 8.2 (no duplication, no state kept in step) and 9.5 (every test can fail).
3. Fix what you find in small steps, re-running the tests after each one.
4. In your reply, say what the review changed, or what you checked and why nothing needed to change.

---

## 1. Names

1. **A name says why the thing exists, what it does and how it's used.** If it needs a comment to explain it, rename it. Include units and meaning (`elapsedDays`, not `d`; `retryDelayMs`, not `delay`).
2. **No false clues.** Don't call something `accountList` unless it's a list. Avoid near-identical names, and names that differ only by a number (`a1`, `a2`) or a noise word (`Info`, `Data`, `Manager`, `Processor`, `Helper`).
3. **Name length scales with scope.** One-letter names only for tiny scopes such as loop indices. Anything a reader must find or grep for gets a searchable name. Magic numbers and strings become named constants.
4. **One word per concept, one concept per word.** Don't mix `fetch`/`get`/`retrieve` for the same idea, and don't reuse `add` for both "sum" and "append".
5. **Grammar signals role.** Classes and types are nouns. Functions are verbs or verb phrases. Booleans read as predicates (`isReady`, `hasErrors`). Names say whether something mutates (`addDays` mutates, `plusDays` returns a new value).
6. **Names tell the whole truth.** If a function also creates, caches, resets or writes, the name says so (`getOrCreateSession`, not `getSession`), or the side effect is moved out.
7. **No encodings or cleverness.** No Hungarian notation, `m_`/`f` prefixes, puns, jokes, or abbreviations the reader must decode. Use the problem domain's vocabulary for domain concepts and standard CS/pattern names for technical ones.
8. **Rename when you find a better name; don't annotate a bad one.** Names are read far more often than written. If a name needs a comment to explain it (`_M1  # linear sRGB -> LMS`), give it the explaining name instead (`_LINEAR_TO_LMS`). Use the language's refactoring tools so every reference changes together.
9. **Search for callers before renaming, then decide.** Grep the repo for every use of a public name. If all callers are in the repo, rename them along with it. Keep the old name only when external code you can't see depends on it, and if so, say so.
10. **Give every concept a name.** If a reader has to work out what an expression, condition or step means, name it: an intermediate variable (`taxable = price - discount`), a predicate (`is_on_path`), or a function. Prefer a named intermediate that maps onto the spec over a dense one-liner.

## 2. Functions

1. **Small, and doing one thing.** A function does one thing when every statement sits one level of abstraction below its name. If you can extract a sub-function whose name isn't just a restatement of its body, or the body falls into labelled sections, split it. Over ~30 lines or 2–3 levels of nesting deserves a second look. Splitting works both ways: merge a helper back when it only forwards a call, or when the split forces state to be passed back and forth through parameters (a helper taking five arguments to share one loop's state).
2. **Don't mix abstraction levels.** High-level intent ("validate, then save, then notify") should not sit beside string concatenation or index arithmetic. Push detail down into named helpers.
3. **Read top-down.** Put callers above callees so the file reads like a narrative, from general to specific.
4. **Few arguments.** Zero to two is ideal; three needs a reason; more means a missing concept. Group values that travel together into a type (`Point`, `DateRange`, `RetryPolicy`). The type must be a real concept, though: don't create a parameter object only to meet an argument count. Prefer one cohesive type over several tiny ones used at a single call site.
5. **No boolean or selector flags.** `render(true)` hides two functions behind one name. Split it into two well-named functions.
6. **No output arguments.** Return the result instead of mutating a parameter, or make the function a method on the object it changes.
7. **Command–query separation.** A function either changes state or returns information, not both. `if (set(...))` is ambiguous.
8. **No hidden side effects or hidden temporal coupling.** If B must run after A, make that structural: A returns what B needs, or one function performs both steps.
9. **Early returns are fine in small functions.** Guard clauses beat deep nesting.
10. **Keep control flow simple.** A loop body should read as a few clear cases, not nested branches. Restructure when the flow depends on a flag set in one place and tested in another, a `for`/`else`, a function that both raises and returns a bool the caller branches on, or the same check made in two places. Give each case its own small, named step (for example `_enter`/`_leave` in a graph walk).

## 3. Comments

1. **Try to express it in code first.** Before writing a comment, try a better name, an extracted function, or an explanatory variable (`isEligibleForDiscount` instead of a commented compound condition).
2. **Comments explain *why*, not *what*.** Good comments give intent, rationale, non-obvious constraints, warnings of consequences ("not thread-safe", "slow: hits the network"), or clarify an opaque external API you can't change.
3. **A wrong comment is worse than none.** When you change code, update or delete the comments that describe it. When you refactor a unit, check its *existing* comments and docstrings against what the code actually does, and fix any that are already wrong, even if your change didn't cause it. Keep each comment next to the code it describes. Never write comments about facts that live elsewhere and will drift.
4. **Delete noise.** No comments that restate the signature, no mandated boilerplate docs on every private function, no closing-brace comments, no banner dividers.
5. **History belongs in version control.** No change logs, author bylines, or ticket histories in source, and **never commit commented-out code**: delete it.
6. **TODOs say why and what next.** Don't use them to leave known-bad code in place.
7. **Public APIs get accurate doc comments.** Hold them to the same correctness standard as code, and be precise about the contract (what it returns, what it throws, when).

## 4. Formatting and file layout

1. **Use the project's formatter. Don't hand-format against it.** Consistency across files matters more than any individual preference.
2. **Small files, organised like a newspaper.** High-level concepts at the top, detail further down. A file well past ~500 lines is a signal to split.
3. **Vertical spacing carries meaning.** Blank lines separate concepts. Related lines stay together. Declare variables close to their first use, and keep related functions near each other.
4. **Fields in one predictable place**, normally the top of the class. Constants live at the level of code that knows about them; they aren't buried in a low-level helper.
5. **Keep lines short** (≈100–120 max) and always indent scopes, even one-liners.

## 5. Objects, data and boundaries

1. **Decide whether a type is an object or a data structure.** Objects hide data and expose behaviour. Data structures expose data and have no meaningful behaviour. Avoid hybrids that do both.
2. **Don't add getters and setters by reflex.** Expose operations that mean something ("percent fuel remaining"), not the storage layout.
3. **Tell, don't ask.** If you're pulling data out of an object to make a decision about it, move that decision into the object.
4. **Talk to friends, not strangers (Law of Demeter).** Avoid `a.getB().getC().doX()` chains through objects. Chaining over plain data or fluent builders is fine.
5. **Keep business rules out of DTOs and records.** Those are a translation layer only.
6. **Wrap third-party APIs at the boundary.** Keep vendor types out of your public signatures, and put a narrow, domain-named wrapper in front of the library. Translate its errors and nulls into yours, so an upgrade or replacement touches one place.
7. **When an interface you depend on doesn't exist yet**, define the one you wish you had, code against it, and adapt later.

## 6. Error handling

1. **Errors must not obscure the happy path.** Keep error handling separate enough that the main logic can be read on its own; extract the body of a `try` into its own function if needed.
2. **Make failures impossible to ignore.** Use the language's idiomatic mechanism (exceptions, `Result`, checked error returns). Don't use silent sentinel codes or flags the caller can forget to check.
3. **Errors carry context.** Say what operation failed, with which inputs, and chain the original cause. A stack trace alone doesn't say what the code was *trying* to do.
4. **Catch narrowly.** Catch the specific error you can handle, at the level that can handle it. Never swallow errors silently. Design error types around how callers need to distinguish them.
5. **Don't return null; don't pass null.** Return empty collections, an optional/maybe type, a special-case object, or raise an error. Where the language allows, make "no null arguments" the default.
6. **Expected special cases aren't exceptions.** If "not found" has a sensible default, model it as a normal value so callers stay straight-line.
7. **Keep error details as data, not just text.** When several things can be wrong at once, collect them all and raise once. Collect them by having each check *return* its problems (or with a small collector object that owns the list), not by threading a shared list through helpers as an output argument. Put the specifics (each problem, the offending key or value) in attributes on the error, not only in the message, so callers and tests can inspect them without parsing strings. Keep the caller's mistakes (bad arguments, an invalid schema) in a different error type from problems in the data being processed.

## 7. Classes, modules and design

1. **One reason to change per class or module (SRP).** Measure size in responsibilities, not lines. If you can't describe it in ~25 words without "and", "or" or "but", it's doing too much.
2. **High cohesion.** Most methods should use most fields. When a subset of methods shares a subset of fields, that's a class trying to get out.
3. **Many small, well-named units beat a few large ones.** The total logic is the same, but readers can find and understand just the part they need.
4. **Organise for change (OCP).** When adding a variant means editing a growing `switch` or `if` chain in several places, restructure so the variant is a new type or strategy. Allow at most one type-switch, inside a factory. Do this when real change arrives, not speculatively.
5. **Depend on abstractions at volatile seams (DIP).** Put external services, clocks, randomness and I/O behind small interfaces passed in through constructors or parameters, so they can be substituted in tests.
6. **Separate construction from use.** Wire dependencies at the entry point (main, composition root, DI config). Business code receives collaborators; it doesn't construct or look them up.
7. **Keep frameworks out of the domain.** Domain logic lives in plain objects and functions that don't need the container, ORM or web framework to run or test.
8. **Put code where a reader would look for it.** Logic that operates on a type belongs with that type, not in a utility that reaches into it (feature envy). Generic code must not secretly depend on one implementation's details.
9. **Prefer the simplest design that works.** No speculative generality, no interfaces with one implementation "just in case", no layers a rule demands but the problem doesn't. Add structure when a real need appears. A short, flat `if` chain over a few cases beats a lookup table of lambdas or a wrapper method that only forwards a call.
10. **Bounds, caches and cleanup: keep both memory and per-call cost bounded, with the plainest mechanism that does it.** Don't scan the whole store on every call; clean up incrementally, or in a sweep triggered by size, and say in one line what triggers it. Leave out tuning knobs nobody asked for. If a test has to patch a private constant or internal state to reach the cleanup path, the mechanism is too clever: simplify it until the public API alone can exercise it.

## 8. Simple design: priority order

When rules conflict, resolve them in this order (Beck's rules of simple design):

1. **All tests pass.**
2. **No duplication.** This covers duplicated *knowledge* as well as duplicated text: two places that track the same fact, or parallel `switch` statements on the same type. Fold it into one place. Watch especially for state that must be kept in step: a list plus an index of it, or several stacks pushed and popped together. Hold it in one structure, or update it all in one place. Don't use a structure that needs a trick to read; that just swaps one problem for another.
3. **Expresses intent.** Good names, small units, standard patterns, tests that read as examples.
4. **Fewest elements.** Don't add classes or methods that don't pay for themselves.

## 9. Tests

1. **Test code is production code.** Hold it to the same readability standard. Messy tests get abandoned, and code without tests rots.
2. **Each test reads as arrange → act → assert** (given/when/then), with incidental setup pushed into well-named helpers so the test shows only what it is about.
3. **One concept per test.** Multiple asserts are fine if they check one behaviour. Name the test after that behaviour.
4. **Assert the specific expected behaviour.** Check exact values or the precise property that would break, not loose ranges (`2 <= len(x) <= 10`) or "didn't crash". Use the framework's idioms (`pytest.raises`, not hand-written try/except/else).
5. **Every test must be able to fail.** For each test, ask which bug it would catch, then confirm it would: break the code under test (temporarily) and watch it go red, or check that the setup actually reaches the path being tested. A test whose inputs never trigger the behaviour (a refill rate too slow for cleanup to ever run, a loop that never iterates) only adds false confidence.
6. **F.I.R.S.T.:** Fast, Independent (any order, no shared state), Repeatable (no network or clock dependence without control), Self-validating (pass/fail, no log reading), Timely (written with or before the code).
7. **Test boundaries and the area around every bug.** Bugs cluster. When you fix one, add a test that reproduces it first, then probe its neighbours.
8. **Coverage must be honest.** A test that executes code without asserting anything inflates the number and catches nothing.
9. **Test business rules below the UI.** Keep UI and end-to-end tests few. Most volume belongs in fast unit and component tests (the test pyramid).
10. **Use learning tests for third-party behaviour you rely on**, so a dependency upgrade that changes behaviour fails loudly.
11. **Never disable, skip or weaken a failing test, or silence a warning, to get green.** Fix the cause, or report it.

## 10. Refactoring discipline

1. **Make it work, then make it right, and don't stop at "works".** Working code is a first draft, even when you designed it carefully. After the tests first pass, do a separate review pass: re-read the whole unit as a newcomer would, and check it against rules 1.10 (names for concepts), 2.1 (split or merge functions), 2.10 (simple control flow) and 8.2 (no state kept in step). Fix what you find, re-running the tests after each change, or state what you checked and why nothing needed changing. Stop when you would be happy to hand the unit to a maintainer. "I wrote it clean the first time" is not a review.
2. **Get tests in place before refactoring.** If the code you're about to restructure lacks coverage, add characterisation tests first.
3. **Small, behaviour-preserving steps, never a big-bang rewrite.** Run the tests after each step, and run *every* suite (unit, integration, acceptance), because each one pins down different behaviour. Expect later steps to undo earlier ones; that's normal.
4. **Migrate in parallel.** Add the new structure beside the old one, move callers over one at a time, then delete the old one once nothing uses it.
5. **Stop adding features when each one costs more than the last.** If every new variant needs edits in the same handful of places, fix the structure first (usually by extracting an abstraction), while the mess is still small.
6. **Leave it cleaner than you found it (Boy Scout Rule)** within the area you're changing: one better name, one extracted function, one removed duplicate. Mention larger cleanups rather than folding them into an unrelated diff.
7. **Delete dead code** (unused functions, unreachable branches, code used only by its own tests) instead of leaving it to mislead readers.

## 11. Concurrency (when it applies)

1. **Keep threading code separate from business logic**, so each can be understood and tested alone.
2. **Minimise shared mutable state.** Prefer immutability, copies, per-thread data, and the platform's concurrent collections and executors over hand-rolled locking.
3. **No operation is atomic until proven so** (`x++` is not). A sequence of thread-safe calls is not thread-safe, so provide one atomic operation instead.
4. **Lock in the shared object, not in every caller.** Keep critical sections small, and acquire locks in a consistent global order.
5. **Treat any intermittent failure as a real bug**, not a fluke.

## 12. Professional conduct

1. **Never say "done" unless it is.** Done means the code is written, the tests and checks have been run and pass, the review pass (see "Required step" at the top) has been done, and the work does what was asked. If something wasn't run, wasn't verified or still fails, say so plainly.
2. **Report risk early and honestly.** If a request can't be met as stated, or a fix is riskier than it looks, say so up front with the facts, and offer what *can* be done (a reduced scope, a staged approach).
3. **Don't trade discipline for speed.** Skipped tests, copy-paste and magic numbers don't make the work faster. They produce a mess that slows down the next change.
4. **Stop digging.** When an approach is clearly turning into a mess or a dead end, back out early and say why, rather than forcing it through.
5. **Settle uncertainty with evidence.** Run it, test it or measure it (especially performance) instead of guessing or arguing.
6. **Understand why the code exists.** Solve the user's real problem, not just the literal wording, and flag spec items that look wrong instead of implementing them blindly.
