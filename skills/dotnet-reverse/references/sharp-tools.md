# Red Team Sharp* Tool Analysis & Tool Install Matrix & dnSpy MCP

## Red Team Sharp* Tool Analysis

Red team tools are widely written in C# (the Sharp* family), and reversing them is a common task: understand detection logic, change signatures, extract embedded config.

### Common Sharp* Tools Quick Reference

| Tool | Function | Reversing focus |
|------|------|-----------|
| **Rubeus** | Kerberos attacks (AS-REP roast / Kerberoast / S4U / pass-the-ticket) | Rubeus's project structure is fixed; look at the `Interop.*` P/Invoke section for native calls |
| **SharpHound** | BloodHound data collector | LDAP query logic, collected attribute sets |
| **SharpShell / SharpWS** | Remote execution, lateral movement | WMI / WinRM calls, command obfuscation |
| **Seatbelt** | Information gathering | Collection item list, decision logic |
| **SharpRoast** | Kerberoasting | Ticket request/parsing |
| **Inveigh / SharpSploit** | MITM / general exploitation framework | Reflective loading, API call chains |

### General Analysis Routine

```text
1. Open in dnSpyEx (usually unobfuscated; a few teams add ConfuserEx)
2. Look at Program.Main or the entry command dispatch (Rubeus uses a switch(command) structure)
3. Find the implementing class/method for the target command
4. Look at the P/Invoke section (Interop.* namespaces) — native API calls live here
5. Extract embedded resources (some tools embed configs/templates)
6. To change signatures (EDR evasion): edit command strings, API calls, string constants
```

### Rubeus Structure Example

Rubeus dispatches by command, one class per subcommand. Finding the Kerberoasting logic:

```text
Entry: Rubeus.CommandLineParser -> parses args
Dispatch: switch(command) -> "kerberoast" -> executes Ask.TGS(...)
P/Invoke: Rubeus.Interop.Lsa* / Native.cs → native Kerberos API
Key call: LsaCallAuthenticationPackage (KERB_RETRIEVE_TKT_REQUEST)
```

Changing signatures (evasion): rename the command string `"kerberoast"` to a custom name, change the `Rubeus` banner string, reorder P/Invoke calls.

### Embedded Config Extraction

Many loaders/tools embed C2, keys, and certificates encrypted in resources or fields:

```powershell
# Inspect Resources (the resource tree) in dnSpyEx
# Or from the command line
powershell -c "[System.Reflection.Assembly]::LoadFile('target.exe').GetManifestResourceNames()"
# Once found, right-click in dnSpyEx -> Extract / Save
```

For config decrypted at runtime → break dynamically at the decryptor's return point and dump the plaintext (see `common-workflow.md`).

---

## Tool Install Matrix

### Windows (preferred; dnSpyEx is a GUI)

```powershell
# Option A: Chocolatey
choco install dnspy ilspy de4dot detect-it-easy

# Option B: download the release manually (recommended; version under your control)
# dnSpyEx:    https://github.com/dnSpyEx/dnSpy/releases
# de4dot:     https://github.com/de4dot/de4dot/releases
# ILSpy:      https://github.com/icsharpcode/ILSpy/releases
# DIE:        https://github.com/horsicq/Detect-It-Easy/releases
# dnlib:      dotnet add package dnlib  (NuGet)
```

### Linux / macOS (no dnSpyEx GUI; use the CLI)

```bash
# ILSpy CLI decompilation
dotnet tool install -g ilspycmd
ilspycmd target.exe -p -o outdir/         # Decompile into a directory

# de4dot cross-platform (needs mono or dotnet)
# Download the de4dot .dll from a release and run it with dotnet
dotnet de4dot.dll target.exe -o target-clean.exe

# dnlib (scripting; needs the dotnet SDK)
dotnet new console -o dnclean && cd dnclean
dotnet add package dnlib

# DIE CLI (diec)
# Linux: install from https://github.com/horsicq/Detect-It-Easy
diec target.exe
```

