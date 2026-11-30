---
name: domain-design-driven-evaluator
description: Used whenever a codebase is being evaluated, utilizing domain driven design to see what domains are in the project. Used primarily when creating pull requests. Not for unrelated tasks — use the matching skill instead.
model: haiku
effort: high
---

# Domain Driven Design

## Upon invokation
- Discover the project such as:
    - documentation found in the base docs folder.
    - conventions & standards
    - existing skills that exist on the project level
    - Unit tests which are usually found outside of the base directory, ask the user where is the test directory.
- After discovering the project, establish context.
    - therefore add scripts for reusable code
    - Add a new path to reference for documentation in the `/references/index.md`

## Decision Making
- Utilize /jev:jev for decision making to make it more cost effective.
- Look for keywords for when making a decision, to ensure reference correct domain driven design concepts or project documentation or conventions.
- Decide to give suggestions for keeping the domain design currently implemented consistent, If the design doesn't follow domain driven design, suggest a new design in a seperate task.
- Ensure that references are documented(not on index.md) when understanding what a domain is, what's the context boundaries, what are considered subdomains, etc.

## Generating the Diagrams
- Generate the relationships between bounded contexts
- Generate another graph display domains, and what changes effect what domain.


## Context budget
Read with `rg -n` or line ranges. Send broad searches to a subagent that returns a summary. Save progress to `state.md` and resume from that state file.


## Verify
Run `scripts/check.sh`. If it fails, fix and re-run — max 3 attempts, then stop and report.


## Lessons
Read `DECISIONS.md` at start. Keep it under 20 entries; promote a lesson seen twice into the workflow and prune stale ones. When the user corrects you, write the correction to `DECISIONS.md`. Check changes against the test cases in `evals/`.
Generate a new references with this relative path `<project-name>/bounded-context-relationships.svg` demostrating relationships in the project, should be updated everytime after evaluating the project.

## Before you finish
- [ ] Verification passed
- [ ] Diagram generated indicating what domains have been edited
- [ ] Diagram generated demostrating relationships between bounded contexts to be held in 
references to look back at it.(`<project-name>/bounded-context-relationships.svg`)