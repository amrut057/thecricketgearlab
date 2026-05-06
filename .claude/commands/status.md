---
name: status
description: Shows current queue status, recent activity, and site performance at a glance.
---

# Status Check

Show a quick dashboard of the current state of the cricket affiliate site.

## Report These Items

**Queue Status:**
Read `state/queue.json` and count items in each stage:
- Research queue: X items pending
- Content queue: X pending, X draft_ready
- Publish queue: X ready to publish
- Social queue: X ready to promote

**Recent Activity:**
Read `state/log.json` — show the last 5 completed tasks.

**Published Content:**
Count files in `content/published/` — show total articles live.

**Revenue (if available):**
Read `state/revenue.json` — show last week's commissions and running total.

**Next Action:**
Based on the queue state, recommend what to run next.
