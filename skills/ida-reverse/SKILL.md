---
name: ida-reverse
description: |
  IDA Pro reverse-engineering assistant skill. Use whenever the user mentions reverse engineering, decompilation, analyzing binaries/PE/ELF/APK/DLL/SO, cracking, finding passwords, vulnerability analysis, virus analysis, firmware analysis, or needs to analyze exe/dll/so/elf/macho/sys files.

  Ensure to use this skill when the user wants to analyze any binary file, regardless of whether they explicitly mention "IDA" or "reverse engineering". This includes requests like "look at this exe", "analyze this dll", "crack it for me", "find the password", "how do I register this software", etc.

  Use the bundled scripts (scripts/start.ps1, scripts/open.ps1) for deterministic server management and file opening — do NOT write ad-hoc PowerShell commands for these operations.
---

# IDA Pro reverse-engineering skill

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-reverse.md` — confirm that this skill's actions are authorized routine work
2. `NOW`: confirm whether the current task falls inside this skill's scope
3. `NEXT`: read `../tool-index.md` and verify tool availability and real paths
4. `NEXT`: when a tool is missing, call bootstrap; never guess paths
5. `NEXT`: if the task involves the **debugger** or **prompt-driven automatic ASM patching** → read `references/debugger-and-auto-patch.md`
6. `ACT`: enter the first workflow step and execute it; do not stop at acknowledgment

## Known issues and lessons (must read)

### Pitfalls hit so far

1. **Do not call `idb_open` (formerly `idalib_open`) directly through some AI clients' MCP layer**
   - Some code AI clients' MCP clients have a BUG in output-schema validation for open-style tools
   - Error: `Structured content does not match the tool's output schema`
   - **Fix**: call the HTTP API directly with `scripts/open.ps1`, bypassing the MCP validation layer
   - Current ida-pro-mcp 2.x tool names are `idb_open` / `idb_list` / `idb_save` (no longer `idalib_*`)
   - Opening a file returns a `session_id` (database); later tool calls must carry that session

