---
name: radare2
description: |
  Use this skill whenever the user wants to analyze binaries with radare2/r2 from the command line, including reverse engineering, disassembly, function analysis, strings/import inspection, patching, binary diffing, hex inspection, or r2 scripting. Also use it when the user mentions PE/ELF/Mach-O/DEX/WASM files together with CLI analysis, `rabin2`, `rasm2`, `radiff2`, `r2pipe`, or asks for radare2 command help on Windows/Linux/macOS.
---

# radare2

A binary analysis skill for the `radare2` CLI. The focus is recon, analysis, locating code, exporting results, and light modification directly from the command line, with no GUI dependency.

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-reverse.md` — confirm that this skill's actions are authorized routine work
2. `NOW`: confirm whether the current task falls inside this skill's scope
3. `NEXT`: read `../tool-index.md` and verify tool availability and real paths
4. `NEXT`: when a tool is missing, call bootstrap; never guess paths
5. `ACT`: enter the first workflow step and execute it; do not stop at acknowledgment

## Scope

Prefer this skill when the user intends to:

- Analyze `exe`, `dll`, `so`, `elf`, `apk`, `dex`, `wasm`, or similar files with `r2` / `radare2`
- Ask how to use `rabin2`, `rasm2`, `radiff2`, `rahash2`, `rax2`
- Disassemble, view functions, view strings, view imports/exports, look up cross-references, or patch from the CLI
- Write `radare2` batch commands, `-c` automation commands, or `r2pipe` scripts

If the user explicitly wants GUI reverse engineering, Hex-Rays-style pseudocode, or an IDA workflow, prefer `ida-reverse`. For web JS reverse engineering, prefer `reverse-engineering`.

## Confirm the environment first

Do not assume `r2` is available. Check first:

```powershell
r2 -v
rabin2 -v
```

If it is not installed, check the common install locations or suggest installing it.

Common Windows executables:

- `radare2.exe`
- `rabin2.exe`
- `rasm2.exe`
- `radiff2.exe`
- `rahash2.exe`
- `rax2.exe`
- `r2pm.exe`

## Bundled resources

This skill ships two resources. Reuse them instead of assembling a fresh set of duplicate commands each time.

### `scripts/recon.ps1`

The standard recon script, suitable for a first-pass overview. It emits:

- Basic information
- Sections
- Imports
- Exports
- Strings
- An optional `r2 -A` auto-analysis summary

Invocation:

```powershell
powershell -File "<skill-root>\radare2\scripts\recon.ps1" -TargetPath "C:\path\to\sample.exe"
```

To include `r2` auto-analysis:

```powershell
powershell -File "<skill-root>\radare2\scripts\recon.ps1" -TargetPath "C:\path\to\sample.exe" -RunAnalysis
```

### `references/cheatsheet.md`

When you need more command detail, common scenario templates, or a quick syntax refresher, read this cheatsheet instead of guessing from memory.

## Known behavior

### Occasional `.sdb`-missing warnings on Windows

During `rabin2` recon, some PE files emit warnings such as:

```text
ERROR: Cannot find ...\share\format\dll\*.sdb
```

If the main output still returns normally, this usually does not affect basic recon conclusions; keep analyzing. Do not treat such incidental warnings as analysis failure.

## Ground rules

### 1. Recon first, then dig

Do not start with full auto-analysis. Use lightweight commands to confirm file type, architecture, entry point, strings, and the import table first, then decide whether to run `aaa`, `aaaa`, or targeted analysis.

### 2. Prefer the minimal sufficient command

`radare2` has a huge command surface; users usually need the shortest path:

- File info: `rabin2 -I`
- Strings: `rabin2 -z`
- Imports/exports: `rabin2 -i` / `rabin2 -E`
- Interactive analysis: `r2 <file>`, then targeted commands

### 3. Be careful before modifying

If the user wants to patch a binary:

- Open read-only by default: `r2 <file>`
- Use write mode only when modification is clearly required: `r2 -w <file>` or `oo+` inside the session
- State the risk before modifying so the original file is never overwritten by accident

## Common workflows

## Workflow 1: quick recon

Suitable right after receiving a binary.

### Hard gate (MUST — workflow 2 and later are forbidden until this passes)

For PE/ELF/Mach-O and other binaries with an import table, you **MUST** finish the import-table check and record it as Evidence before any function-level analysis or dynamic step:

1. Run `rabin2 -i <sample>` (or read the imports section of the `recon.ps1` output); for DLL/SYS you MUST additionally run `rabin2 -E` and record `E-exports`
2. Write the full/classified import-table result into Evidence (suggested id: `E-imports` or `E-triage-imports`), containing at least:
   - The reproduction command (`repro_command`)
   - A summary of key import categories: network / file / crypto / process injection / registry / other suspicious APIs
   - If the import table is empty, fails to parse, or the tool errors: you MUST still record the failure symptom and raw output as Evidence; **never skip silently**
   - An import table that looks "too clean" (only baseline DLLs): MUST note suspected dynamic loading, SHOULD move to dynamic API capture
3. .NET and similar with no classic IAT: MUST use an equivalent anchor (dnSpy/IL/metadata summary) into the same Evidence semantic slot; skipping is forbidden
4. IAT repair on packed samples: use ImportREC (or equivalent) for x86 and Scylla (or equivalent) for x64. A failed repair MUST be recorded as `E-iat-repair-fail` and then move to dynamic API breakpoints; **never** grind indefinitely on a static IAT (see `reverse-engineering/references/re-agent-workflow.md` §1.2)
5. When the user explicitly asks to "redo the import-table check / re-check the import table / redo the IAT": you MUST redo the named step itself (when blocked, go through the feasibility gate first: state the preconditions and ask for confirmation; if forced, mark quality=unreadable); **never** substitute an unrelated step and claim completion

Before that import-table (or legitimate equivalent anchor / IAT-failure bypass) Evidence is recorded: you MUST NOT claim "basic recon complete", and MUST NOT present deep conclusions from workflow 2+.

Prefer running the bundled script:

```powershell
powershell -File "<skill-root>\radare2\scripts\recon.ps1" -TargetPath "sample.exe"
```

If you only need the manual minimal commands:

```powershell
rabin2 -I sample.exe
rabin2 -z sample.exe
rabin2 -i sample.exe
rabin2 -E sample.exe
```

What to look at:

- File format, bitness, architecture, platform
- Entry point address
- Suspicious strings: URLs, paths, error messages, registry, command-line arguments
- Imported functions: network, file, crypto, process injection, registry operations (**MUST record Evidence, see the hard gate above**)

## Workflow 2: interactive function analysis

```powershell
r2 sample.exe
```

Useful commands once inside:

```text
aaa          # standard auto-analysis
afl          # list functions
iz           # list strings
iS           # list sections
is           # list symbols
s entry0     # jump to the entry point
pdf          # disassemble the current function
VV           # enter visual mode (if the terminal supports it)
q            # quit
```

Notes:

- Prefer `aaa` by default; do not start with the heavier `aaaa`
- If the sample is large or analysis is slow, analyze around the entry point first and expand manually

## Workflow 3: locate main / key logic

```text
afl~main
afl~sym.
iz~http
iz~error
axt <addr>
```

Approach:

- Start from `main`, the entry point, and string references
- Use `axt` to find who references a given string or address
- Once the referencing site is found, `s <addr>` then `pdf`

## Workflow 4: hex and memory inspection

```text
px 64        # 64 bytes of hex from the current address
pd 20        # disassemble 20 instructions
psz          # read the string at the current address
pxa          # friendlier hex view
```

## Workflow 5: binary patching

Only when the user explicitly asks to modify the file:

```powershell
r2 -w sample.exe
```

Inside, for example:

```text
s 0x401000
wa nop
wa jmp 0x401050
wq
```

Common writes:

- `wa <asm>`: write assembly
- `wx <hex>`: write raw bytes
- `wq`: write and quit

Back up the original file first. If the user did not mention a backup, at least remind them once.

## Workflow 6: non-interactive automation

For one-shot output:

```powershell
r2 -A -q -c "afl;iz;ii;q" sample.exe
```

Common flags:

- `-A`: auto-analyze at startup
- `-q`: quiet mode
- `-c`: execute a command string

If there are many commands, order them readably instead of packing an unmaintainable mega-string.

Better: run the bundled recon script first, then decide whether custom commands are needed.

## Common sub-tools

### `rabin2`

For static information extraction:

```powershell
rabin2 -I sample.exe   # basic info
rabin2 -S sample.exe   # sections
rabin2 -s sample.exe   # symbols
rabin2 -i sample.exe   # imports
rabin2 -E sample.exe   # exports
rabin2 -z sample.exe   # strings
rabin2 -zz sample.exe  # more detailed strings
```

### `rasm2`

For quick assembly/disassembly:

```powershell
rasm2 -d "9090"
rasm2 -a x86 -b 64 "xor eax, eax"
```

### `radiff2`

For comparing two binaries:

```powershell
radiff2 old.exe new.exe
radiff2 -C old.exe new.exe
```

### `rahash2`

For hashing:

```powershell
rahash2 -a md5 sample.exe
rahash2 -a sha256 sample.exe
```

### `rax2`

For radix and encoding conversion:

```powershell
rax2 0x401000
rax2 4198400
rax2 -s hello
```

## Recommended analysis order

For an unknown sample, work in this order:

1. `rabin2 -I` for format, architecture, entry point
2. `rabin2 -z` for strings
3. `rabin2 -i` for imported functions — **MUST + Evidence (hard gate, see workflow 1)**
4. If interactive analysis is needed, enter `r2` (only after the step-3 Evidence is recorded)
5. `aaa` first, then `afl` / `iz` / `pdf`
6. Locate key functions progressively through string references, imported calls, and the entry flow

The benefit is low noise and fast orientation. Step 3 is not an optional optimization; it is the hard gate before digging deeper.

## Windows notes

- Quote commands correctly when paths contain spaces
- If `r2` is not found in the current terminal, `PATH` may have just been updated; open a new terminal and retry
- Some samples need administrator rights to read, but do not escalate proactively unless the user explicitly needs it
- Confirm user intent before dynamic debugging of a suspicious sample, to avoid accidental damage

## Output style

When the user wants actual analysis rather than just commands:

- Start with a recon summary
- Then list the key evidence: strings, imports, functions, addresses
- Finish with next-step suggestions or continue the deeper analysis

Do not just list commands without explaining why.

## Typical requests

### Example 1: analyze an exe

User: `Tell me what this exe does, radare2 is fine`

Handling:

1. Start with `rabin2 -I/-z/-i`
2. Decide whether `r2` is needed
3. Use `aaa`, `afl`, `pdf` to dig into the entry point and key string references

### Example 2: find where a string is used

User: `Which function triggers this error string`

Handling:

1. Use `iz~keyword` to find the string address
2. Use `axt <addr>` to find references
3. Jump to the reference with `s <addr>`, then `pdf`

### Example 3: flip a jump

User: `Change this jne to je`

Handling:

1. Confirm the target address first
2. Explicitly state that write mode is required
3. Use `wa je <target>` or `wx` directly
4. Disassemble again to verify after the change

## Things to avoid

- Do not treat `radare2` as a tool with only the `aaa` command
- Do not open the user's file in write mode without stating the risk
- Do not draw conclusions before basic recon
- **Never skip the import-table check** (`rabin2 -i` / recon imports): without recorded Evidence you must not proceed; when the user asks to redo imports, never substitute other steps
- **Never grind statically after IAT repair fails**: record `E-iat-repair-fail` and go dynamic; never use ImportREC alone on 64-bit samples
- Do not misroute web JS reverse engineering to this skill; that is `reverse-engineering` territory

## References

- Command cheatsheet: `references/cheatsheet.md`
- Standard recon script: `scripts/recon.ps1`

## The radare2-skills ecosystem

The radare2-skills project (radareorg/radare2-skills) provides a fuller set of ecosystem tools and workflows:

- **r2xsql**: SQL queries over binary imports / strings / functions
- **r2mcp / r2http**: MCP tooling and a stateful HTTP command channel
- **radius2**: symbolic execution and symbolic dynamic analysis
- **r2pm**: plugin management and extensions
- **decompiler plugins**: the radare2 plugin mechanism

**Usage strategy**:
- When the user mentions `r2xsql`, `r2mcp`, `r2http`, `radius2`, `r2pm`, `rabin2`, `rasm2`, `radiff2`, `rahash2`, or `rax2`, route to this skill (radare2/SKILL.md) first
- These tools are ecosystem accelerators only; they **cannot bypass**: the authorization gate, `tool-index` validation, Evidence import, or write-mode confirmation
- Give a minimal reproducible command example:
  - `r2xsql -s <file> -q "SELECT ..."`
  - `curl.exe -sS --data-binary 'aaa' http://127.0.0.1:9393/cmd`
  - `radius2 -p <binary> ...`
  - `r2pm -ci <plugin>`

