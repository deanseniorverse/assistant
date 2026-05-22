---
name: agent-browser
description: |-
  Browser automation for debugging UI, capturing screenshots, inspecting network/state, and visual regression. Use when debugging frontend issues, verifying UI changes, testing against dev server or cloud-hosted apps, or comparing before/after screenshots.
---

# Agent Browser

Use the `agent-browser` CLI to debug UI issues, verify frontend changes, capture visual evidence, and test against local dev servers or cloud-hosted apps.

Command examples live in [references/commands.md](references/commands.md). Step-by-step workflows live in [references/workflows.md](references/workflows.md).

## Setup

Check installation:

```bash
agent-browser --version
```

If the command fails, agent-browser is not installed. Ask the user if they'd like to install it. Do **not** install without explicit confirmation. If they confirm:

```bash
npm i -g agent-browser && agent-browser install
```

## Before opening a local app

1. Discover the dev command and URL — see [references/workflows.md](references/workflows.md#dev-server-discovery).
2. Verify the dev server is running.
3. Open the URL with `agent-browser open <url>`.
4. Run `agent-browser snapshot -i` before interacting.

## Core usage rules

- Always `snapshot -i` after interactions — refs change when the DOM updates.
- Use refs from snapshots for `click`, `fill`, and element inspection.
- Prefer `snapshot -i` over full `snapshot` to reduce noise.
- Use scoped snapshots when the page is large.
- Use `--annotate` screenshots to correlate visual layout with accessibility refs.
- Use `wait --load networkidle` after navigation to avoid capturing loading states.
- When comparing screenshots, keep viewport size consistent.
- Save screenshots to the spec's `planning/visuals/` directory when documenting issues.
- Use `--session-name` to maintain auth state across multiple commands.
- Use JSON output (`--json`) when results need to be parsed programmatically.

## Debugging UI issues

Follow the debugging workflow in [references/workflows.md](references/workflows.md#debugging-workflow): open, screenshot, snapshot, inspect, check network/state, reproduce, re-snapshot, fix, verify.

Useful checks:

- Console errors: `agent-browser eval "window.__console_errors || []"`
- Interactive tree: `agent-browser snapshot -i`
- Network: `agent-browser network requests`
- Local storage/cookies: `agent-browser storage local`, `agent-browser cookies`
- Visual evidence: `agent-browser screenshot --annotate <file>`

## Verifying new UI

Follow [references/workflows.md](references/workflows.md#building-new-ui-verification-workflow). Verify that:

- All interactive elements render and are reachable in the accessibility tree.
- Labels, roles, and visible text match the view/spec expectations.
- Each interaction produces the expected state transition.
- There are no console errors.
- Expected network calls happen.
- Final screenshots match the intended layout.

## Cloud and remote browsers

Use remote URLs directly for staging/cloud apps. For Browserbase, Browserless, existing Chrome, profile-based auth, persistent sessions, headed mode, and the dashboard, see [references/commands.md](references/commands.md).
