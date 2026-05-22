---
name: sync
description: Pull latest changes from the remote branch before working or saving, preserving any local edits. Resolves routine conflicts automatically and keeps moving — only stops for genuinely destructive ones. Use at session start, before any commit on a branch that may be stale, and at the start of a daily run.
---

# Sync

Bring the local branch up to date with the remote, preserving uncommitted work — and **keep moving**. These agents run on multiple machines, so the branch is almost always stale. Sync should not block the session over a conflict it can reasonably resolve.

## Guiding principle: don't block

**Git history is the safety net.** Once work is committed, any merge resolution can be redone — a wrong call is recoverable, not fatal. So:

- **Resolve and move on** when the conflict is easy or low-risk.
- **Stop and ask** only when resolving would destroy meaningful work in a way history can't recover.

When unsure, make sure the work is captured in a commit first (a revert point), then resolve and continue. A committed imperfect merge beats a blocked session.

## When to Auto-Invoke

- **First action of every session**, before any file edits, journal entries, or memory writes.
- **Before `save`** — `save` auto-runs `sync` if the remote may be ahead. Don't duplicate.
- **At the start of every `daily` run.**
- **Before long-running work** that will produce a batch of edits worth committing.

Do NOT invoke:
- Mid-edit (sync would stash and pop in-flight work for no reason).
- Repeatedly within the same session unless you've switched machines or suspect a teammate/automation pushed.

## How It Works

1. Check `origin` exists. If no remote is configured, exit silently — nothing to sync.
2. Run `git fetch origin` and compare local `HEAD` to `origin/<current-branch>`.
3. If local is up to date and the working tree is clean → done, one-line "already up to date."
4. If the working tree has uncommitted changes, run `git stash push -u -m "sync auto-stash"`. Remember whether anything was stashed.
5. Run `git pull --rebase origin <current-branch>`.
6. If a stash was created, run `git stash pop`.
7. If a conflict appears at any step, resolve it per **Conflict Resolution** — don't default to stopping.

## Conflict Resolution

Assess the conflict and act. Most conflicts in this repo are easy.

**Resolve automatically — easy / low-risk:**
- **Non-overlapping or additive changes** (both sides added different things) — keep both.
- **Generated or append-only files** — `TASKS.md` (regenerate via `/project-task`), root `memory/*` refresh logs, project `memory/*` dated logs, and objective `Cycle log` / `Learnings` sections are append-only: **union both sides**, keep entries in chronological order, drop exact duplicates.
- **Whitespace, formatting, import-order** — resolve to the cleaner form.
- **One side is a clear superset** of the other — take the superset.
- **One side is obviously stale** — e.g. a metric value the other side already moved past — take the newer.

After resolving: `git add` the files, then `git rebase --continue` (or finish the stash pop). State in the result what was resolved and how.

**Make a revert point when not fully certain:** if a resolution is reasonable but you're not 100% sure, still apply it — and commit it as its own discrete commit so the user can `git revert` exactly that commit if it was wrong. Say so in the result.

**Stop and ask — only when genuinely destructive:**
- Both sides made substantial, *different* edits to the same content and picking either loses real work that can't be reconstructed.
- The resolution is ambiguous in a way that could corrupt data (financial figures, credentials, irreversible external state).
- You genuinely cannot reason about what the correct merged result is.

When stopping, surface the conflicting paths, summarize each side, and ask. Don't guess on these.

## Recoverable vs unrecoverable — what's actually safe

The line is not "destructive command vs safe command" — it's whether the thing being destroyed exists in git history.

- **Safe** — operations whose target/source is committed: `git reset --hard <sha>`, `git rebase --continue`, resetting to `origin/<branch>` after a fetch. History holds the originals.
- **Avoid** — operations that destroy what is NOT in history: `git clean -f` (deletes untracked files), `git stash drop` / `git stash clear` before a pop is resolved (deletes the only copy of stashed edits), `git checkout .` over uncommitted edits.
- **Never** — `git push --force` to a shared branch. A bad local state is recoverable; a force-push that overwrites others' commits is not.

So: commit first, then resolve freely — the commit makes it all recoverable.

## Edge Cases

- **Detached HEAD or no upstream:** report and exit; don't guess the branch.
- **`git stash pop` conflict:** the rebased changes are in; the stash is still in the list. Resolve per Conflict Resolution. Keep the stash until the resolution is committed — only then is `git stash drop` safe.
- **Rebase conflict:** resolve per Conflict Resolution and `git rebase --continue`. Don't `git rebase --abort` for an easy conflict — that throws away the pull. Abort only if you've decided to stop and ask.
- **Local commits ahead of remote:** `pull --rebase` replays them on top. Fine. If a later push fails because the remote moved again, run sync once more before pushing.
- **Remote branch deleted / gone:** report and exit; ask before doing anything destructive.

## Safety

- Always include `sync auto-stash` in the stash message so it's distinguishable from a user stash.
- Never `git push --force` to a shared branch.
- Before resolving a non-trivial conflict, make sure the local side is committed or safely stashed so there's a revert point.
- Unrelated in-progress files the user hasn't mentioned get folded into the auto-stash like everything else — stashing is recoverable, so there's no need to stop and ask.
