# Cybersecurity Skills Router — Kali Linux edition

> This directory is the Kali Linux 2026.1 optimization layer, tuned against Kali 2026.1 (kernel 6.18) released in March 2026.
> The core knowledge base (skills/, CTF-Sandbox-Orchestrator/) is shared with the Windows edition; the Kali-specific README and Bash entry points must cover the Windows core capability names while additionally exposing Kali-native tool/MCP capabilities.  
> The root [README-kali.md](../README-kali.md) is only a short redirect; **this file is authoritative**.

---

## AI: execute immediately after reading

```text
1. Detect the package root (the repository root containing skills/ and kali/)
2. Read kali/RULES-kali.md -> global injection and tool scan
3. bash kali/scripts/refresh-tool-index.sh
4. Share the engagement chain with the main package:
   - skills/MASTER-ROUTING.md (or pwsh skills/scripts/master-route.ps1)
   - skills/scripts/case-init.ps1 -> work/<case>/scope.md
   - ACT against a target only after auth.status=granted + network_profile
   - skills/ops/ (evidence chain / roles / timeline / IDENTITY)
5. Report the configuration result to the user
```

General Agent guidance: see the repository root [README_AI.md](../README_AI.md) (read this file only when Kali is detected).

---

## 0. Relation to the Windows edition (capability-name alignment)

```text
project root/
├── skills/                    # shared: SKILL, routing, MASTER-ROUTING, ops, scripts, field-journal
├── CTF-Sandbox-Orchestrator/  # shared: 40+ CTF sub-skills
├── kali/                      # <- you are here
│   ├── scripts/
│   │   ├── bootstrap-reverse.sh
│   │   ├── refresh-tool-index.sh
│   │   ├── bootstrap-manifest.json
│   │   └── lib/
│   │       └── tool-discovery.sh
│   ├── RULES-kali.md
│   └── README-kali.md
├── RULES.md                   # Windows rules
└── Readme.md                  # Windows documentation
```


### 0.1 Alignment principle

The Kali-specific entry is not a plain copy of the Windows README; it is **the same set of core capability names plus Kali extras**:

- Windows: `skills/scripts/bootstrap-reverse.ps1`
- Kali: `kali/scripts/bootstrap-reverse.sh`
- Plain Linux/macOS: `skills/scripts/bootstrap-reverse.sh`

JEB Pro is a commercial tool the user licenses and installs themselves; Reqable MCP uses the official pinned version of `reqable-mcp-server` but still requires a separate install of the Reqable desktop client.

Kali scripts must cover the core capability names from the Windows manifest, such as `jadx`, `apktool`, `frida`, `jshookmcp`, `xquik-mcp`, `anything-analyzer`, `idapro`, `r2`, `adb`, `ghidra-mcp`, `seclists`, `burpsuite-mcp`, `nmap`, `pentestswarm`; they may additionally support Kali-native tools such as `mcp-kali-server`, `metasploitmcp`, `hexstrike-ai`, `sstimap`, `xsstrike`, `netexec`.

**Shared parts** (no changes needed):
- All `SKILL.md`, `routing.md`, `MASTER-ROUTING.md`
- `skills/ops/` engagement contracts (scope / evidence chain / roles / timeline)
- All `references/` knowledge bases
- `field-journal/` self-evolution mechanism
- All of `CTF-Sandbox-Orchestrator/`
- `docs-generator/`, `diagram-generator/`
- `skills/scripts/case-init.ps1`, `master-route.ps1` (can be invoked via pwsh)

**Kali-specific parts**:
- All scripts are bash (`.sh`)
- Package management goes through `apt`
- Paths follow Linux conventions (`/opt/`, `~/tools/`, `/usr/bin/`)
- Many tools are preinstalled on Kali, so bootstrap logic is much simpler

---

## 1. Kali's inherent advantages

The following tools are **usable out of the box** on Kali 2026.1 (no bootstrap needed):

### Classic preinstalled tools

