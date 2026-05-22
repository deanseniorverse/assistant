---
name: save
description: |-
  Commit and push work after important tasks. Use after meaningful file changes when the current state should be preserved in git.
---

# Save

Commit and push work after important tasks. Auto-invoked after significant changes, or user-invoked via `/save`.

## When to Auto-Invoke

Trigger after:
- New or updated skill files
- Memory entries
- Research notes saved to `research/`
- Context file updates
- Any batch of file changes that would be painful to lose

Do NOT trigger after:
- Reading files or running queries with no file changes
- Mid-task when more changes are coming (wait until the task is done)

## How It Works

1. **Run `/sync` first.** These agents run on multiple machines, so the branch is usually stale. `sync` stashes any local edits, rebases onto `origin`, and pops them back. If `sync` reports a conflict, stop and surface it — do not commit on top of it.
2. Run `git status` to see what changed
3. Stage relevant files (specific paths, not `git add .`)
4. Write a concise commit message summarizing what changed
5. Push to remote (only if `origin` is configured — otherwise commit only)

## Commit Message Style

Short, descriptive, lowercase. Examples:
- `add memory entry: priorities for week`
- `research: schools in [area]`
- `update skill-builder skill`
- `add household context file`

## Safety

- Never commit `.env`, credentials, or API keys
- Never force push
- Never amend published commits
- If there are merge conflicts, stop and ask
- If unstaged changes look like in-progress work that wasn't mentioned, ask before committing

## Auto-Save Policy

Don't wait to be invoked. Commit automatically after completing a task. Git history is cheap and we can always revert. The risk of losing work outweighs the cost of an extra commit. Push only if a remote is configured.