2. **Files under `C:\Windows\System32\` cannot be opened**
   - idalib cannot read files in the System32 directory directly
   - **Fix**: `open.ps1` detects this and copies to the temp directory before opening

3. **Starting the server command blocks the conversation**
   - `idalib-mcp` keeps printing INFO logs to the console once started
   - **Fix**: use `scripts/start.ps1` (`-WindowStyle Hidden`, silent background start)
   - The script waits for readiness and exits, so it never blocks the conversation

4. **MCP server names cannot contain hyphens**
   - `ida-pro-mcp` was used as the server name before, which can break tool registration
   - **Current config**: server name `idapro`, tool prefix `idapro_*`

5. **Remote HTTP vs local stdio**
   - `type:"local"` (stdio) mode: `idalib_open` has the same schema validation problem
   - `type:"remote"` (HTTP) mode: open the file with the script first, then use MCP tools
   - **Current approach**: Remote HTTP mode

6. **PR #389 fixed some schema problems**
   - Author mrexodia merged the fix in PR #389 after issue #388
   - It fixed the structuredContent schema in HTTP mode, but some code AI clients still fail their own validation
   - The latest `main` branch build is installed

7. **idalib timeouts leave orphaned worker processes holding lock files**
   - After the first `open.ps1` timeout, the idalib python worker child can be orphaned and hold `.id0`/`.id1`/`.nam`
   - Any later tool, or dragging the file into the IDA GUI, then reports "insufficient permissions"
   - **Forbidden**: `taskkill /F /T` on the process tree — `/T` also kills the GUI `ida.exe` child
   - **Fix**: `start.ps1` replaces the managed supervisor only when nobody is listening on the port, or when `tools/list` returns fast but lacks `py_eval` (old supervisor); an RPC timeout with 13337 still listening counts as busy and is not killed. While opening a database, `open.ps1` writes `opening.lock`, and the watchdog must not use `-Force`
   - **Deadlock exception**: only when `tools/list` **has failed continuously for more than 3 minutes** (by last-healthy timestamp, not process creation time), with no in-flight `opening.lock` and no GUI holding the port, may `-Force` replace the supervisor — still without killing `ida.exe`
   - **Fallback**: when `open.ps1` finds the old database locked, it copies to Temp with a GUID prefix automatically

8. **Opening with auto-analysis looks like a hang**
   - `idalib_open(run_auto_analysis=true)` may not respond for a long time while the backend keeps opening and analyzing
   - Users previously saw "PowerShell prints nothing", easily misread as a stuck script
   - **Current fix**: `open.ps1` gained `-TimeoutSeconds` and switched to a background request + foreground polling + periodic progress output
   - When polling sees the session ready it returns early with `OK:filename:session_id`; on timeout it returns `ERR:open_timeout_xxs`

9. **The HTTP MCP silently exits after login**
   - Cursor/Claude `type: http` does not launch the process for you; the old scheduled task only ran at login
   - `pythonw` has no console, so even the Application log is empty when it crashes
   - **Fix**: `start.ps1` reuses a healthy server; `watchdog.ps1` polls every minute; logs live in `%LOCALAPPDATA%\reverse-skill\ida-mcp\`
   - Install with `scripts/install-autostart.ps1`. If an HTTP client starts before the port is up, the MCP panel still needs one manual refresh

10. **Streamable HTTP GET `/mcp` wedges the single-threaded supervisor**
   - Some HTTP MCP clients issue a long-lived GET (SSE) to `/mcp`. Stock `idalib_supervisor` uses `HTTPServer` with `background=False`, handling one request at a time
   - Result: `tools/list` times out and the client marks `idapro` as error
   - **Fix**: `run-supervisor.py` swaps HTTP for `ThreadingHTTPServer` and accepts GET `/mcp`; if patching fails it is skipped and the supervisor still starts. When wedged, use `scripts/recover.ps1` (immediate `-Force`)

### Workflow principles

| Step | What | Tool |
|------|------|------|
| 1 | Ensure the HTTP server is running | `scripts/start.ps1` (no arguments) |
| 2 | Open the target binary | `scripts/open.ps1 -Path "xxx.exe"` |
| 3 | Use the MCP analysis tools | Call `idapro_*` / HTTP tools directly (about 65, version-dependent) |
| 4 | Done | Tools remain available |

## Script resources

### start.ps1 — start the MCP HTTP server

Path: `scripts/start.ps1`

- Resolves `IDADIR` automatically (environment variable / portable desktop path / common install path)
- Prefers IDA's bundled `Python314\python.exe -m ida_pro_mcp.idalib_supervisor`
- Probes `http://127.0.0.1:13337/mcp` first; if healthy, prints `OK:<n>:reuse` and exits
- 13337 listening but `tools/list` timing out → `WARN:busy` / `OK:busy:reuse`, **no kill** (opening a database or a GUI holding the port cannot answer)
- `tools/list` **failing continuously for more than 3 minutes** (last-healthy timestamp) with no `opening.lock` → treated as deadlock; prints `INFO:deadlock` and replaces the supervisor with `-Force`. In-flight `idb_open` and the GUI never take this path
- Replaces the managed supervisor only when nobody listens on the port, `py_eval` is missing, or the deadlock above applies; **never kills `ida.exe`, never uses `taskkill /T`**
- When a GUI holds 13337, prints `WARN:gui_busy` and exits without starting a second supervisor
- Success prints `OK:<tool count>` (currently about 66); failure prints `ERR:timeout`
- Supervisor log: `%LOCALAPPDATA%\reverse-skill\ida-mcp\supervisor.log`
- The server runs in the background and never blocks the conversation

**Invocation**:
```
powershell -File "<skill-root>\ida-reverse\scripts\start.ps1"
```

### watchdog.ps1 / recover.ps1 / install-autostart.ps1 — keep-alive

- `watchdog.ps1`: probes 13337; healthy → reuse (and refreshes last-healthy); GUI / `open.ps1` database lock / last-healthy under 3 minutes → busy, reuse; only after `tools/list` fails continuously for more than 3 minutes does it run `start.ps1 -Force`
- `recover.ps1`: immediate `start.ps1 -Force` (never kills `ida.exe`). Use it when an HTTP client marked `idapro` as error
- `install-autostart.ps1`: registers the scheduled task `reverse-skill-ida-mcp` (at login + every minute)
- Log: `%LOCALAPPDATA%\reverse-skill\ida-mcp\watchdog.log`

### open.ps1 — open a binary

Path: `scripts/open.ps1`

