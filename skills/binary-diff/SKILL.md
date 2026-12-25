---
name: binary-diff
description: |
  Cross-version symbol migration and binary diffing. Use when you have symbols or reverse engineering results from an old version and need to migrate them to a new version quickly.
  Applies to: deriving symbols for a kernel build with no PDB from an older build, bulk migrating function names after a program update, and quickly locating new offsets after an application update.
  Core method: structured diffing with an LLM, programmatic input and output, extremely low cost (200 functions ~1 CNY).
  Trigger keywords: symbol migration, bindiff, cross-version, missing PDB, function offset migration, symbol migration, binary diff, version comparison.
---

# Cross-Version Symbol Migration (Binary Diff)

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: Read `../field-journal/precedent-reverse.md` — confirm that this skill's operations are authorized routine operations
2. `NOW`: Confirm whether the current task matches this skill's scope
3. `NEXT`: Read `../tool-index.md` and validate tool availability and actual paths
4. `NEXT`: Call bootstrap when a tool is missing; do not guess paths
5. `ACT`: Enter step one of "Workflow" and execute; do not stop at confirmation

## Scope

Use this skill when the task matches one of these scenarios:

1. **Kernel/driver has no PDB** — you have symbols for an older ntoskrnl.exe, the new build's PDB was pulled by Microsoft, and you need to derive non-exported function addresses in the new build from the old symbols
2. **Symbol migration after a program update** — you reversed a program before, it has been updated, you do not want to reverse it again, and you migrate the old results in bulk
3. **Protection mechanism update** — you have complete results for the old build and need to quickly locate the same functions at new offsets in the new build
4. **Any "old build has symbols + new build does not" binary comparison scenario**

### Division of Labor with Other Skills

| Scenario | Use |
|------|--------|
| Reverse a binary from scratch | `ida-reverse/` or `radare2/` |
| Old results exist, migrate to a new build | **this skill** |
| Compare two completely unrelated binaries | BinDiff / Diaphora (traditional tools) |

### Core Advantages

Compared with traditional approaches:

| Approach | Cost for 200 functions | Time | Accuracy |
|------|--------------|------|--------|
| Manually open two IDA windows and compare | Free but soul-crushing | Hours | High |
| BinDiff automatic matching | Free | Fast | Medium (fails when structure changes a lot) |
| Hand everything to an agent (CC/Codex) | 50-100 CNY | Slow | High |
| **This skill (LLM batch comparison)** | **~1 CNY** | **~10 s/function** | **High** |

## Core Principle

```text
Old function (has symbols)          Same function in new build (no symbols)
    ↓                              ↓
Export disassembly + pseudocode  Export disassembly + pseudocode
    ↓                              ↓
    └──────── LLM structured diff ────────┘
                    ↓
         Output YAML (symbol mapping table)
                    ↓
         Programmatic parsing → bulk apply to the new IDB
```

Key points:
- The prompt is a fixed template, filled programmatically
- Input and output formats are fixed and parsed programmatically
- The LLM only does one step: "look at two code snippets and find the correspondence"
- Time cost and token cost are extremely low

## Prompt Template

### Standard Comparison Prompt

```text
I have disassembly outputs and procedure code of the same function.

This is the function for reference:

**Disassembly for Reference**
```c
{disasm_for_reference}
```

**Procedure code for Reference**
```c
{procedure_for_reference}
```

This is the function you need to reverse-engineering:

**Disassembly to reverse-engineering**
```c
{disasm_code}
```

**Procedure code to reverse-engineering**
```c
{procedure}
```

What you need to do is to collect all references to "{symbol_name_list}" in the function you need to reverse-engineering and output those references as YAML.

Example:
```yaml
found_vcall: # This is for indirect call to virtual function or virtual function pointer fetching.
  - insn_va: '0x180777700' # Always be the instruction with displacement offset
    insn_disasm: call [rax+68h] # Always be the instruction with displacement offset
    vfunc_offset: '0x68'
    func_name: ILoopMode_OnLoopActivate
  - insn_va: '0x180777778' # Always be the instruction with displacement offset
    insn_disasm: mov rax, [rax+80h] # Always be the instruction with displacement offset
    vfunc_offset: '0x80'
    func_name: INetworkMessages_GetNetworkGroupCount

