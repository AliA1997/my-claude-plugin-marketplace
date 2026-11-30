---
name: ddd-implement-loop
description: Use when implementating code in a project that utilizes Domain Driven Design, or the prompt explicitly states to implement domain driven design. Not for unrelated tasks — use the matching skill instead.
disable-model-invocation: true
---

# Domain Driven Design Implementation Loop

## Upon invokation
- If claude is not set to a project directory, indicated by an existance of a package.json file in the same path. Prompt the user what project would they like to implement these changes on.
- This skill's purpose is meant of steering the agent to implement it's required tasks correctly.
- Output to the user the steps in the loop, then instantiate subagents for each part of the loop, excluding the verification step(For this skill).


## Steps in the Loop
1. Skip this step, if the prompt explicitly states what needs to be done, if still vague or unsure, utilize the `/ql-utility:qamar-labs-grilling` skill to get more context from user.
2. Domain Driven Design Evaluator before implementing code, discover what parts of the codebase needs to change, and prompt the user what DOMAIN's need to change. If multiple, don't provide feedback. -> Utilize the `/ql-utility:domain-design-driven-evaluator` skill.
3. Implement the code based on what needs to be updated. Prompt the user before starting this step frontend or backend, unless specified in the prompt or discovery. 
    - For web development implementation of code in react & node.js, utilize the `/ql-utility:implement-code` skill.
    - For server side development implementation of code in c#, or go. utilize the `/implement-backend-code` skill if it is installed; otherwise implement directly, following the same steps as `/ql-utility:implement-code`.
4. Domain Driven Design evaluator to check what domain's have been edited. 
5. Verify it satisfies the user prompt


## Context budget
Read with `rg -n` or line ranges. Send broad searches to a subagent that returns a summary. Save progress to `check_state.md` and resume from that state file.


## Verify
Run `scripts/check.sh`. If it fails, fix and re-run — max 3 attempts, then stop and report.
- Reference previous state with check_state.md, after each successful run. Clear the check_state.md.


## Lessons
Read `DECISIONS.md` at start. Keep it under 20 entries; promote a lesson seen twice into the workflow and prune stale ones. When the user corrects you, write the correction to `DECISIONS.md`. 

## Before you finish
- [ ] Completed all the steps in the loop meaning that no steps are pending, or processing. A step is considered completed if it has a status of completed or cancel.
- [ ] Verification passed, meaning it satified the user prompt, or verified that it couldn't satisfy the user prompt.

## Done
- Before you finish checklist is done.
