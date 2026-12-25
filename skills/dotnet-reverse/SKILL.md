---
name: dotnet-reverse
description: .NET / C# binary reverse engineering. Use when the target is a .NET assembly (PE header with CLR, .exe/.dll managed programs), C# build output (including NativeAOT), red-team Sharp* tools (Rubeus / SharpHound / SharpHound, etc.), .NET obfuscated programs (ConfuserEx / SmartAssembly / Babel / Eazfuscator), or .NET loaders / info-stealers / packed malware. Prefer dnSpyEx + de4dot; pair with dnSpy MCP when AI needs to operate directly. Not for pure native binaries (use reverse-engineering / ida-reverse).
license: MIT
compatibility: Requires a filesystem-based code agent or CLI with shell access, Windows host preferred (dnSpyEx is a Windows GUI); Linux/macOS can use ILSpy/de4dot CLI + mono/dotnet runtime.
allowed-tools: Bash Read Write Edit Glob Grep Task WebFetch WebSearch
metadata:
  user-invocable: "false"
---

# .NET / C# Reverse Engineering Work Spec

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: confirm the target is .NET managed with DIE/`file`/CLR header (otherwise SWITCH to `ida-reverse/` / `reverse-engineering/`)
2. `NOW`: if obfuscation is suspected → run `de4dot` unpacking first, produce `*-clean.exe`, keep the original sample
3. `NEXT`: dnSpyEx (or dnSpy MCP / `ilspycmd`) static: C# browsing + **IL view** for key decisions
4. `ACT`: dynamic debugging when plaintext/C2 is needed; when changing logic, **IL patch** takes precedence over C# recompilation
5. At the end of the phase give the user a 3–6 item next-step menu (including exporting a report)

## Scope

Prefer this skill when the task falls into the following scenarios:

- Identify and reverse .NET / C# build output (managed PE / .exe / .dll)
- Analyze red-team Sharp* toolchains (Rubeus, SharpHound, SharpShell, etc.)
- Unpack obfuscators ConfuserEx / SmartAssembly / Babel / Eazfuscator / .NET Reactor, etc.
- Reverse the decryption and C2 logic of .NET loaders / info-stealers / RATs
- Patch C# programs (change decisions, change constants, keygen)
- Analyze the pre-IL2CPP Mono/Unity managed layer (note: IL2CPP compiles to native; use `reverse-engineering/` + seed-014)

If the target is a pure native binary (C/C++/Go/Rust built, no CLR), use `reverse-engineering/`, `ida-reverse/`, or `radare2/` instead.

## Core Principles

- **Identify before acting**: first confirm it is a .NET managed program (PE header CLR + `#~` / `#Strings` streams + mscoree `_CorExeMain`), then decide to use dnSpy rather than IDA
- **IL before C#**: dnSpyEx's C# decompiler loses/distorts information (compiler-generated state machines, async/await, yield); key decisions and patches must switch to the **IL editor**, with the C# view only for quick browsing
- **de4dot first**: on encountering an obfuscator, run `de4dot` for a pass before static analysis, otherwise strings/control flow are all mangled
- **MCP integration**: if dnSpy MCP (`dnspy_*` tools) is registered in the environment, prefer the MCP surface for decompile / IL inspection to avoid switching back and forth in the GUI
- **Evidence-based output**: unpacked artifacts, extracted config/C2/keys, and patch diffs must all be written to disk

## Toolchain Mapping

| Capability | Preferred | Notes |
|------|------|------|
| Decompile + debug + patch | **dnSpyEx** | The ace, the only GUI with an IL editor; old dnSpy is unmaintained, use the Ex fork |
| Lightweight CLI / headless decompilation | **ILSpy** (`ilspycmd`) | Good for batch, scripting, Linux/macOS |
| Unpacking | **de4dot** | The default answer for mainstream packers like the ConfuserEx family, SmartAssembly |
| Obfuscator identification | **Detect It Easy (DIE)** / **file** | Determine the packer type before choosing de4dot parameters |
| Programmatic IL manipulation | **dnlib** | Write C# scripts to batch-edit metadata / string decryptors |
| Direct AI operation | **dnSpy MCP** | Tool surface such as `dnspy_decompile` / `dnspy_inspect_il` |

> Prerequisite: install dnSpyEx + de4dot on the Windows host (choco or release); on Linux/macOS use `ilspycmd` + `dotnet runtime`. See the installation matrix in `references/sharp-tools.md`.

## Six-Stage Workflow

### 1. Identify (.NET detection)

Confirm the target is a managed program; do not analyze a native PE as .NET:

```powershell
# Windows
file target.exe                       # "PE32 executable ... for MS Windows" is not enough
# Key: check whether there is a CLR
powershell -c "[System.Reflection.AssemblyName]::GetAssemblyName('target.exe')"
# or
drag it into dnSpyEx directly — if it opens, it is managed

# Generic
strings target.exe | grep -iE "mscoree|_CorExeMain|mscorlib|System\\."
```

**.NET identification markers:**
- PE header `Data Directory[14]` (CLR Runtime Header) is non-zero
- `mscoree.dll` import / `_CorExeMain` entry
- `#~`, `#Strings`, `#US`, `#GUID`, `#Blob` metadata streams
- `mscorlib` / `System.Private.CoreLib` strings

**NativeAOT exception:** compiled to native, no CLR header, but with `System.Private.CoreLib` strings and restructured type metadata — such targets go to `reverse-engineering/` (IDA/r2); this skill only provides identification hints.

