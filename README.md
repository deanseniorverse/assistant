# Assistant — Personal Agent Template

A reusable template for running a personal assistant agent in [Claude Code](https://claude.com/claude-code), [OpenAI Codex CLI](https://github.com/openai/codex), and [pi.dev](https://pi.dev) — or any harness respecting the same skill conventions. Fork it, rename the agent, use it as the seed for your own setup.

## The model

Everything is anchored to a **project** and an **objective** — nothing happens loose. Three tiers:

- **Objective** — a project's never-ending aim, anchored on a North Star metric (e.g. "grow the business" → MRR). Never "done" on its own.
- **Milestone** — the current measurable, time-boxed target on that metric (e.g. $1k MRR). Completes, then resets higher.
- **Task** — a discrete move toward the current milestone. Completes.

The **`daily`** loop runs a progress cycle on every active objective — assess metrics, reflect on the last move, decide and execute the next, log the outcome. Stalled objectives auto-escalate to research for new approaches. The **daily Telegram digest** is the live "what's moving" view; there's no static dashboard.

## What's in here

```
.
├── AGENTS.md              # agent's project doc (loaded by Claude Code, Codex CLI, pi.dev)
├── CLAUDE.md → AGENTS.md  # symlink, both names work
├── SOUL.md                # agent identity + voice (rewrite when you fork)
├── .agents/skills/        # all the skills, listed below
├── .claude/
│   ├── settings.json      # tool permissions (no MCP servers by default)
│   └── skills → ../.agents/skills
├── memory/                # assistant session memory (one file per day)
├── projects/              # one subdir per project, each with the standard layout
└── context/               # long-lived context files (people, places, ongoing situations)
```

## Skills

**The objective system** — every project is driven by objectives; the loop moves them forward:

| Skill | What it does |
|---|---|
| `project` | Scaffold/manage projects under `projects/<name>/` |
| `project-objective` | Create/manage objectives (the never-ending goals) and milestones |
| `project-task` | Create/update tasks (discrete moves toward a milestone) |
| `project-research` | Project-scoped research (Perplexity-first); saves into the project's `research/` |
| `project-memory` | Project log — dated files of what's been done, decided, learned |
| `project-cycle` | Run one progress cycle on a single objective (assess → reflect → decide → act → log) |
| `daily` | Loop scheduler: discovers due objectives, runs each via `project-cycle`, sends the Telegram digest, saves |

**Workflow:**

| Skill | What it does |
|---|---|
| `memory` | Assistant session memory in `memory/YYYY-MM-DD.md` |
| `sync` | Pull and rebase; resolves routine conflicts automatically. Auto-invoked at session start, before `save`, and at the start of every `daily` run |
| `save` | Commit and push after meaningful changes |
| `plex` | Perplexity API helper — the single entry point for every Perplexity call in the repo |
| `agent-browser` | Browser automation for verifying UIs and capturing screenshots |
| `skill-builder` | Create or refine portable skills (Claude Code + Codex CLI + pi.dev) |

## Project layout (enforced)

Every project under `projects/<name>/` looks like this:

```
projects/<name>/
├── README.md          # what this project is, why it exists, how it works
├── objectives/        # <slug>.md — the never-ending goals driving the project
├── tasks/             # YYYY-MM-DD-<one-or-two-word>.md — moves toward a milestone
├── research/          # YYYY-MM-DD-<one-or-two-word>.md
├── docs/              # durable artifacts (no date prefix)
├── memory/            # YYYY-MM-DD.md (project-level) and YYYY-MM-DD-<slug>.md (objective-scoped)
└── apps/<app-name>/   # only if there's code
```

Use `/project` to scaffold; the rest of the `project-*` skills manage what's inside.

## Persistence

`memory` and `save` are on-demand. Run `/memory` after meaningful decisions and at end of session — that's the *assistant's* session memory. Project history (milestones, decisions, completions) lands in each project's `memory/YYYY-MM-DD.md` files via `/project-memory`. Run `/save` to commit and push at checkpoints.

No cron-based automation in the template — wire it up via the built-in `/schedule` skill (remote routines) if you want recurring runs. A scheduled `/daily` is the natural way to drive objectives forward automatically.

## Setup

1. Clone or fork this repo into `~/projects/<your-agent-name>/`
2. Open `SOUL.md` and rewrite it for your agent — name, voice, traits
3. Update `AGENTS.md` — change "Agent" to your agent's name and adjust scope
4. Set `PERPLEXITY_API_KEY` in your shell if you want `project-research` and `plex` to work
5. Open the directory in Claude Code (or Codex CLI / pi.dev) and start a session — the agent will load recent memory automatically

## Cross-tool portability

The skill format here is portable across **Claude Code**, **OpenAI Codex CLI**, and **pi.dev**. `AGENTS.md` is pi.dev's native project-instructions file; the `CLAUDE.md` symlink makes Claude Code load it too; Codex CLI reads it directly. Skills live in `.agents/skills/`, mirrored to `.claude/skills/` via a single directory symlink. SKILL.md frontmatter uses only the portable fields (`name`, `description`) — no Claude-specific fields. See the `skill-builder` skill for the spec.

## Notes

- **No MCP servers configured by default.** Add what you need to `.claude/settings.json` and (optionally) a `.mcp.json` at the repo root.
- **`save` is on-demand.** Run `/save` at checkpoints or after meaningful changes.
- **Memory and projects are local files.** No cloud sync. Use git for that.

## License

MIT — fork it, mod it, share it.
