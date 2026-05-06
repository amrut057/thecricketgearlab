---
name: run-pipeline
description: Runs the full content pipeline — research, write, publish, and promote in sequence.
---

# Run Full Pipeline

Run the complete cricket affiliate content pipeline end to end.

## Steps

1. **Check queue status** — read `state/queue.json` and report what's pending
   in each stage.

2. **Run Research Agent** (if research queue is empty or has fewer than 5 items):
   Use the Task tool to invoke the research-agent. Wait for completion.

3. **Run Content Agent** (if content queue has pending items):
   Use the Task tool to invoke the content-agent. 
   Process up to 2 articles per run to manage API costs.

4. **Run Publisher Agent** (if publish queue has draft_ready items):
   Use the Task tool to invoke the publisher-agent.

5. **Run Social Agent** (if social queue has published items):
   Use the Task tool to invoke the social-agent.

6. **Run Analytics Agent** (if today is Sunday):
   Use the Task tool to invoke the analytics-agent.

7. **Report summary** — print a table showing:
   - How many items were processed in each stage
   - Any errors encountered
   - Total API cost estimate for this run
   - Next recommended action

## Cost Target
A full pipeline run should cost under $2.00 in API fees.
If estimated cost exceeds $3.00, pause and ask for confirmation before proceeding.
