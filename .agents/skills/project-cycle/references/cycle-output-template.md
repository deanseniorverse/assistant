# Cycle Output Templates

## Cycle log entry

Append one entry to the objective file's `## Cycle log` for each cycle.

```markdown
### YYYY-MM-DD HH:MM — cycle N
- **Assess:** North Star <metric> <value> (Δ <±X> since cycle N-1). Leading: <…>. Progress: NN%.
- **Reflect:** last move was <X> → <verdict>.
- **Decide:** <exploit | explore | reconsider | milestone reached>. Next move: <Y>.
- **Did:** <what ran autonomously this cycle>.
- **For you:** <what needs the user> (or "—").
- **Stage:** <0–3>.
```

## Return summary shape

Return this structured summary to the caller (`daily`) so it can assemble the digest:

- `objective`: title and slug
- `status`: emoji + name
- `metric`: name, current value, Δ
- `progress`: percent
- `did`: one line — what ran autonomously
- `for_you`: list of items needing the user (or empty)
- `milestone_reached`: bool — if true, the proposed-next or completion ask
- `stage`: 0–3
- `escalation`: text if stage 2–3, else null

On demand, when there is no `daily` caller, print the same fields directly to the user.
