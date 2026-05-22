# Daily Run — Output Template

The message the `daily` loop sends to the user at the end of a run. Delivered by the **hermes agent** via **Telegram**, so it must render cleanly in Telegram and read well on a phone. This file is the source of truth — adjust it here when the format should change.

## Delivery constraints

- **Telegram-friendly Markdown.** Use `*bold*` and `_italic_` only. **No `#` headers** — Telegram renders them as literal `#`. Sections are emoji + a bold line.
- **One message, short.** A phone glance, not a report. Telegram caps at 4096 chars; aim for far less. One line per objective unless it needs a decision.
- **Lead with what the user must act on.** The `🔵 Needs you` block comes first. If there's nothing to act on, the tldr line says so.
- **Omit empty sections entirely.** Never send "Stalled: none."
- **Voice** — fill the prose in the agent's own voice (`SOUL.md`); the structure below stays fixed.
- The hermes agent handles the actual send and any Telegram character escaping — write the body naturally.

## Template

```
🌅 *Daily — <Weekday Mon DD>*
<one-line tldr — e.g. "3 objectives moved, 1 needs you, 1 stalled.">

🔵 *Needs you*
• <objective>: <the decision or action — with the prepared thing noted as ready>
• <objective>: <…>

🎯 *Milestone hit*
• <objective>: reached <milestone> 🎉

📈 *Moved*
<status emoji> *<objective>* — <metric> <value> (<Δ>) · milestone <NN%>
   <one line: what the cycle did>
<status emoji> *<objective>* — <metric> <value> (<Δ>) · milestone <NN%>
   <one line: what the cycle did>

🔴 *Stalled*
• <objective> — stage <N>: <what was escalated>

😴 _Skipped: <slug> (<reason>), <slug> (<reason>)_
```

## Section rules

| Section | Shown when | Order |
|---|---|---|
| Header + tldr | always | 1 |
| 🔵 Needs you | there are `For you` items or decisions (incl. confirming a next milestone) | 2 |
| 🎯 Milestone hit | a milestone was reached this run | 3 |
| 📈 Moved | ≥1 objective ran a cycle | 4 |
| 🔴 Stalled | ≥1 objective at stall stage 2–3 | 5 |
| 😴 Skipped | items were skipped; always last, italic, one line | 6 |

- Status emoji for each objective comes from its `Status` field: 🟢 on-track · 🟡 watch · 🔴 stalled.
- A reached milestone goes in `🎯 Milestone hit` (celebration); the *confirm the next milestone* ask goes in `🔵 Needs you` — actions live in one place.
- If nothing was due at all, send a single line instead of the full template:
  `🌅 Daily — <date>: nothing due. Next up: <soonest objective> (<when>).`

## Filled example

```
🌅 *Daily — Fri May 22*
2 objectives moved, 1 needs you, 1 stalled.

🔵 *Needs you*
• Reach $1k MRR: 12 cold-outreach emails drafted and ready — send when you can.
• Half-marathon: confirm the next milestone — 20 km/week, up from 15?

🎯 *Milestone hit*
• Half-marathon: reached 15 km/week 🎉

📈 *Moved*
🟢 *Reach $1k MRR* — MRR $340 (+$0) · milestone 34%
   Researched 3 competitor pricing pages, drafted a sharper v2 outreach email.
🟢 *Ship the blog* — posts/mo 3 (+1) · milestone 60%
   Outlined the next two posts; first draft underway.

🔴 *Stalled*
• Grow the newsletter — stage 2: sign-ups flat 3 cycles, researching new referral channels.

😴 _Skipped: sleep-quality (weekly, ran 2d ago)_
```

## Adjusting this template

The `daily` skill's Step 6 builds the run summary and **must follow this layout** when sending to the user. To change what the user receives, edit this file — keep the delivery constraints intact so it stays Telegram-safe.