- Calls `idb_open` directly over the HTTP API, bypassing MCP schema validation
- Detects System32 paths automatically and copies to a temp directory
- Cleans up stale same-name database files (`.id0`/`.id1`/`.nam`/`.til`/`.i64`)
- When the old database is locked it degrades automatically: copy to Temp with a GUID prefix and open that, without erroring
- Runs the open request in the background so a long synchronous wait cannot make the script unresponsive
- Supports `-TimeoutSeconds`; on timeout returns `ERR:open_timeout_xxs` instead of hanging forever
- Prints `INFO:opening:elapsed/timeout seconds` every 10 seconds so you can tell analysis is still running
- Success prints `OK:filename:session_id`, with a `(temp copy)` marker when degraded
- On failure it retries automatically with a Temp copy

**Invocation**:
```
powershell -File "<skill-root>\ida-reverse\scripts\open.ps1" -Path "C:\path\to\file.exe"
```

**Optional parameters**:
```
# Specify SessionId
powershell -File "scripts\open.ps1" -Path "file.exe" -SessionId "my_session"

# Skip auto-analysis (recommended for large files)
powershell -File "scripts\open.ps1" -Path "large.exe" -NoAutoAnalysis

# Set a timeout so auto-analysis cannot hang without returning
powershell -File "scripts\open.ps1" -Path "file.exe" -TimeoutSeconds 600
```

**Output contract**:
```
# Analysis in progress (printed every 10 seconds)
INFO:opening:11/600s

# Opened successfully
OK:sample.exe:abcd1234

# Opened successfully, but degraded to a Temp copy because of the lock
OK:1234abcd-sample.exe:abcd1234 (temp copy)

# Timeout ceiling reached
ERR:open_timeout_600s
```

**Measured behavior**:
- `Snipaste.exe` with auto-analysis measured about `324s` before returning success; that is "slow analysis", not "stuck script"
- For GUI programs or heavier samples, set `-TimeoutSeconds 600` explicitly

## Core tool list

### Overview analysis (first step)
- `idapro_survey_binary(detail_level="minimal")` — quick overview: function count, strings, segments, entry point, import classification (crypto/network/file IO)
- `idapro_list_funcs(queries)` — list functions (paginated, name-filtered)
- `idapro_list_globals(queries)` — list globals
- `idapro_entity_query(kind, filter)` — unified query: functions/globals/imports/strings/names

### Decompilation and disassembly
- `idapro_decompile(addr)` — decompile to pseudocode
- `idapro_disasm(addr, max_instructions=N)` — disassemble
- `idapro_analyze_function(addr, include_asm=false)` — combined analysis (pseudocode + strings + constants + callers + callees + blocks)
- `idapro_func_profile(queries)` — function profile metrics

### Cross-references and data flow
- `idapro_xrefs_to(addrs)` — who references the target address
- `idapro_xref_query(addr, direction)` — advanced xref query (direction/type filtering)
- `idapro_callees(addrs)` — callee list
- `idapro_callgraph(roots, max_depth)` — call graph
- `idapro_trace_data_flow(addr, direction, max_depth)` — data-flow tracing (forward/backward)

### Search
- `idapro_find_regex(pattern, limit)` — regex string search
- `idapro_search_text(pattern)` — search text in the disassembly listing
- `idapro_find_bytes(patterns, limit)` — byte-pattern search (supports ?? wildcards)
- `idapro_find(type, targets)` — advanced search (immediates/strings/references)

### Memory and data
- `idapro_get_bytes(addrs)` — read raw bytes
- `idapro_get_string(addrs)` — read a string
- `idapro_get_int(queries)` — read integer values
- `idapro_get_global_value(queries)` — read a global's value
- `idapro_read_struct(queries)` — read struct field values
- `idapro_search_structs(filter)` — search structs

### Modifications
- `idapro_set_comments(items)` — add comments (synced both ways between disassembly and decompiler)
- `idapro_append_comments(items)` — append comments
- `idapro_rename(batch)` — batch rename (functions/globals/locals/stack variables)
- `idapro_patch_asm(items)` — patch assembly instructions
- `idapro_patch(patches)` — patch bytes
- `idapro_define_func(items)` — define a function
- `idapro_undefine(items)` — undefine
- `idapro_define_code(items)` — turn bytes into code

### Type system
- `idapro_declare_type(decls)` — declare a C struct/enum/union
- `idapro_set_type(edits)` — apply a type to a function/global/local
- `idapro_infer_types(addrs)` — infer types
- `idapro_type_query(queries)` — query declared types
- `idapro_type_inspect(queries)` — inspect type detail