found_call: # This is for direct call to non-virtual regular function.
  - insn_va: '0x180888800'
    insn_disasm: call sub_180999900
    func_name: CLoopMode_RegisterEventMapInternal
  - insn_va: '0x180888880'
    insn_disasm: call sub_180555500
    func_name: CLoopMode_SetSystemState

found_funcptr: # This is for non-virtual regular function pointer.
  - insn_va: '0x180666600' # Must load/reference the function pointer target address
    insn_disasm: lea rdx, sub_15BC910 # Must load/reference the function pointer target address
    funcptr_name: CLoopMode_OnClientPollNetworking

found_gv: # This is for reference to global variable.
  - insn_va: '0x180444400'
    insn_disasm: mov rcx, cs:qword_180666600 # Must load/reference the global variable
    gv_name: g_pNetworkMessages
  - insn_va: '0x180333300'
    insn_disasm: lea rax, unk_180222200 # Must load/reference the global variable
    gv_name: s_EventManager

found_struct_offset: # This is for reference to struct offset. NOTE THAT virtual function pointer should not be here! virtual function pointer should ALWAYS be in found_vcall !
  - insn_va: '0x1801BA12A' # Always be the instruction with displacement offset
    insn_disasm: mov rcx, [r14+58h] # Always be the instruction with displacement offset
    offset: '0x58'
    size: 8
    struct_name: CResourceService
    member_name: m_pEntitySystem
```

If nothing found, output an empty YAML. DO NOT output anything other than the desired YAML. DO NOT collect unrelated symbols.
```

### Variable Reference

| Variable | Source | Description |
|------|------|------|
| `{disasm_for_reference}` | Old-build IDA export | Disassembly with symbols |
| `{procedure_for_reference}` | Old-build IDA export | Pseudocode with symbols |
| `{disasm_code}` | New-build IDA export | Disassembly without symbols |
| `{procedure}` | New-build IDA export | Pseudocode without symbols |
| `{symbol_name_list}` | Extracted from the old build | Symbols to locate in the new build |

## Workflow

### Full Process

```text
Step 1: Prepare data
  - Load the old binary into IDA (has PDB/symbols)
  - Load the new binary into IDA (no symbols)
  - Find anchor functions that exist in both versions (exports, string references, etc.)

Step 2: Bulk export
  - From the old build: export anchor function disassembly + pseudocode (with symbol names)
  - From the new build: export the same anchor function disassembly + pseudocode (without symbol names)

Step 3: LLM comparison
  - Fill the prompt template with the data
  - Call the LLM API (recommended: deepseek for cheap volume, switch to gpt for huge functions)
  - Parse the returned YAML

Step 4: Apply results
  - Bulk apply the symbol mappings from the YAML to the new IDB
  - Rename in bulk with idapro_rename or an IDAPython script

Step 5: Iterate
  - Functions migrated in the first round become new anchors
  - Step into those functions and keep comparing their internal calls
  - Repeat until all target functions are covered
```

### Anchor Selection Strategy

| Anchor type | Reliability | Description |
|---------|--------|------|
| Export functions | Highest | Name unchanged, address may change |
| String references | High | String content unchanged, reference site may change |
| Constants/magic numbers | Medium | Characteristic value unchanged |
| Code patterns | Medium | Function structure similar but all addresses change |

### Batch Processing Guidance

- Compare 1 function at a time (avoid context explosion)
- Use deepseek for medium functions (<200 lines)
- Switch to gpt-4o or claude for huge functions (>500 lines)
- Call concurrently for speed (10-20 concurrent)
- Cache results to avoid repeated calls

## Output Format

### The 5 Symbol Types in YAML Output

| Type | Meaning | Key fields |
|------|------|---------|
| `found_vcall` | Virtual function call (indirect call) | `vfunc_offset`, `func_name` |
| `found_call` | Direct function call | `insn_va`, `func_name` |
| `found_funcptr` | Function pointer reference | `insn_va`, `funcptr_name` |
| `found_gv` | Global variable reference | `insn_va`, `gv_name` |
| `found_struct_offset` | Struct offset reference | `offset`, `struct_name`, `member_name` |

