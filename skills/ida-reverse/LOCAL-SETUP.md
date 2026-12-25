# IDA ↔ reverse-skill integration (portable)

This page gives generic steps with no machine-specific absolute paths. This machine's readiness report lives in `LOCAL-READINESS.md` at the repo root (gitignored).

## Target shape

| Item | Convention |
|----|------|
| IDA install directory | Env var `IDADIR` (the directory contains `ida.exe` or `ida.dll`) |
| HTTP MCP | `http://127.0.0.1:13337/mcp` |
| Client server name | Keep only **`idapro`** (do not also register `ida-pro-mcp`) |
| Launch | `scripts/start.ps1` (`--unsafe`, no `?ext=dbg`) |
| Opening a database | Prefer `scripts/open.ps1` for large files; do not call `idb_open` directly from some clients |

Two MCP names pointing at the same 13337 registers the tools twice and fights the idalib worker for the port.

## Install

```powershell
setx IDADIR "<your IDA install directory>"

# Must use mrexodia/ida-pro-mcp; do not install the PyPI ida-mcp
python -m pip install "git+https://github.com/mrexodia/ida-pro-mcp.git"

# Activate idalib (adjust the path for this machine's IDA)
python "<IDADIR>\idalib\python\py-activate-idalib.py" -d "<IDADIR>"

# Install the plugin + client config
python -m ida_pro_mcp --install --transport streamable-http --scope global
```

## Launch and keepalive

`type: http` MCP entries do not spawn a process for you. When 13337 is not listening, every client reports error.

| Script | Role |
|------|------|
| `scripts/start.ps1` | If healthy, print `OK:<n>:reuse` and refresh last-healthy; if the port is listening but RPC times out, treat it as busy and do not kill; replace the managed supervisor only when nobody is listening, `py_eval` is missing, or tools/list keeps failing for more than 3 minutes (and there is no `opening.lock`); never kill `ida.exe` |
| `scripts/watchdog.ps1` | Patrol every minute; healthy → reuse; GUI / `open.ps1` open-lock / last-healthy under 3 minutes → reuse; **only `-Force` after tools/list keeps failing for more than 3 minutes** |
| `scripts/recover.ps1` | Immediately `-Force` restart the supervisor (does not kill `ida.exe`). Use this when the HTTP client marks `idapro` as error |
| `scripts/install-autostart.ps1` | Register the scheduled task `reverse-skill-ida-mcp` (at logon + every minute) |
| `scripts/start-gui.ps1` | Open the GUI plugin when idalib license fails |
| `scripts/open.ps1` | HTTP direct call to `idb_open`, bypassing schema validation in some clients |

Logs: `%LOCALAPPDATA%\reverse-skill\ida-mcp\supervisor.log` and `watchdog.log`.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "skills\ida-reverse\scripts\start.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "skills\ida-reverse\scripts\open.ps1" -Path "C:\path\to\target.exe" -TimeoutSeconds 600
powershell -NoProfile -ExecutionPolicy Bypass -File "skills\ida-reverse\scripts\install-autostart.ps1"
```

When the GUI occupies 13337 but does not respond for a moment, `start.ps1` prints `WARN:gui_busy` and exits, avoiding killing an IDA that is mid-analysis.

## Client

Point everything at Streamable HTTP: `http://127.0.0.1:13337/mcp`, server name `idapro`.

After changing the config you must open a new session. If the port was not listening when Cursor started, bringing the service up afterwards **does not auto-reconnect**; refresh manually in the MCP panel.

## Known caveats

1. System32 files: `open.ps1` copies them to a temp path (output includes `(temp copy)`)
2. Do not call `idb_open` directly through some clients' MCP
3. `start.ps1` prefers `python -m ida_pro_mcp.idalib_supervisor`, which is more stable than the `.cmd` wrapper
4. When a formal install and a desktop portable package coexist, `IDADIR` wins
5. Do not add `?ext=dbg` (the debugger tools are not exposed by default)