### 2. Detect (obfuscator detection)

```powershell
# Quick identification with DIE
diec target.exe                        # Detect It Easy CLI
# or drag into dnSpyEx and see whether class names are mostly garbage / control flow is deformed
```

Common obfuscators → unpacking strategy (details in `references/obfuscators.md`):

| Obfuscator | Characteristics | de4dot handling |
|--------|------|------------|
| ConfuserEx (1.0.0 / 2.x) | `<module>` anti-tamper, control-flow deformation, string encryption | `de4dot target.exe` usually identifies it automatically |
| SmartAssembly | `circular`/`string encoding`, resource compression | `de4dot target.exe` |
| Babel.NET | method body encryption, control flow | `de4dot target.exe` |
| Eazfuscator.NET | string/resource encryption | `de4dot`, some versions need manual work |
| .NET Reactor | anti-tamper + necrobit | `de4dot`, newer versions may fail and need manual work |

### 3. Deobfuscate (unpacking)

```powershell
# de4dot auto-detects most packers by default
de4dot target.exe -o target-clean.exe

# Specify the type (when auto-detection fails)
de4dot --type cfze target.exe          # ConfuserEx
de4dot --type sa target.exe            # SmartAssembly

# Multi-layer obfuscation / de4dot reports unknown
de4dot --detect target.exe             # see what it identifies as
# you may need to patch anti-tamper before de4dot (see references/obfuscators.md)
```

Output: `target-clean.exe`, use it for subsequent analysis. **Keep the original sample** for comparison.

### 4. Static Analyze

Load the unpacked sample in dnSpyEx:

- **C# view**: quickly browse class structure, method signatures, strings (for locating)
- **IL view**: key decisions, encryption logic, and state machines must be read in IL (right click → Edit IL or IL view)
- Find the entry: `Main` / `Startup` / module initializer (`Module .cctor`)
- Find key logic: search for `flag`, `password`, `verify`, `check`, `encrypt`, `http`, `Config`

```text
Locate string → cross-reference → find the method using it → read the decision logic in IL view
```

### 5. Dynamic (dynamic debugging)

dnSpyEx debugger: attach to process / start debugging, set breakpoints on key methods, observe at runtime:
- Decrypted plaintext strings (many obfuscators' strings are only decrypted at runtime)
- C2 addresses, config decryption results
- Exception-driven control flow (anti-debugging often uses `try/catch` to hide the real path)

> .NET dynamic debugging is far friendlier than native — you can directly see object values and string contents. Prefer dynamic over grinding through static.

### 6. Patch (modify as needed)

```text
dnSpyEx → right click method → Edit Method (C#) or Edit IL
  - Change decision: ldc.i4.0 → ldc.i4.1 (false→true)
  - Change constant: edit the string/number directly
  - Remove validation: nop out the whole block
File → Save Module → replace the original file
```

**IL patch reliability > C# patch**: C# recompilation may fail (missing references, syntax errors), while IL editing hardly ever distorts. See `references/common-workflow.md`.

## Trigger Routing

Enter this skill when the user says:
- ".NET / C# binary reverse engineering" / "C# program decompilation"
- "dnSpy analysis" / "dnSpyEx patch"
- "ConfuserEx / SmartAssembly / Babel deobfuscation / unpacking"
- "Sharp* tool analysis" (Rubeus / SharpHound / SharpShell)
- ".NET malware / loader / info-stealer reverse engineering"
- "C# program patch / keygen / modify decision"

## When to Switch Out

- Unity games built with IL2CPP → `reverse-engineering/` + `seed-014_unity-il2cpp-reverse.md` (IL2CPP is native, does not go through dnSpy)
- NativeAOT output → `reverse-engineering/` (same as above, native)
- Pure native PE (no CLR) → `reverse-engineering/` / `ida-reverse/`
- Need to bulk-migrate symbols/functions to another version → `binary-diff/`
- Need to draw attack paths / call-chain diagrams → `diagram-generator/`

## Routing Context

**Upstream entry**: `skills/SKILL.md` (controller), `routing.md`
**Downstream exits**:
- IL2CPP / NativeAOT (native) → `reverse-engineering/`
- Deep native .so/.dll section analysis → `ida-reverse/` / `radare2/`
- Need AI to operate dnSpy directly → register and integrate dnSpy MCP (see `references/sharp-tools.md`)

**Peer modules**:
- `reverse-engineering/languages-compiled.md` (.NET intro points to this module)
- `apk-reverse/` (Xamarin/MAUI Android reverse engineering can switch back to this module to inspect the C# layer)

## Reference Documents

- [references/obfuscators.md](references/obfuscators.md) — detailed ConfuserEx / SmartAssembly / Babel / Eazfuscator / .NET Reactor deobfuscation + anti-tamper bypass
- [references/common-workflow.md](references/common-workflow.md) — full workflow, IL patch reliability, string decryptor extraction, state machine identification
- [references/sharp-tools.md](references/sharp-tools.md) — red-team Sharp* tool analysis, tool installation matrix, dnSpy MCP integration, community resource index

## Task Completion Self-Check

- [ ] Was CLR / managed identity confirmed (or has this skill been SWITCHed out of)?
- [ ] Were obfuscated samples de4dot'd / equivalently unpacked before deep analysis?
- [ ] Was key logic verified in IL view (rather than only reading C# pseudocode)?
- [ ] Were artifacts (clean sample / config / patch diff) written to disk and reproducible?
- [ ] Was a next-step menu or report exit provided?
