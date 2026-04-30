---
name: skill-builder
description: Create, verify, or improve skills that work across Claude Code and OpenAI Codex CLI. Use when building a new skill, auditing an existing skill for spec compliance, or suggesting improvements.
---

# Skill Builder

Create, verify, or improve skills following the agentskills.io spec with cross-tool compatibility for Claude Code and Codex CLI.

## Modes

1. **Create** — build a new skill from a description or requirements
2. **Verify** — audit an existing skill for spec compliance and cross-tool issues
3. **Improve** — suggest and apply improvements to an existing skill

## Spec Rules (agentskills.io/specification)

### Directory Structure

```
.agents/skills/<skill-name>/
├── SKILL.md          # Required — frontmatter + instructions
├── references/       # Optional — documentation, examples
├── scripts/          # Optional — executable code
└── assets/           # Optional — templates, resources
```

### Frontmatter (Required)

```yaml
---
name: skill-name
description: What this skill does and when to use it. Include trigger keywords.
---
```

**`name` rules:**
- 1-64 characters
- Lowercase `a-z`, numbers `0-9`, hyphens `-` only
- No starting, ending, or consecutive hyphens
- Must match the parent directory name exactly

**`description` rules:**
- 1-1024 characters
- Describe what the skill does AND when to use it
- Include trigger keywords so agents know when to load it
- This is the discovery text — agents read ~100 tokens to decide if they should load the full skill

### Optional Frontmatter

| Field | Use |
|-------|-----|
| `license` | License name or reference |
| `compatibility` | Environment requirements (max 500 chars) |
| `metadata` | Key-value pairs (author, version, etc.) |
| `allowed-tools` | Space-delimited pre-approved tools |

### Body

- Markdown — no format restrictions
- Keep concise and actionable
- Use step-by-step instructions, examples, edge cases
- For long content, put details in `references/` files and reference them from SKILL.md
- Co-located files: Claude Code needs explicit references in SKILL.md; Codex CLI auto-reads them. Always reference explicitly for cross-tool safety.

## Cross-Tool Compatibility

### Canonical location: `.agents/skills/`

Codex CLI reads `.agents/skills/` natively. Claude Code reads `.claude/skills/`. One directory-level symlink covers all skills:

```
.agents/skills/                    ← real directory (Codex reads this)
.claude/skills                     ← symlink to ../.agents/skills (Claude reads this)
```

All new skills go in `.agents/skills/<name>/`. Both tools see them automatically.

### Safe frontmatter

Only `name` and `description` are guaranteed cross-tool. Claude-specific fields (`allowed-tools`, `paths`, `disable-model-invocation`, `user-invocable`, `shell`) are ignored by Codex but won't break it. Use them when needed but don't depend on them for core functionality.

### Reference files

Always reference co-located files explicitly in SKILL.md body. This works for both tools (Codex auto-reads anyway, Claude needs the reference).

## When Creating a Skill

1. Determine the skill name (kebab-case, matches directory)
2. Write a clear description with trigger keywords
3. Write concise instructions in the SKILL.md body
4. If the skill needs reference content, create `references/` with supporting files and reference them from SKILL.md
5. Create the directory at `.agents/skills/<name>/`
6. The `.claude/skills` symlink already points to `.agents/skills/` — no per-skill symlink needed

## When Verifying a Skill

Check each item:

- [ ] SKILL.md exists in the skill directory
- [ ] Frontmatter has `name` and `description`
- [ ] `name` matches directory name exactly
- [ ] `name` is lowercase, a-z/0-9/hyphens only, 1-64 chars, no leading/trailing/consecutive hyphens
- [ ] `description` is 1-1024 chars, describes what AND when
- [ ] Description includes trigger keywords for agent discovery
- [ ] Body is concise with clear instructions
- [ ] Co-located files are referenced explicitly in the body
- [ ] `.claude/skills` symlink points to `../.agents/skills` (directory-level, one-time setup)
- [ ] No tool-specific frontmatter relied on for core functionality

## When Improving a Skill

Look for:

- **Vague description** — add trigger keywords, clarify when to use
- **Too long** — move details to `references/`, keep SKILL.md focused
- **Missing cross-tool setup** — add symlink, reference co-located files explicitly
- **Hardcoded paths** — use relative references to co-located files
- **Missing examples** — add input/output examples or edge cases
- **Unused frontmatter** — remove fields that aren't serving a purpose
