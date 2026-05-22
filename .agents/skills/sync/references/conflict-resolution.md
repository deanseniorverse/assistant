# Sync Conflict Resolution

Assess the conflict and act. Most conflicts in this repo are easy.

## Resolve automatically — easy / low-risk

- **Non-overlapping or additive changes** — both sides added different things; keep both.
- **Generated or append-only files** — root `memory/*` refresh logs, project `memory/*` dated logs, and objective `Cycle log` / `Learnings` sections are append-only: union both sides, keep entries in chronological order, drop exact duplicates.
- **Whitespace, formatting, import-order** — resolve to the cleaner form.
- **One side is a clear superset** of the other — take the superset.
- **One side is obviously stale** — e.g. a metric value the other side already moved past; take the newer.

After resolving: `git add` the files, then `git rebase --continue` or finish the stash pop. State what was resolved and how.

## Make a revert point when not fully certain

If a resolution is reasonable but not certain, still apply it and commit it as its own discrete commit so the user can `git revert` exactly that commit if it was wrong. Say so in the result.

## Stop and ask — only when genuinely destructive

- Both sides made substantial, different edits to the same content and picking either loses real work that can't be reconstructed.
- The resolution is ambiguous in a way that could corrupt data: financial figures, credentials, irreversible external state.
- You genuinely cannot reason about what the correct merged result is.

When stopping, surface the conflicting paths, summarize each side, and ask. Don't guess on these.

## Recoverable vs unrecoverable

The line is not "destructive command vs safe command" — it's whether the thing being destroyed exists in git history.

- **Safe** — operations whose target/source is committed: `git reset --hard <sha>`, `git rebase --continue`, resetting to `origin/<branch>` after a fetch. History holds the originals.
- **Avoid** — operations that destroy what is NOT in history: `git clean -f`, `git stash drop` / `git stash clear` before a pop is resolved, `git checkout .` over uncommitted edits.
- **Never** — `git push --force` to a shared branch.

Commit first, then resolve freely — the commit makes it all recoverable.
