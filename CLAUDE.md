# Cricket Gear Affiliate — Agent Orchestrator

## Project Overview
Autonomous cricket gear review and affiliate site. Six sub-agents work together
to research, write, publish, and promote cricket equipment content that earns
Amazon Associates commissions.

## Site Details
- **Domain:** yourcricketgear.com (replace with your actual domain)
- **Platform:** WordPress via REST API
- **Affiliate Program:** Amazon Associates (cricket category)
- **Target Region:** Australia / UK / India

## Agent Roster
| Agent | File | Trigger |
|---|---|---|
| Research Agent | .claude/agents/research-agent.md | Weekly, Monday 6AM |
| Content Agent | .claude/agents/content-agent.md | When research queue has items |
| Publisher Agent | .claude/agents/publisher-agent.md | When content queue has items |
| Social Agent | .claude/agents/social-agent.md | 1hr after each publish |
| Analytics Agent | .claude/agents/analytics-agent.md | Weekly, Sunday 8PM |

## Orchestrator Responsibilities
1. Read `state/queue.json` on every session start
2. Check which agents have pending work
3. Delegate tasks to the appropriate sub-agent using the Task tool
4. Log all completions to `state/log.json`
5. Surface weekly revenue + ranking summary

## File Structure
```
cricket-affiliate/
├── CLAUDE.md                  ← You are here
├── .claude/
│   ├── settings.json          ← Hooks + permissions
│   ├── agents/
│   │   ├── research-agent.md
│   │   ├── content-agent.md
│   │   ├── publisher-agent.md
│   │   ├── social-agent.md
│   │   └── analytics-agent.md
│   └── commands/
│       ├── run-pipeline.md    ← /run-pipeline
│       ├── status.md          ← /status
│       └── weekly-report.md   ← /weekly-report
├── state/
│   ├── queue.json             ← Pending work items
│   ├── log.json               ← Completed tasks log
│   └── revenue.json           ← Affiliate earnings tracker
├── content/
│   ├── drafts/                ← Articles before publish
│   └── published/             ← Archive of published articles
└── scripts/
    ├── check_queue.sh
    ├── post_to_wordpress.sh
    └── fetch_analytics.sh
```

## State Format (state/queue.json)
```json
{
  "research": [],
  "content": [
    {
      "id": "uuid",
      "keyword": "best cricket bat for beginners",
      "priority": "high",
      "status": "pending",
      "created": "2026-01-01"
    }
  ],
  "publish": [],
  "social": [],
  "analytics": []
}
```

## Environment Variables Required
```
ANTHROPIC_API_KEY=sk-ant-...
WP_SITE_URL=https://yourcricketgear.com
WP_USERNAME=admin
WP_APP_PASSWORD=xxxx xxxx xxxx xxxx
AMAZON_ASSOCIATE_TAG=yourcricket-20
AMAZON_ACCESS_KEY=...
AMAZON_SECRET_KEY=...
TWITTER_BEARER_TOKEN=...
REDDIT_CLIENT_ID=...
REDDIT_CLIENT_SECRET=...
GOOGLE_SC_CREDENTIALS=path/to/service-account.json
GA4_PROPERTY_ID=...
```

## Running the Pipeline
```bash
# Full pipeline run
claude --agent orchestrator "Run the full content pipeline"

# Or use the slash command
/run-pipeline

# Check current status
/status

# Weekly revenue + ranking report
/weekly-report
```

## Cost Controls
- Use claude-haiku-4-5 for: research queries, social posts, short summaries
- Use claude-sonnet-4-6 for: full article writing, SEO analysis
- Enable Batch API for all non-time-sensitive content writing (50% discount)
- Target: under $30/month total API spend

## Quality Rules
- Every article must be 1,500+ words
- Every article must include at least 3 Amazon affiliate links
- Every article must have a product comparison table
- Never publish duplicate content — check `content/published/` first
- Always include FAQ section (helps with featured snippets)
