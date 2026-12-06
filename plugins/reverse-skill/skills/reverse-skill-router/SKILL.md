---
name: reverse-skill-adapter
description: Use the reverse-skill repository from Claude Code or Codex for authorized reverse engineering, security analysis, CTF, and defensive testing tasks. Requires the reverse-skill repository to be available as the current workspace or an explicitly supplied local path.
---

# Reverse Skill Client Adapter (Claude Code & Codex)

This plugin is an optional entry point for Claude Code and Codex. The repository remains the canonical, client-neutral implementation.

When the current workspace is the `reverse-skill` repository (or when the user supplies a local `<REVERSE_SKILL_ROOT>` path from another project workspace):

1. Read `RULES.md` at the repository root (`<REVERSE_SKILL_ROOT>/RULES.md`).
2. Run the platform-native router with the user's task to select the PRIMARY skill from `skills/config/routing.json`:
   - Windows: `powershell -NoProfile -ExecutionPolicy Bypass -File <REVERSE_SKILL_ROOT>/skills/scripts/master-route.ps1 -Hint "<task>"`
   - Linux / macOS / Kali: `bash <REVERSE_SKILL_ROOT>/skills/scripts/master-route.sh --hint "<task>"`
   (When invoked from a separate analysis workspace, run from that workspace or pass `-ProjectRoot` / `--project-root` so `work/<case>/` artifacts stay in the analysis project.)
3. Before any target action, create and validate `work/<case>/scope.md` with the platform-native `case-init` and `case-guard` scripts (`.ps1` on Windows, `.sh` on Linux/macOS/Kali).
4. Open the selected `<REVERSE_SKILL_ROOT>/skills/<PRIMARY>/SKILL.md` and follow its task-specific instructions.
5. Resolve tools only through the generated `<REVERSE_SKILL_ROOT>/skills/tool-index.md`; do not register MCP servers or install tools unless the user requested that action.

If the repository is not the current workspace and no local repository path was supplied, explain that this adapter does not bundle a second copy of the router. Ask the user to open or clone `https://github.com/zhaoxuya520/reverse-skill` and then continue from its `RULES.md`.

Do not treat the presence of this plugin, a target name, or a sample path as authorization. Authorization comes from the repository's scope contract.
