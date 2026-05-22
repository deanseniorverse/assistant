# Task File Template

Use this template for `projects/<project>/tasks/YYYY-MM-DD-<concise-name>.md`.

```markdown
# <Task Title>

**Status:** active
**Project:** <project-name>
**Objective:** <objective-slug>
**Milestone:** <current milestone target, short>
**Created:** YYYY-MM-DD
**Last touched:** YYYY-MM-DD

## Goal
What success looks like — 1–3 sentences. Say how it moves the objective.

## Steps
- [ ] step 1
- [ ] step 2
- [x] step 3 (done)

## Notes
Context, decisions, links, blockers.
```

- **Objective** — the slug of the objective in `projects/<project>/objectives/`. Use `project-level` only for genuine project-wide chores that serve no single objective; these should be rare.
- **Milestone** — the objective's current milestone target, so the task's relevance is obvious. Omit for `project-level` tasks.
