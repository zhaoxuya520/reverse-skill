# 2026-07-20 Full bootstrap of a Windows reverse engineering toolchain

## Scenario category

Other / toolchain and environment

## Target overview

Install and verify a reverse engineering toolchain on a Windows 24H2 host covering native, managed, Android, firmware, protocol, forensics, browser, and MCP.

## Full execution chain

1. Read the shared tool-index and reuse already-installed tools first.
2. Run the generic PATH probe and fill gaps with static, dynamic, firmware, and protocol tools.
3. For large files, extract URLs and SHA-256 from the trusted manifest and download directly with aria2 with IPv6 disabled.
4. Create a unified `{user_profile}\Tools\reverse-bin` entry point for portable tools.
5. Build and register Ghidra, IDA, JS, browser traffic, and Burp MCP.
6. Verify tools with real PE/APK/.NET/PYC/WASM/firmware fixtures, not just version commands.
7. Refresh the shared tool-index and emit a formal install report and flow diagram.

## Pitfall log

| Problem | Cause | Fix | Time spent |
|---|---|---|---|
| winget large-file download makes no progress for a long time | Delivery Optimization and the default IPv6 path are unstable | Take the official URL/hash from winget metadata and use `aria2c --disable-ipv6=true` | high |
| anything-analyzer SQLite ABI mismatch | A plain `pnpm rebuild better-sqlite3` builds for the Node ABI, while Electron needs the Electron ABI | Use the project's `pnpm run postinstall` | medium |
| WSL service 1053, system feature missing | The Windows image stripped the WSL, VirtualMachinePlatform, and Hyper-V feature packages | Keep the real Linux command gaps and switch to native Windows tools plus QEMU full-system | medium |
| Dr. Memory version is fine but injection crashes | Windows 11 24H2 build 26100 compatibility issue | Record the upstream issue; use AppVerifier/PageHeap/UMDH/CDB/Frida | medium |
| Codex TOML fails to load | Garbled historical project paths caused missing quotes, invalid escapes, and duplicate keys | Fix only the table-header syntax and validate with `codex mcp list` | low |
| Burp MCP has no tools after registration | The Burp GUI has not loaded the extension; 9876 is not listening | Build a fixed JAR and document the GUI load conditions | low |

## Toolchain findings

- The generic probe ended at 57/64; all 7 gaps are Linux user-space or kernel capabilities.
- Windows SDK Debugging Tools are an important fallback when Dr. Memory is incompatible: CDB, GFlags, UMDH, NTSD, KD.
- MCP must be verified separately for "stdio/HTTP initialization" and "GUI backend online"; successful registration does not mean tools are callable.
- IDA Free can be used for local interactive analysis but cannot replace the idalib/Hex-Rays MCP backend of a legitimate IDA Pro.

## Key code/commands

```powershell
python "{skill_root}\scripts\toolchain_probe.py" --format markdown
aria2c --disable-ipv6=true --max-connection-per-server=16 --split=16 "{official_url}"
powershell -NoProfile -ExecutionPolicy Bypass -File "{package_root}\skills\scripts\refresh-tool-index.ps1"
codex mcp list
cdb -g -G C:\Windows\System32\where.exe cmd
```

## Improvement suggestions for this package

- Add Dr. Memory, CDB, GFlags, UMDH, DTC, SquashFS, flashrom, and Frida Trace to the Windows tool-index catalog.
- Capability state should distinguish `installed`, `bridge-ready`, `backend-online`, `runtime-verified`.
- Add an explicit Linux-only gap note for trimmed Windows images; do not generate same-named fake wrappers.

## Reusable patterns/script snippets

Fixed pattern for large-file downloads: first verify version, URL, and SHA-256 against official package metadata, then download with aria2 with IPv6 disabled; after downloading, verify both the hash and Authenticode (where applicable).

## Evolution actions

- [ ] Updated the routing matrix
- [x] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs
- [x] Added pitfalls entries
- [ ] No update needed

## Environment info

- OS: Windows NT build 26100.4946, 24H2, x64
- Tool versions: see the formal local install report and tool-index
- Target platform/version: native Windows toolchain, also covering Android, Linux/ELF static analysis, and full-system emulation

## Sanitization requirements

This record contains no real targets, credentials, tokens, internal URLs, or usernames; all paths use placeholders.

## Index sync

Updated the stats and the "toolchain and environment" category in `_index.md`.

---
<!-- [community contribution] Local record complete. -->
