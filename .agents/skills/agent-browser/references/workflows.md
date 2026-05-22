# Agent Browser Workflows

## Debugging workflow

1. **Open** — `agent-browser open <url>`
2. **Screenshot** — `agent-browser screenshot --annotate issue.png` to see current visual state
3. **Snapshot** — `agent-browser snapshot -i` to get interactive element refs
4. **Inspect** — `agent-browser get text/value/html @ref` on relevant elements
5. **Network** — `agent-browser network requests` if data looks wrong
6. **State** — `agent-browser storage local` or `eval` to check app state
7. **Reproduce** — interact via `click`/`fill`/`type` to trigger the bug
8. **Re-snapshot** — capture the broken state
9. **Fix** — make the code change
10. **Verify** — screenshot again and diff against the broken state

## Building new UI verification workflow

1. Discover and start the dev server.
2. `agent-browser open <dev-server-url>`
3. `agent-browser screenshot --annotate before.png`
4. `agent-browser snapshot -i` — verify all interactive elements render and have correct labels
5. Test each interaction from the view spec:
   - Fill forms, click buttons, toggle states
   - Re-snapshot after each action to verify state transitions
6. `agent-browser screenshot --annotate after.png` — final state
7. Check for console errors: `agent-browser eval "window.__console_errors || []"`
8. Check network: `agent-browser network requests` — verify expected API calls
9. Compare against spec acceptance criteria

## Dev server discovery

Before opening a local dev server, determine the correct command and URL:

1. If the `standards-commands` skill is available, load it for this project's dev commands and ports.
2. Check `CLAUDE.md` at the repo root for dev/start commands.
3. Check `package.json` scripts for `dev`, `dev:local`, `start`, or `web` entries.
4. Ask the user if uncertain.

Always verify the dev server is running before attempting to open URLs.
