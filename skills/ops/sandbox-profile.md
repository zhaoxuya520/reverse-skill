# Optional Sandbox Tool Profile (vs bootstrap-manifest)

> Z3r0's default image is well-stocked; reverse-skill **bundles no image** and uses this table for "coverage comparison" and optional Docker suggestions.

## Capabilities reverse-skill can bootstrap automatically

Source: `skills/scripts/bootstrap-manifest.json` (the file is authoritative):

| Capability | Typical scenario |
|------|----------|
| jadx / apktool / adb / frida / frida-ps | Android |
| r2 / rabin2 | Binary CLI |
| idalib-mcp / idapro | IDA MCP |
| jeb-pro | Commercial Android / ARM decompiler (manual license install) |
| jshookmcp / reqable-mcp / anything-analyzer / agent-browser | Web/JS/capture/browser |
| ghidra-mcp | Ghidra |
| nmap / seclists / proxycat / burpsuite-mcp / pentestswarm | Penetration |
| binwalk / pwntools / yara | Firmware/pwn/malware |

```powershell
powershell -File skills\scripts\bootstrap-reverse.ps1 -Capability @('jadx','nmap','yara') -StartServices
powershell -File skills\scripts\refresh-tool-index.ps1
```

## Common in Z3r0 sandboxes but not auto-installed by this package's manifest

| Tool | reverse-skill strategy |
|------|-------------------|
| subfinder / amass / httpx / ffuf / nuclei / sqlmap | Documented install / Kali scripts / external MCP; **do not pretend bootstrap already has it** |
| Full Ghidra GUI | ghidra-mcp capability + manual plugin steps |
| gdb / pwndbg | Manual per platform docs; pwntools can be bootstrapped |
| hydra / hashcat | Manual or Kali |
| JEB Pro | Manual install after the user holds a license; third-party MCP bridges must complete supply-chain review first |
| Reqable desktop client | User installs manually; `reqable-mcp` only registers the official pinned version of the MCP runtime |
| SecLists | seclists capability |

## Recommended "lightweight Docker engagement" profile (optional, non-dependency)

Only when the user **themselves** has Docker and an authorized lab:

```text
Minimal: nmap + nuclei + sqlmap container or a pentestMCP-style image
Mobile: jadx + apktool + frida on the host
Reverse: host IDA/r2 + tool-index
```

**MUST NOT** require the user to install Z3r0 to use reverse-skill.

## network_profile interaction

Scanning inside the sandbox is still bound by the case `scope.md` `network_profile`:

- `offline` → do not start outbound scanning containers  
- `authorized_target_only` → containers may only hit in_scope  