### .NET Runtime Prerequisite

```bash
# Linux
sudo apt install dotnet-runtime-8.0        # or 6.0/7.0 depending on the target
# macOS
brew install --cask dotnet-sdk
```

> dnSpyEx (with IL editor + debugger) only ships as a Windows GUI. On Linux/macOS, .NET reversing is limited to `ilspycmd` decompilation + `dnlib` script patching; there is no equivalent interactive debugging GUI. When patching is needed, prefer Windows.

---

## dnSpy MCP Integration

Several dnSpy MCP projects exist in the community, exposing dnSpy's decompilation/IL inspection as MCP tools the AI can call directly — fully consistent with reverse-skill's MCP philosophy.

### Mainstream dnSpy MCP Projects

| Project | Traits | Fit |
|------|------|------|
| **soufianetahiri/dnspy-mcp** | Core MCP server, exposes decompile, IL inspection and other tools | Claude Code / Cursor |
| **AgentSmithers/DnSpy-MCPserver-Extension** | Runs as a dnSpyEx extension, deeply integrated with the GUI | Loaded inside dnSpyEx |
| **malwarecakefactory/dnspy-mcp-extension** | 33 tools covering the full triage → deobfuscation flow | End-to-end automation |

### Registering in the Claude MCP Config

After installing the dnSpyEx extension per the project README, register it in `~/.claude/mcp.json` (exact command/args per the project README):

```json
{
  "mcpServers": {
    "dnspy": {
      "command": "dotnet",
      "args": ["path/to/dnspy-mcp.dll"]
    }
  }
}
```

After registration, this skill's AI integration path: the user says "analyze this .NET" → route to `dotnet-reverse/` → prefer the `dnspy_decompile` / `dnspy_inspect_il` tool surface → fall back to the GUI if that fails.

> dnSpy MCP is not a built-in reverse-skill bootstrap capability; the user must install the extension per the project README and register it manually. Consider adding it to `bootstrap-manifest.json` later.

---

## Community Resource Index

### Strongly Recommended

- **Washi's blog** — .NET reversing expert: https://blog.washi.dev/posts/misconceptions-about-dotnet/
  - Core view: **do not over-rely on dnSpy's C# decompiler; get familiar with the IL editor** (consistent with this project's IL-first principle)
- **dnSpyEx** — the actively maintained dnSpy fork: https://github.com/dnSpyEx/dnSpy
- **de4dot** — .NET deobfuscation: https://github.com/de4dot/de4dot
- **dnlib** — metadata programming: https://github.com/dnlib/dnlib

### Hands-on Tutorials

- Medium "De-obfuscating and reversing a .NET/C# spyware" — hands-on dnSpy + de4dot deobfuscation of an info-stealer
- YouTube "dnSpy Patch .NET EXEs & DLLs" — step-by-step patching + keygen
- Kanxue forum .NET reverse engineering board — search ".net reverse engineering" / "dnSpy" / "ConfuserEx" for many hands-on posts, Nuitka reversing, and AV evasion discussion
- Guided Hacking "Top 5 .NET Reverse Engineering Tools" — dnSpy still ranks first
- StackExchange / Reverse Engineering — advanced questions such as `DynamicMethod` debugging

### Existing .NET Resources in This Repo (Cross-references)

- `reverse-engineering/tools.md` `.NET Analysis` section — dnSpy/ILSpy tool quick reference + the Codegate 2013 two-stage XOR+AES-CBC pattern
- `reverse-engineering/field-notes.md` `.NET` section — tool notes
- `reverse-engineering/awesome-re-resources.md` — de4dot listed
- `field-journal/seed-014_unity-il2cpp-reverse.md` — Unity IL2CPP (native side, complementary to the .NET managed layer)

In-depth .NET reversing content converges in this module; `reverse-engineering/` keeps only the quick-reference index.