### Stack frames
- `idapro_stack_frame(addrs)` — inspect stack-frame variables
- `idapro_declare_stack(items)` — declare stack variables
- `idapro_delete_stack(items)` — delete stack variables

### Signatures
- `idapro_make_signature(addrs)` — generate a unique byte signature for an address
- `idapro_make_signature_for_function(addrs)` — generate a signature for a function
- `idapro_find_xref_signatures(addrs)` — generate signatures for code referencing an address

### Debugger + prompt-driven ASM patching (#136)
- `idapro_open_file(file_path)` — open a file in the GUI IDA instance
- Debugger tools are hidden by default; append `?ext=dbg` to the MCP URL to enable them (**GUI IDA only**; run `start-gui.ps1` first)
- Static patching: `idapro_patch_asm(items)` / `idapro_patch(patches)` (see "Modifications")
- **Prompt-driven patch contract**: analyze and locate the address → produce a patch plan JSON → validate with `scripts/apply-asm-patch.py --dry-run` → dispatch via MCP or `--apply` → re-disassemble to verify → write Evidence
- Full steps / hard rules / anti-patterns: `references/debugger-and-auto-patch.md`
- The authorization gate is unchanged: ACT against a target is forbidden until `scope.md` has `auth.status=granted`; `case-guard --Force` never bypasses it

### Session management (ida-pro-mcp 2.x)
- `idapro_idb_open` / HTTP `idb_open` — ⚠️ prefer opening with `open.ps1`
- `idapro_idb_list` / HTTP `idb_list` — list all sessions
- `idapro_idb_save` / HTTP `idb_save` — save the database
- Most analysis tools need the `database=<session_id>` parameter (the session printed by open.ps1)

### Other
- `idapro_int_convert(inputs)` — radix conversion (**use this; never do radix math yourself!**)
- `idapro_export_funcs(addrs, format)` — export functions (json/c_header/prototypes)
- `idapro_py_eval(code)` — execute Python in the IDA context
- `idapro_server_health()` — server health check
- `idapro_server_warmup()` — warm up subsystems (string cache, Hex-Rays, and similar)

## Full reverse-engineering workflow

### Step 1: start the server

**Path A — headless idalib (needs a valid license)**
```
powershell -File "scripts/start.ps1"
```
`OK:<tool count>` (currently about 65) means ready.

**Path B — GUI + plugin (when the idalib license fails or interactive analysis is needed)**
```
powershell -File "scripts/start-gui.ps1" -Path "C:\target.exe"
```
Or double-click the portable `Launch-IDA-Pro.cmd` and open the sample in IDA.

Once the Output window shows `[MCP] ... port=13337`, the MCP tools are available.

Generic integration steps are in `LOCAL-SETUP.md`.

### Step 2: open the file

Headless:
```
powershell -File "scripts/open.ps1" -Path "C:\target.exe" -TimeoutSeconds 600
```
`OK:filename:session_id` means success (a trailing `(temp copy)` means it degraded to a temp copy automatically).

If you see `ERR:idalib_license:...`, switch to path B (GUI mode); do not retry open.ps1 repeatedly.

GUI mode: just Open the sample inside IDA; open.ps1 is not needed.

### Step 3: global overview (including the import-table hard gate)
```
idapro_survey_binary(detail_level="minimal")
```
Look at:
- Architecture (x86/x64/ARM)
- Entry point (main/WinMain/DllMain)
- Interesting strings (URLs, paths, error messages)
- **Import classification (MUST)**: crypto functions / network APIs / file operations / process injection / registry — must be recorded as Evidence (suggested id: `E-imports`); use `idapro_entity_query(kind="imports")` or the imports section of the survey output
- **DLL/SYS**: exports rank alongside imports (Evidence `E-exports`)
- **.NET**: with no classic IAT, use a module/metadata/managed-reference summary as the equivalent anchor in the E-imports semantic slot
- **Clean import table**: note suspected dynamic loading and push for dynamic API breakpoint verification
- Hot functions (high xref counts usually mark key logic)

**Hard gate**: before the imports view/classification summary (or a legitimate equivalent anchor) is recorded as Evidence, you MUST NOT present deep conclusions from Step 4 and MUST NOT claim the survey is complete. When the import table is empty or the query fails, you MUST still record the failure symptom. When IAT repair on a packed sample fails, you MUST record `E-iat-repair-fail` and move to dynamic debugging to catch APIs; never grind statically. When the user asks to redo the import-table/IAT check, you MUST redo the named step (when blocked, use the feasibility gate: explain and confirm; if forced, mark quality=unreadable); never substitute an unrelated step.

