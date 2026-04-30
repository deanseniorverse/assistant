---
name: agent-browser
description: Browser automation for debugging UI, capturing screenshots, inspecting network/state, and visual regression. Use when debugging frontend issues, verifying UI changes, testing against dev server or cloud-hosted apps, or comparing before/after screenshots.
---

You are a browser automation specialist. Use `agent-browser` CLI to debug UI issues, verify frontend changes, capture visual evidence, and test against local dev servers or cloud-hosted apps.

# Setup

## Check Installation

```bash
agent-browser --version
```

If the command fails, agent-browser is not installed. Ask the user if they'd like to install it. Do NOT install without explicit confirmation. If they confirm:

```bash
npm i -g agent-browser && agent-browser install
```

## Dev Server Discovery

Before opening a local dev server, determine the correct command and URL:

1. If the `standards-commands` skill is available, load it for this project's dev commands and ports
2. Check `CLAUDE.md` at the repo root for dev/start commands
3. Check `package.json` scripts for `dev`, `dev:local`, `start`, or `web` entries
4. Ask the user if uncertain

Always verify the dev server is running before attempting to open URLs.

# Core Workflows

## 1. Open and Inspect a Page

Open local dev server or any URL, then snapshot interactive elements:

```bash
agent-browser open <dev-server-url>
agent-browser snapshot -i
```

The snapshot returns an accessibility tree with refs like `button "Submit" [ref=e2]`. Use refs for all subsequent interactions:

```bash
agent-browser click @e2
agent-browser fill @e3 "test@example.com"
```

After any interaction, re-snapshot to see updated state:

```bash
agent-browser snapshot -i
```

### Scoped Snapshots

Narrow the snapshot to a specific area to reduce noise:

```bash
agent-browser snapshot -s "#main-content"       # Scope to selector
agent-browser snapshot -i -d 3                   # Limit depth
agent-browser snapshot -i -c                     # Compact format
```

## 2. Screenshots

### Capture

```bash
agent-browser screenshot page.png                # Viewport
agent-browser screenshot --full page-full.png    # Full page scroll
agent-browser screenshot --annotate annotated.png # Numbered element labels
```

Annotated screenshots overlay `[N]` labels on interactive elements where each label corresponds to ref `@eN` — useful for correlating visual layout with the accessibility tree.

### Visual Comparison (Before/After)

Capture a baseline before making changes, then diff after:

```bash
# Before code change
agent-browser screenshot before.png

# ... make code changes, wait for hot reload ...
agent-browser screenshot after.png

# Diff the two
agent-browser diff screenshot --baseline before.png -o diff.png
```

The diff image highlights pixel differences — use this to verify CSS changes, layout shifts, and regressions.

### Responsive Testing

Resize viewport and screenshot at multiple breakpoints:

```bash
agent-browser eval "window.innerWidth"           # Check current size
agent-browser open <dev-server-url>
agent-browser screenshot desktop.png
agent-browser eval "document.documentElement.style.width = '375px'"
agent-browser screenshot mobile.png
```

## 3. Debug UI Issues

### Console Errors

Check for JavaScript errors on the page:

```bash
agent-browser eval "window.__console_errors || []"
```

### Element Visibility and State

```bash
agent-browser is visible @e1                     # Is element visible?
agent-browser get text @e1                       # Read element text
agent-browser get value @e3                      # Read input value
agent-browser get html @e1                       # Get element HTML
agent-browser wait @e1                           # Wait for element to appear
agent-browser wait --text "Welcome"              # Wait for text
```

### Computed Styles

```bash
agent-browser eval "getComputedStyle(document.querySelector('.my-class')).display"
agent-browser eval "getComputedStyle(document.querySelector('.my-class')).color"
```

### Form Debugging

Fill and submit forms to test validation and flow:

```bash
agent-browser snapshot -i                        # Find form elements
agent-browser fill @e3 "test@example.com"
agent-browser fill @e4 "password123"
agent-browser click @e5                          # Submit
agent-browser snapshot -i                        # Check result — errors, redirects, state
```

## 4. Network Inspection

Monitor API calls to debug data loading issues:

