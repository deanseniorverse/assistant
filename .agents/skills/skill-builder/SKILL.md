---
name: skill-builder
description: |-
  Create, verify, or improve skills that work across Claude Code, OpenAI Codex CLI, and pi.dev. Use when building a new skill, auditing an existing one for portability, or suggesting improvements.
---

# Skill Builder

Create, verify, or improve skills that stay **portable across Claude Code, OpenAI Codex CLI, and pi.dev**. Anything platform-specific that one of those tools doesn't recognize is out — the SKILL.md format is the lowest common denominator.

## Modes

1. **Create** — build a new skill from a description or requirements.
2. **Verify** — audit an existing skill for portability and spec compliance.
3. **Improve** — suggest and apply improvements to an existing skill.

## Spec

### Directory Structure

```
.agents/skills/<skill-name>/
├── SKILL.md          # Required — frontmatter + instructions
├── references/       # Optional — Markdown docs, examples, expected-output templates
├── scripts/          # Optional — executable code
└── assets/           # Optional — static resources used by the skill
```

### Frontmatter — required (portable)

```yaml
---
name: skill-name
description: |-
  What this skill does and when to use it. Include trigger keywords.
---
```

These are the only fields **guaranteed to work in all three tools**. Anything beyond this risks breaking portability.

**`name` rules:**
- 1–64 characters
- Lowercase `a-z`, digits `0-9`, hyphens `-` only
- No leading, trailing, or consecutive hyphens
- Must match the parent directory name exactly

**`description` rules:**
- Use a YAML block scalar: `description: |-` followed by an indented description line or lines
- 1–1024 characters
- Describe what the skill does **and** when to use it
- Include trigger keywords so the agent knows when to load it
- Avoid plain inline scalars like `description: ...`, especially when the text contains `: ` such as `Triggers:`
- This is the discovery text — the agent reads ~100 tokens to decide whether to load the full body

### Frontmatter — optional & portable

Generic metadata fields accepted across tools. Use when actually useful — don't add for ceremony.

| Field | Use |
|---|---|
| `license` | License name or reference |
| `compatibility` | Environment requirements (max 500 chars) |
| `metadata` | Key-value pairs (author, version, etc.) |

### Frontmatter — Claude-only, do NOT use

These work in Claude Code but **pi.dev (and others) don't recognize them**. They don't belong in skills in this repo:

- **`allowed-tools`** — Claude-only tool scoping. A skill without it works in Claude Code, just with default tool permissions. If you genuinely need to scope tools, put it in `.claude/settings.json` rather than the SKILL.md.
- **`user-invocable`** — Claude-specific routing flag. Skills are invocable by default; this field is redundant.
- **`disable-model-invocation`** — Claude-runtime distinction between model vs. tool calls.
- **`model`** — uses Claude-specific model IDs.
- **`paths`**, **`shell`** — Claude-specific.

Keep `SKILL.md` itself portable. Anything Claude-only belongs in `.claude/settings.json` or in skill body prose (e.g. "in Claude Code, this skill expects X").

### Body

- Markdown, no format restrictions.
- Concise and actionable.
- Step-by-step instructions, examples, edge cases.
- For long content, put detail in Markdown files under `references/` and link to them from SKILL.md.
- Co-located files: Claude Code and pi.dev need explicit references in SKILL.md; Codex CLI auto-reads them. **Always reference explicitly** for cross-tool safety.
- If the skill creates or maintains files with an expected structure, put the template/outcome contract in a Markdown reference file under `references/` and link to it from SKILL.md. The skill body should point agents to that reference instead of embedding a large template inline.

## Cross-tool layout

### Canonical location: `.agents/skills/`

Codex CLI reads `.agents/skills/` natively. Claude Code reads `.claude/skills/`. One directory-level symlink covers everything:

```
.agents/skills/                       ← real directory (Codex reads this)
.claude/skills    →  ../.agents/skills   (Claude reads this)
```

All new skills go in `.agents/skills/<name>/`. Both tools see them automatically. For pi.dev, follow that tool's own skill-loading conventions for the repo — the SKILL.md format above stays identical.

### Project instructions: `AGENTS.md`

`AGENTS.md` at the repo root is **pi.dev's native** project-instructions file and is also loaded by Codex CLI. The `CLAUDE.md` symlink makes Claude Code load it too. **One source of truth across all three tools.**

## When Creating a Skill

1. Pick the name (kebab-case, matches directory).
2. Write a clear block-scalar `description: |-` with trigger keywords.
3. Write concise instructions in the SKILL.md body.
4. If detail is needed, add Markdown files under `references/` and reference them explicitly in the body.
5. If the skill creates or maintains a file format, add a Markdown template under `references/` that shows the expected final outcome for that file.
6. Create the directory at `.agents/skills/<name>/`.
7. The `.claude/skills` symlink already points to `.agents/skills/` — no per-skill symlink needed.
8. **Do not add Claude-only frontmatter** — keep the skill portable.

## When Verifying a Skill

- [ ] `SKILL.md` exists in the skill directory.
- [ ] Frontmatter has `name` and `description` — and only portable fields beyond those.
- [ ] **No Claude-only frontmatter** (`allowed-tools`, `user-invocable`, `disable-model-invocation`, `model`, `paths`, `shell`).
- [ ] `name` matches the directory name exactly.
- [ ] `name` is lowercase `a-z`/`0-9`/hyphens, 1–64 chars, no leading/trailing/consecutive hyphens.
- [ ] `description` uses `description: |-`, is 1–1024 chars, describes what AND when, with trigger keywords.
- [ ] Body is concise with clear instructions.
- [ ] Any created/maintained file template is captured as a Markdown file under `references/` and linked from SKILL.md.
- [ ] Co-located files are referenced explicitly in the body.
- [ ] `.claude/skills` symlinks to `../.agents/skills` (one-time, repo-wide).

## When Improving a Skill

Look for:

- **Claude-only frontmatter** → strip it. It breaks pi.dev portability and the skill works without it.
- **Vague description** → add trigger keywords, clarify when to use.
- **Too long** → move detail to `references/`, keep SKILL.md focused.
- **Missing expected-output template** → add a Markdown file under `references/` that shows the final structure the skill should create or maintain, then link it from SKILL.md.
- **Missing cross-tool setup** → add the directory-level symlink, reference co-located files explicitly.
- **Hardcoded paths** → use relative references to co-located files.
- **Missing examples** → add input/output examples or edge cases.
