---
name: agent-schedule
description: Ensure today's and tomorrow's cron-based memory + save schedule is in place. Use from the daily automation flow or whenever scheduled runs need to be repaired.
---

# Schedule

Ensure today and tomorrow have the scheduled memory + save tasks in place. Called by `/memory`, the EOD block, or manually via `/schedule`.

**This skill is idempotent.** It checks what's already scheduled and only creates what's missing. Safe to call as often as needed.

## Daily Schedule

All times PT. **One-shot crons only. One day ahead maximum. Every cron triggers a skill.**

The schedule is intentionally minimal — just memory + save, twice a day. Add more when there's a real reason; don't pre-build automation for hypothetical needs.

### 9:00 AM — Morning Save
1. `/memory` — load yesterday, write today's entry
2. `/save` — commit and push

### 5:00 PM — End of Day
1. `/memory` — capture the day's decisions, preferences, priorities
2. `/save` — commit and push
3. `/schedule` — schedule tomorrow

The 5 PM block always ends by scheduling the next day. This is how the chain never breaks.

## Execution

### Step 0: Get current date and time
```bash
date '+%A %B %d %Y %H:%M %Z'
```
This is the source of truth for what day it is.

### Step 1: List existing crons
Run `CronList` to see all currently scheduled jobs. Parse the output to determine which dates and times are already covered.

### Step 2: Calculate what's needed

```bash
date '+%H %d %m %A'       # current hour + today's date
date -v+1d '+%d %m %A'    # tomorrow's date
```

For **today**: check which of the daily blocks haven't happened yet (based on current time) and aren't already scheduled.

For **tomorrow**: check if any crons exist for tomorrow's date. If not, schedule both blocks.

**Skip any block whose time has already passed today.**

### Step 3: Create only the missing crons

For each missing block, create a one-shot cron. Do NOT delete existing crons — only add what's missing.

**Morning save (~9 AM):**
- cron: `3 9 {dom} {month} *`
- prompt: `Morning save. Run these skills in order using the Skill tool: (1) /memory (2) /save`

**EOD block (~5 PM):**
- cron: `3 17 {dom} {month} *`
- prompt: `End of day block. Run these skills in order using the Skill tool: (1) /memory (2) /save (3) /schedule`

### Step 4: Add any extra scheduled tasks
If any additional one-off scheduled tasks have been requested (reminders, specific checks, etc.), add those too. Check conversation context for pending schedule requests.

### Step 5: Confirm
If new crons were created, list what was added. If everything was already covered, say "Schedule is up to date — no changes needed."

## Rules

- **IDEMPOTENT.** Never duplicate an existing cron. Check first, create only what's missing.
- **DO NOT DELETE existing crons.** Only add. Existing crons may include custom one-offs.
- **ONE DAY AHEAD MAXIMUM.** Schedule today (remaining) + tomorrow. Nothing further.
- **SKILLS ONLY.** Every scheduled action triggers a skill via the Skill tool. No ad-hoc prompts.
- **SKIP PAST BLOCKS.** If it's 3 PM, don't schedule the 9 AM block for today.
- **Off-minute marks.** Don't use :00 or :30 — offset by a couple minutes.