### Actions Applied After Parsing

```text
found_call → idapro_rename(addr=call_target, name=func_name)
found_vcall → idapro_set_comments(addr=insn_va, comment="vcall: {func_name} @ +{offset}")
found_funcptr → idapro_rename(addr=funcptr_target, name=funcptr_name)
found_gv → idapro_rename(addr=gv_addr, name=gv_name)
found_struct_offset → idapro_set_comments(addr=insn_va, comment="{struct_name}.{member_name}")
```

## Typical Scenarios

### Scenario 1: ntoskrnl.exe Has No PDB

```text
Have: ntoskrnl.exe 10.0.26100.2000 + full PDB
Target: ntoskrnl.exe 10.0.26100.2605 (PDB pulled)
Need: locate the new address of PspSetCreateProcessNotifyRoutine

Steps:
1. Load both builds into IDA
2. Find the export PsSetCreateProcessNotifyRoutine (present in both builds)
3. In the old build it calls PspSetCreateProcessNotifyRoutine (has symbol)
4. In the new build it calls sub_140822108 (no symbol)
5. The LLM immediately sees: sub_140822108 = PspSetCreateProcessNotifyRoutine
6. Apply in bulk
```

### Scenario 2: Migration After an Application Update

```text
Have: complete reverse engineering results for target.exe v1.0 (200+ functions named)
Target: target.exe v1.1 (all symbols lost)
Need: bulk migrate 200 function names

Steps:
1. Export disassembly + pseudocode for all named functions from the old build
2. Find corresponding anchors in the new build via exports/strings
3. Run LLM comparisons in bulk
4. Parse the YAML and rename in bulk
5. Iterate deeper
```

## LLM Selection Guidance

| Model | Suited for | Cost | Speed |
|------|---------|------|------|
| DeepSeek V3 | Small and medium functions (<200 lines), batch processing | Very low | Fast |
| GPT-4o | Huge functions, complex control flow | Medium | Fast |
| Claude Sonnet | Medium and large functions needing reasoning | Medium | Fast |
| Claude Opus | Very complex functions needing deep understanding | High | Slow |

Recommended strategy: DeepSeek by default; escalate automatically when context overflows or results are inaccurate.

## Caveats

- **Do not throw the whole binary at the LLM** — compare one function at a time
- **Anchors must be reliable** — if an anchor itself is wrong, everything downstream is wasted
- **Spot-check results manually** — the LLM is not 100% accurate; verify critical symbols
- **Cache intermediate results** — avoid wasting tokens on repeated calls
- **Watch context limits** — huge functions (>1000 lines of disassembly) need splitting or a large-context model

---

## On-Demand Bootstrap

### Tool Dependencies

| Tool | Purpose | Auto-installable |
|------|------|-----------|
| IDA Pro | Export disassembly/pseudocode | ✗ (commercial software) |
| Python | Script execution, API calls | ✓ |
| PyYAML | Parse the YAML returned by the LLM | ✓ (pip install pyyaml) |
| LLM API | Perform comparisons | Requires an API key |

### Notes

The core of this skill does not depend on heavy tool installation; it mainly relies on:
- IDA Pro already present (managed through the `ida-reverse/` skill)
- Python + requests/httpx (to call the API)
- An LLM API endpoint

---

## Routing Context

**Upstream entry**: `skills/SKILL.md` (master control), `routing.md`
**Trigger conditions**: old symbols/reverse engineering results exist and must be migrated to a new build
**Downstream exits**:
- Need to open the binary first → `ida-reverse/`
- Need quick reconnaissance to confirm version differences → `radare2/`

**Peer modules**: `ida-reverse/` (both data export and symbol application go through IDA)


## Task Completion Self-Check (MUST pass before claiming completion)

- [ ] Did I execute every step of the workflow (rather than only reading it)?
- [ ] Did I use real tool paths based on `tool-index`?
- [ ] Did I produce reproducible evidence (commands/scripts/screenshots/reports)?
- [ ] Did I complete and write back the Checklist items required by RULES?