| Tool | Kali package | Status |
|------|----------|------|
| nmap | nmap | preinstalled |
| sqlmap | sqlmap | preinstalled |
| hashcat | hashcat | preinstalled |
| john | john | preinstalled |
| hydra | hydra | preinstalled |
| metasploit | metasploit-framework | preinstalled |
| gobuster | gobuster | preinstalled |
| ffuf | ffuf | preinstalled |
| radare2 | radare2 | preinstalled |
| binwalk | binwalk | preinstalled |
| frida | python3-frida-tools | preinstalled or pip |
| burpsuite | burpsuite | preinstalled |
| wireshark | wireshark | preinstalled |
| nikto | nikto | preinstalled |
| wfuzz | wfuzz | preinstalled |
| impacket | impacket-scripts | preinstalled |
| netexec | netexec | preinstalled |
| responder | responder | preinstalled |
| aircrack-ng | aircrack-ng | preinstalled |
| bloodhound | bloodhound | installable via apt |
| ghidra | ghidra | installable via apt |

### New tools in Kali 2026.1 (March 2026)

| Tool | Package | Purpose |
|------|------|------|
| AdaptixC2 | adaptixc2 | Post-exploitation and adversary emulation framework |
| Atomic-Operator | atomic-operator | Cross-platform Atomic Red Team test execution |
| Fluxion | fluxion | Wi-Fi security auditing and social engineering |
| GEF | gef | Modern GDB enhancement and debugging framework |
| MetasploitMCP | metasploitmcp | MCP Server interface for Metasploit |
| SSTImap | sstimap | Automated server-side template injection detection and exploitation |
| WPProbe | wpprobe | Fast WordPress plugin enumeration |
| XSStrike | xsstrike | Advanced XSS scanner |

### New tools in Kali 2025.4 (December 2025)

| Tool | Package | Purpose |
|------|------|------|
| evil-winrm-py | evil-winrm-py | Python implementation of WinRM remote command execution |
| hexstrike-ai | hexstrike-ai | AI MCP security automation platform (150+ tools) |
| bpf-linker | bpf-linker | BPF static linker |

### Kali-native MCP tools (key optimization)

| Tool | Package | Purpose | Install |
|------|------|------|------|
| mcp-kali-server | mcp-kali-server | Kali official MCP; AI calls terminal tools directly | `apt install mcp-kali-server` |
| MetasploitMCP | metasploitmcp | Metasploit MCP interface | `apt install metasploitmcp` |
| HexStrike AI | hexstrike-ai | MCP automation over 150+ security tools | `apt install hexstrike-ai` |

> **This is the biggest advantage of the Kali edition over the Windows edition**: three MCP tools install straight from apt, with no manual GitHub/npm/Docker configuration.

That means `bootstrap-reverse.sh` has far less work to do on Kali than the Windows edition.

---

## 2. Quick start

### 2.0 One-shot initialization (recommended for a new system)

```bash
# One-shot configuration for a fresh Kali 2026.1 system (requires root)
sudo bash kali/scripts/quick-setup.sh

# Skip system updates (on a slow network)
sudo bash kali/scripts/quick-setup.sh --skip-update

# Minimal install (skip AD/internal-network tools)
sudo bash kali/scripts/quick-setup.sh --minimal
```

This script automatically performs: system update -> install 2026.1 new tools -> configure native MCP -> install reverse-engineering tools -> refresh index -> print report.

### 2.1 First-time configuration

```bash
# 1. Enter the project root
cd /path/to/cybersecurity-skills-router

# 2. Make the scripts executable
chmod +x kali/scripts/*.sh kali/scripts/lib/*.sh

# 3. Refresh the tool index (detect local tool status)
bash kali/scripts/refresh-tool-index.sh

# 4. View the results
cat skills/tool-index.md
```

### 2.2 Install the Kali-native MCP trio in one go (strongly recommended)

```bash
# Install the Kali official MCP trio
bash kali/scripts/bootstrap-reverse.sh mcp-kali-server metasploitmcp hexstrike-ai

# MCP configuration is written automatically to ~/.claude/mcp.json after install
# If you use Kiro, copy it manually to ~/.kiro/settings/mcp.json
```

### 2.3 Install the 2026.1 new tools

```bash
# Install all new tools at once
bash kali/scripts/bootstrap-reverse.sh adaptixc2 atomic-operator sstimap xsstrike wpprobe fluxion gef

# AD/internal-network penetration suite
bash kali/scripts/bootstrap-reverse.sh coercer evil-winrm-py netexec responder bloodhound certipy
```

### 2.4 Install missing tools

```bash
# Install a single tool
bash kali/scripts/bootstrap-reverse.sh jadx

# Install several tools
bash kali/scripts/bootstrap-reverse.sh jadx apktool frida jshookmcp

# Install and start services
bash kali/scripts/bootstrap-reverse.sh idapro --start-services
```

### 2.5 Let the AI client route automatically