This skill keeps its existing hard gates and evidence-chain integrity; skipping any authorization or Evidence step is not allowed.

---

## Routing Context

**Upstream entry**: `skills/SKILL.md` (master control), `routing.md`
**Upstream alternative**: `ida-reverse/` (escalate to IDA when decompilation/pseudocode is needed)
**Downstream exits**:
- Dynamic analysis needed → `reverse-engineering/tools-dynamic.md` (Frida/GDB)
- Deep decompilation needed → `ida-reverse/`
- After PAT finds an interesting string and cross-references are needed → `ida-reverse/` (IDA's xref is stronger)

**Peer related modules**: `ida-reverse/` (complementary: r2 recon is fast, IDA decompilation is deep)

## On-Demand Bootstrap

This skill's entry script is wired into the unified bootstrap system. When radare2 is missing it does not fail immediately but attempts an automatic install.

### Automation capability boundaries

| Tool | Auto-installable | Install method | Notes |
|------|-----------|---------|------|
| r2 | ✓ | GitHub Release ZIP (w64) | Automatically downloaded and extracted to `%USERPROFILE%\Tools\radare2\` |
| rabin2 | ✓ | Same as above (included in the radare2 distribution) | — |
| rasm2 | ✓ | Same as above | — |
| radiff2 | ✓ | Same as above | — |
| rahash2 | ✓ | Same as above | — |
| rax2 | ✓ | Same as above | — |

### Bootstrap trigger points

- `scripts/recon.ps1`: automatically calls `bootstrap-reverse.ps1` when `rabin2` or `r2` is missing

### When bootstrap fails

If the automatic install fails (no network, GitHub API rate limiting, etc.), the script raises an explicit error with a manual install link.

Manual install: download `radare2-*-w64.zip` from https://github.com/radareorg/radare2/releases, extract it to `%USERPROFILE%\Tools\radare2\`, and make sure the `bin\` directory is on PATH.


## Task Completion Self-Check (MUST pass before claiming completion)

- [ ] Did I execute every step in the workflow (rather than only reading it)?
- [ ] Has the import-table check been executed and written into Evidence (E-imports / E-triage-imports or the .NET equivalent)? Does DLL/SYS include E-exports?
- [ ] Was a failed IAT repair recorded as E-iat-repair-fail and moved to dynamic? Do redo requests return to the same step?
- [ ] Did I use real tool paths based on `tool-index`?
- [ ] Did I produce reproducible evidence (commands/scripts/screenshots/reports)?
- [ ] Did I complete and write back the Checklist items required by RULES?
