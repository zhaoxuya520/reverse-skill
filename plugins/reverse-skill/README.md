# reverse-skill Client Plugin Adapter

Optional plugin adapter exposing the `reverse-skill-adapter` entry skill for **Claude Code** (`.claude-plugin/plugin.json`) and **Codex** (`.codex-plugin/plugin.json`).

This plugin is intentionally thin: it delegates to the canonical, client-neutral `reverse-skill` repository (`RULES.md`, `skills/config/routing.json`, and `skills/scripts/`) rather than bundling a second copy of the router, scope gates, or MCP server definitions.

## Prerequisites (prepare separately)

Installing the plugin registers the entry skill, not the repository or local security tools. Before routing tasks, prepare:

1. **A local clone of `reverse-skill`**:
   ```bash
   git clone https://github.com/zhaoxuya520/reverse-skill.git
   ```
   Either open that clone as your workspace, or keep it at a local path (for example `~/reverse-skill` on Linux/macOS or `C:\Users\<you>\reverse-skill` on Windows) and pass that path when invoking the adapter from another project.
2. **Core runtimes**: Node.js 22.12+, Python 3.x, and Java/JDK (for APK tools), plus any task-specific tools required by the routed skill.
3. **Local tool index** (generated after reviewing and approving the command):
   - Windows: `powershell -NoProfile -ExecutionPolicy Bypass -File skills/scripts/refresh-tool-index.ps1`
   - Linux / macOS: `bash skills/scripts/refresh-tool-index.sh`
   - Kali Linux: `bash kali/scripts/refresh-tool-index.sh`

## Claude Code Installation

- **Supported sources**: GitHub marketplace `zhaoxuya520/reverse-skill` (via root [`.claude-plugin/marketplace.json`](../../.claude-plugin/marketplace.json)), a local clone path, or `--plugin-dir` for session-only loading.

Inside Claude Code (one-step install on Claude Code 2.1.275+):

```text
/plugin install reverse-skill --marketplace zhaoxuya520/reverse-skill
```

Or via the `claude` CLI:

```bash
# Add the marketplace and install (user scope by default; add --scope project for repo-local)
claude plugin marketplace add zhaoxuya520/reverse-skill
claude plugin install reverse-skill@reverse-skill

# Or load from a local clone for the current session without installing
claude --plugin-dir /path/to/reverse-skill/plugins/reverse-skill
```

On Windows PowerShell, pass a Windows path for local `--plugin-dir` or local marketplace paths:

```powershell
claude --plugin-dir C:\path\to\reverse-skill\plugins\reverse-skill
```

### Verify, update, and remove (Claude Code)

```bash
# Verify the plugin is installed and enabled
claude plugin list

# Validate local manifests from a clone
claude plugin validate --strict ./plugins/reverse-skill

# Update marketplace catalog and installed plugin
claude plugin marketplace update reverse-skill
claude plugin update reverse-skill@reverse-skill

# Uninstall plugin and remove marketplace
claude plugin uninstall reverse-skill@reverse-skill
claude plugin marketplace remove reverse-skill
```

## Codex Installation

- **Supported sources**: GitHub marketplace `zhaoxuya520/reverse-skill` (via root [`.agents/plugins/marketplace.json`](../../.agents/plugins/marketplace.json)) or a local clone path.

Via the `codex` CLI:

```bash
# Add the marketplace (GitHub repo or local clone path)
codex plugin marketplace add zhaoxuya520/reverse-skill

# Discover and install the plugin
codex plugin list --available
codex plugin add reverse-skill@reverse-skill
```

Inside the Codex TUI, run `/plugins`, find `reverse-skill`, and select **Install**.

On Windows PowerShell with a local clone:

```powershell
codex plugin marketplace add C:\path\to\reverse-skill
codex plugin add reverse-skill@reverse-skill
```

### Verify, update, and remove (Codex)

```bash
# Verify the plugin is installed and enabled
codex plugin list

# Refresh the marketplace snapshot and reinstall if updated
codex plugin marketplace upgrade reverse-skill
codex plugin add reverse-skill@reverse-skill

# Remove plugin and marketplace
codex plugin remove reverse-skill@reverse-skill
codex plugin marketplace remove reverse-skill
```

## How the Adapter Locates the Repository

- **When `reverse-skill` is the open workspace**: follow `RULES.md` in the repository root and run `skills/scripts/master-route.ps1` (Windows) or `skills/scripts/master-route.sh` (Linux/macOS/Kali).
- **When another analysis project is the open workspace**: supply your local `<REVERSE_SKILL_ROOT>` path. Invoke `<REVERSE_SKILL_ROOT>/skills/scripts/master-route.ps1` (Windows) or `bash <REVERSE_SKILL_ROOT>/skills/scripts/master-route.sh` (Linux/macOS/Kali) from the analysis workspace (or pass `-ProjectRoot` / `--project-root`) so `work/<case>/` scope and evidence artifacts stay inside your analysis project while routing reads `<REVERSE_SKILL_ROOT>/skills/config/routing.json`.

## Minimal Invocation Example

1. Confirm the adapter loaded (`claude plugin list` or `codex plugin list`).
2. Start from a repository workspace (or pass your local clone path) and invoke the adapter skill (`/reverse-skill:reverse-skill-router` in Claude Code or `$reverse-skill-adapter` in Codex) with an authorized task:

   ```text
   Use reverse-skill-adapter with my reverse-skill clone at ~/reverse-skill to route an offline APK analysis for ./sample.apk and initialize work/sample/scope.md before any target action.
   ```

3. Verify the client delegates to the canonical core:
   - Reads [`RULES.md`](../../RULES.md)
   - Runs `master-route` to select the PRIMARY skill from [`skills/config/routing.json`](../../skills/config/routing.json)
   - Initializes and checks `work/<case>/scope.md` via `case-init` and `case-guard` before any target action
   - Resolves local executables through `skills/tool-index.md`
