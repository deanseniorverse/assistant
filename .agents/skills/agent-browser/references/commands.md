# Agent Browser Command Reference

## Open and inspect

```bash
agent-browser open <dev-server-url>
agent-browser snapshot -i
agent-browser click @e2
agent-browser fill @e3 "test@example.com"
agent-browser snapshot -i
```

### Scoped snapshots

```bash
agent-browser snapshot -s "#main-content"
agent-browser snapshot -i -d 3
agent-browser snapshot -i -c
```

## Screenshots and diffs

```bash
agent-browser screenshot page.png
agent-browser screenshot --full page-full.png
agent-browser screenshot --annotate annotated.png
agent-browser diff screenshot --baseline before.png -o diff.png
```

## Responsive checks

```bash
agent-browser eval "window.innerWidth"
agent-browser screenshot desktop.png
agent-browser eval "document.documentElement.style.width = '375px'"
agent-browser screenshot mobile.png
```

## Console, visibility, state

```bash
agent-browser eval "window.__console_errors || []"
agent-browser is visible @e1
agent-browser get text @e1
agent-browser get value @e3
agent-browser get html @e1
agent-browser wait @e1
agent-browser wait --text "Welcome"
agent-browser eval "getComputedStyle(document.querySelector('.my-class')).display"
```

## Network

```bash
agent-browser network requests
agent-browser network har start
agent-browser network har stop output.har
agent-browser network route "*/api/slow-endpoint" --abort
```

## Storage and auth state

```bash
agent-browser storage local
agent-browser storage local get authToken
agent-browser cookies
agent-browser eval "JSON.stringify(window.__APP_STATE__)"
agent-browser state save ./debug-state.json
agent-browser state load ./debug-state.json
```

## Waits

```bash
agent-browser wait --load networkidle
agent-browser wait --text "Dashboard"
agent-browser wait --url "**/dashboard"
agent-browser wait --fn "window.appReady === true"
agent-browser wait 3000
```

## PDF, remote, profiles, headed mode

```bash
agent-browser pdf output.pdf
agent-browser open https://staging.example.com
agent-browser --cdp 9222 snapshot
agent-browser --auto-connect snapshot
agent-browser --session-name myapp open http://localhost:<port>
AGENT_BROWSER_SESSION_NAME=myapp agent-browser snapshot
agent-browser --profile Default open http://localhost:<port>
AGENT_BROWSER_HEADED=1 agent-browser open http://localhost:<port>
agent-browser dashboard start
agent-browser dashboard stop
```

## Cloud providers

```bash
export BROWSERBASE_API_KEY="your-key"
agent-browser -p browserbase open https://example.com

export BROWSERLESS_API_KEY="your-key"
agent-browser -p browserless open https://example.com
```

## JSON output

```bash
agent-browser snapshot --json
agent-browser get text @e1 --json
agent-browser is visible @e2 --json
agent-browser network requests --json
```