Tell your AI client to read `kali/RULES-kali.md`; it will perform global injection automatically.

---

## 3. Path conventions

| Purpose | Kali path |
|------|----------|
| Tool install directory | `~/tools/` or `/opt/` |
| jadx | `/opt/jadx/` or `~/tools/jadx/` |
| apktool | `/usr/local/bin/apktool` (apt) or `~/tools/apktool/` |
| Ghidra | `/opt/ghidra/` or `~/tools/ghidra/` |
| IDA Pro | `/opt/idapro/` (if a Linux build exists) |
| Android SDK | `~/Android/Sdk/` |
| SecLists | `/usr/share/seclists/` (apt) or `~/tools/SecLists/` |
| Node.js | `/usr/bin/node` (apt/nvm) |
| Python | `/usr/bin/python3` (system default) |
| MCP config | `~/.claude/mcp.json` or `~/.kiro/settings/mcp.json` |

---

## 4. Differences from the Windows edition

| Dimension | Windows edition | Kali edition |
|------|-----------|---------|
| Script language | PowerShell (.ps1) | Bash (.sh) |
| Package management | winget / GitHub Release ZIP | apt / pip / npm / GitHub Release tar.gz |
| Path separator | `\` | `/` |
| Environment variables | `%USERPROFILE%` | `$HOME` |
| Preinstalled tools | Almost none | Large set of security tools preinstalled |
| IDA startup | `start.ps1` | Start the Linux build of IDA manually; the script only registers/checks MCP unless a launcher was added locally |
| MCP config path | `%USERPROFILE%\.claude\mcp.json` | `~/.claude/mcp.json` |
| Port check | `TcpClient` | `nc -z` or `ss` |

---

## 5. Verification checklist

```bash
# ─── Basic commands ───
java -version
python3 --version
pip3 --version
node -v
npx -v

# ─── Reverse-engineering tools ───
jadx --version
apktool --version
adb version
frida --version
r2 -v
gdb --version          # GEF auto-loads

# ─── Penetration tools (preinstalled on Kali) ───
nmap --version
sqlmap --version
hashcat --version
hydra -h | head -1
msfconsole --version
gobuster version
ffuf -V
nuclei -version

# ─── Kali 2026.1 new tools ───
sstimap -h 2>&1 | head -3
xsstrike -h 2>&1 | head -3
wpprobe --help 2>&1 | head -3
coercer -h 2>&1 | head -3
evil-winrm-py -h 2>&1 | head -3

# ─── AD/internal-network tools ───
netexec --help 2>&1 | head -3
responder -h 2>&1 | head -3
certipy --version 2>&1 | head -1

# ─── Kali-native MCP ───
which kali-server-mcp && echo "mcp-kali-server OK"
which metasploitmcp && echo "metasploitmcp OK"
which hexstrike-ai && echo "hexstrike-ai OK"

# ─── Refresh the tool index ───
bash kali/scripts/refresh-tool-index.sh

# ─── Check MCP services (if configured) ───
nc -z 127.0.0.1 5000 && echo "mcp-kali-server OK" || echo "mcp-kali-server offline"
nc -z 127.0.0.1 8085 && echo "metasploitmcp OK" || echo "metasploitmcp offline"
nc -z 127.0.0.1 13337 && echo "IDA MCP OK" || echo "IDA MCP offline"
nc -z 127.0.0.1 23816 && echo "anything-analyzer OK" || echo "anything-analyzer offline"
```

---

## 6. FAQ

### Q: What if Kali's bundled radare2 is too old?

```bash
# Install the latest version from the official source
bash kali/scripts/bootstrap-reverse.sh r2
# The Kali edition prefers apt to install/complete radare2 by default; for the latest version, switch to GitHub/source per the platform docs
```

### Q: I use Parrot OS / BlackArch — does this work?

Yes. The scripts detect whether a command exists and are not tied to a specific distribution. Only the `apt`-based automatic installs may need to become `pacman` (BlackArch).

### Q: How do I set up the Linux build of IDA Pro?

Install IDA to `/opt/idapro/`, then change the `startScript` path for `idapro` in `kali/scripts/bootstrap-manifest.json`.

### Q: I want to use this system on both Windows and Kali

No problem. The `skills/` directory syncs via Git, and `field-journal/` experience is shared by both. The only difference is when running scripts: Windows uses `skills/scripts/*.ps1`, Kali uses `kali/scripts/*.sh`.