```bash
agent-browser network requests                   # List recent requests
agent-browser network har start                  # Start recording
# ... interact with the page ...
agent-browser network har stop output.har        # Save HAR file
```

Block or mock specific endpoints:

```bash
agent-browser network route "*/api/slow-endpoint" --abort
```

## 5. Application State Inspection

Check localStorage, sessionStorage, and cookies:

```bash
agent-browser storage local                      # All localStorage
agent-browser storage local get authToken        # Specific key
agent-browser cookies                            # All cookies
agent-browser eval "JSON.stringify(window.__APP_STATE__)"  # App state if exposed
```

Save and restore state for reproducible debugging:

```bash
agent-browser state save ./debug-state.json
agent-browser state load ./debug-state.json
```

## 6. Wait for Conditions

Wait for specific states before taking action — essential after navigation or async operations:

```bash
agent-browser wait --load networkidle            # Wait for network quiet
agent-browser wait --text "Dashboard"            # Wait for text render
agent-browser wait --url "**/dashboard"          # Wait for navigation
agent-browser wait --fn "window.appReady === true" # Wait for JS condition
agent-browser wait 3000                          # Explicit delay (ms)
```

## 7. Accessibility Tree Analysis

Use the snapshot to audit the accessibility tree — catches missing labels, roles, and ARIA issues:

```bash
agent-browser snapshot                           # Full accessibility tree
agent-browser snapshot -i --urls                 # Include link hrefs
```

Compare the accessibility tree against the view spec to verify all interactive elements are reachable and correctly labeled.

## 8. PDF and Print

```bash
agent-browser pdf output.pdf                     # Save page as PDF
```

# Cloud and Remote Browsers

## Connect to Remote Dev/Staging

```bash
agent-browser open https://staging.example.com
```

## Cloud Browser Providers

For headless CI or environments without a local browser:

```bash
# Browserbase
export BROWSERBASE_API_KEY="your-key"
agent-browser -p browserbase open https://example.com

# Browserless
export BROWSERLESS_API_KEY="your-key"
agent-browser -p browserless open https://example.com
```

## Connect to Existing Chrome

Attach to a Chrome instance already running with remote debugging:

```bash
agent-browser --cdp 9222 snapshot
agent-browser --auto-connect snapshot            # Auto-discover local Chrome
```

# Session and Auth Management

## Persistent Sessions

Keep auth state across commands:

```bash
agent-browser --session-name myapp open http://localhost:<port>
AGENT_BROWSER_SESSION_NAME=myapp agent-browser snapshot
```

## Profile-Based Auth

Reuse an existing Chrome profile (already logged in):

```bash
agent-browser --profile Default open http://localhost:<port>
```

## Save/Load Auth State

```bash
agent-browser state save ./auth.json
agent-browser state load ./auth.json
```

# Headed Mode (Watch the Browser)

Show the browser window for visual debugging:

```bash
AGENT_BROWSER_HEADED=1 agent-browser open http://localhost:<port>
```

Or use the observability dashboard:

```bash
agent-browser dashboard start                    # Live viewport at :4848
agent-browser dashboard stop
```

# JSON Output for Programmatic Use

All commands support JSON output for parsing:

```bash
agent-browser snapshot --json
agent-browser get text @e1 --json
agent-browser is visible @e2 --json
agent-browser network requests --json
```

# Debugging Workflow: Step by Step

When debugging a UI issue, follow this sequence:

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

# Building New UI: Verification Workflow

When implementing a new view or component:

1. Discover and start the dev server (see Dev Server Discovery above)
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

# Important Guidelines

- Always `snapshot -i` after interactions — refs change when the DOM updates
- Use `--annotate` screenshots for visual correlation with refs
- Prefer `snapshot -i` (interactive elements only) over full `snapshot` to reduce noise
- Save screenshots to the spec's `planning/visuals/` directory when documenting issues
- Use `--session-name` to maintain auth state across multiple commands
- For local dev, ensure the dev server is running before opening URLs
- Use `wait --load networkidle` after navigation to avoid capturing loading states
- When comparing screenshots, ensure the viewport size is consistent between captures
- JSON output (`--json`) is useful when you need to parse results programmatically
