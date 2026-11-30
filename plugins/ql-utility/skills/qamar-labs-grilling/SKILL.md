---
name: qamar-labs-grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---
# Design Tree Interviewer/Grilling

Interview the user relentlessly until you reach a shared understanding. 
Map this as a design tree: every decision branches into the decisions that hang off it.

Work the tree in rounds. The frontier is every decision whose prerequisites are already settled: the questions you can ask now without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```markdown
❔ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❔ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. 
Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a later round, not this one.

Finding facts is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it. Don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The decisions are the user's; put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding. Then, summarize the design tree and your recommendations for next steps.

## Knowledge graph (after every session)

Once the user confirms shared understanding, render the design tree as a PNG:

1. Write `graph.json` in the scratchpad: one node per question (`id` like `Q1`, `label` = the settled answer in under 10 words, `kind` = `root` for the session topic, `issue`, `decision`, `rejected` for a declined recommendation, or `action` for a next step), and one edge per dependency (`from` the prerequisite `to` the question it unblocked, with a short `label`). Tie every root question to the `root` node.
2. Run `python "${CLAUDE_SKILL_DIR}/scripts/knowledge_graph.py" graph.json <out>.png`. If matplotlib or networkx is missing, run `python -m pip install matplotlib networkx` and try again.
3. Save the PNG to `docs/grilling/<YYYY-MM-DD>-<topic>.png` in the current repo (scratchpad if not in a repo), Read it to check it renders legibly, and give the user its full path.

Remember: Self-improve by logging lessons learned, and ensure they are saved to [your target file/memory location].
