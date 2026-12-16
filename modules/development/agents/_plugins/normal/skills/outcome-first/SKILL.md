---
name: outcome-first
description: Build a tool by starting from the results it should produce. Phases - use cases, target, criteria, build, critique, promote to checks - with independent subagents for research, critique and cold testing.
disable-model-invocation: true
argument-hint: "[what to build, or the phase to resume]"
---

# Outcome first

For building something whose output is judged by a person (a generator, a
renderer, a CLI an agent drives, a report format). The results are decided
before the tool, and the tool is then iterated until it produces them.

Say which phase you are in at the start of each turn. Do not move to the next
phase until its exit condition holds. The user moves the gate between phases
1 to 3 and phase 4: do not build until they say so.

## Phases

1. **Use cases.** Collect three to six real ones, from the user's actual work
   (tickets, repos, screens), each chosen to stress something different.
   Exit: the user has confirmed the list.

2. **Target.** For at least two use cases, produce what the finished output
   should be, by hand, before the tool exists: the input the tool would take,
   and the ideal output (a hand-made mock, or references the user supplies).
   Ask the user for references if they have a taste in mind and gave none.
   Exit: there is something to look at that the tool must reproduce.

3. **Criteria.** Spawn `normal:criteria-researcher` with the kind of artifact,
   the symptoms to avoid, and a path in the repo (for example
   `design-criteria.md`). Read what it wrote; flag its own thresholds to the
   user. Exit: the criteria file exists.

4. **Build.** The smallest version that can produce the use cases. Validation
   and checks print as text, so most fixes need no one to look at an output.

5. **Critique.** Before the user sees any output: one `normal:critic` per
   artifact, in parallel, each given the artifact, its intent and the criteria
   file, and never your own opinion of it. If an agent is meant to use the
   tool, also run one `normal:cold-user` on a use case it has not seen.
   Where critics contradict each other or the user's stated goals, do not
   arbitrate silently: state the trade-off and your pick.

6. **Promote.** Any finding a script could have detected becomes an automated
   check in the tool. Any finding about one case goes into that case's notes.
   Then fix, re-render, and return to 5 until the critics' top findings are
   scene-level only.

## Every iteration

- Keep one review surface: a single sheet or folder, fully regenerated each
  time. Remove stale outputs before pointing the user at it.
- Keep the cases as tests: each case's accepted output is stored beside it,
  and a changed output is reviewed against that case's notes before being
  accepted.
- Deferred ideas go to `backlog.md` in the repo, not into the build.
- Report cost when asked: how many subagents ran and roughly what they used.

## What this is not

Not for a bug fix, a refactor or anything with an existing spec and tests.
Three research agents and three critics are a poor trade for a change whose
correctness a test already decides.