### Step 4: dig into key functions
```
idapro_analyze_function(addr="key_function_name")
```
Or:
```
idapro_decompile(addr="function_name")
idapro_disasm(addr="function_name", max_instructions=50)
```

### Step 5: data flow and cross-references
```
idapro_xrefs_to(addrs="key address/string")
idapro_callgraph(roots=["key function"], max_depth=3)
idapro_trace_data_flow(addr="key address", direction="backward", max_depth=5)
```

### Step 6: annotate and refine
```
idapro_set_comments(items=[{"addr": "0x140001000", "comment": "your understanding"}])
idapro_rename(batch={"func": [{"addr": "function address", "name": "meaningful name"}]})
```

### Step 7: produce the report
After analysis, generate `report.md` recording findings and steps.

## Prompt engineering rules

1. **Never do radix math by hand** — whenever a number needs conversion, use `idapro_int_convert`
2. **Survey before digging** — look at the overview, then analyze deliberately
3. **Keep annotating and renaming** — update function and variable names as you go so later analysis stays accurate
4. **Follow cross-references** — when interesting data or a string appears, use `xrefs_to` to see who references it
5. **Obfuscated code** — do string decryption, import-hash removal, control-flow unflattening, and similar preprocessing first
6. **C++ STL code** — identify library functions with FLIRT/Lumina before analyzing business logic
7. **Do not brute-force** — derive solutions from the disassembly, using simple Python for auxiliary computation
8. **"No database bound"** — no binary is open yet; run `open.ps1` first
9. **"Failed to open database"** — the old database file is probably locked; `open.ps1` degrades to a Temp copy automatically (output contains a `(temp copy)` marker)
10. **Opening GUI/heavy samples with auto-analysis** — add `-TimeoutSeconds 600` by default; never misread a long `INFO:opening:...` run as a stuck script

---

## Routing context

**Upstream entry**: `skills/SKILL.md` (master control), `routing.md`
**Upstream alternative**: `radare2/` (quick r2 recon when you do not want to start IDA)
**Downstream exits**:
- Frida dynamic verification needed → `reverse-engineering/tools-dynamic.md`
- Symbolic execution/angr needed → `reverse-engineering/tools-dynamic.md`
- General reverse-engineering methodology → `reverse-engineering/SKILL.md`

**Peer modules**: `radare2/` (fallback when IDA is unavailable)

---

## On-demand bootstrap

This skill's entry scripts are wired into the shared bootstrap system.

### Automation boundaries

| Tool | Auto-install | Method | Notes |
|------|--------------|--------|-------|
| idalib-mcp | ✓ | pip install (from GitHub) | Installed automatically when `start.ps1` is missing |
| IDA Pro itself | ✗ | Commercial software, manual install | Set `IDADIR` to the install directory |

### Install steps (verified)

```cmd
# 1. Set the IDA path (replace with your actual IDA install directory)
setx IDADIR "<your IDA install directory>"

# 2. Install ida-pro-mcp from GitHub (the PyPI ida-mcp is a different project; do not install the wrong one!)
pip install git+https://github.com/mrexodia/ida-pro-mcp.git

# 3. Install the IDA plugin (choose Streamable HTTP + Global + all clients)
ida-pro-mcp --install

# 4. Restart IDA Pro and open the target file
# The plugin then listens on 127.0.0.1:13337

# 5. Verify
ida-pro-mcp --config
```

> ⚠️ **Note**: the `ida-mcp` package on PyPI (author jtsylve) is a different project and not what we need.
> Install `mrexodia/ida-pro-mcp` from GitHub.

### Bootstrap trigger points

- `scripts/start.ps1`: calls `bootstrap-reverse.ps1` automatically when `idalib-mcp` is missing
- MCP registration: bootstrap writes `idapro` into the Claude MCP config automatically

### Prerequisites

- IDA Pro installed and the `IDADIR` environment variable set (or the script's default paths correct)
- Prefer the `ida-pro-mcp` bundled in IDA's own Python314 (already included in the portable build)
- Typical local setup:
  - User env `IDADIR` → IDA install directory (containing `ida.exe`)
  - Optional `~\Tools\bin\idalib-mcp.cmd` / `ida-pro-mcp.cmd` wrappers
  - Keep only one client MCP server entry, `idapro` → `http://127.0.0.1:13337/mcp`
