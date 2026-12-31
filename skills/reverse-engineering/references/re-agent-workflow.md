# RE Agent Workflow Gates (Static ↔ Dynamic)

> Inspired by: binary-re phase breakdown, community RE skills (Frida/r2/Ghidra/IDA loops), Cerberus triple loop (static/dynamic/instrumentation)  
> Issue #65 increments: IAT repair iron rule, six-phase mapping, .NET/DLL·SYS equivalent paths; user-instruction Feasibility gate; bypass patches 6–10; anti-debug/obfuscation Recipe A–T; non-PE multi-format Recipe U–AV (2026-08-12)  
> Applies to: `reverse-engineering/`, `ida-reverse/`, `radare2/`, `malware-analysis/`, and handoff with the cre role

## 0. Startup

```text
□ scope.md: offline sample path or authorized device/lab target
□ tool-index: actual paths for file/strings/r2/ida/frida etc.
□ Role: cre (ops/role-map)
```

## 0.1 Transition handoff (decision delta)

Full case context is not re-injected between phases. `scope.md` / `workitems.md` / Evidence remain authoritative; `timeline.md` carries only the transition delta:

1. At the end of a stage/turn write only the `decision_delta` that actually changes subsequent actions; write `[]` when nothing changed.
2. Unchanged route/auth/scope/network profile/tool state/hypothesis go only into `carry_forward_refs`; the consumer reads them via the reference and does not re-serialize / emit them.
3. `decision_delta` is not the full state; the consumer must first inherit the refs, then apply the delta.
4. Stop at the next-step menu only when two or more evidence-supported branches lead to different next actions; deterministic gates advance directly.

Example: when Triage is complete and the only legitimate next step is Static, the transition needs only `decision_delta: [phase=triage->static]` + `carry_forward_refs: [scope.md, evidence/E-triage.md]`.

## 0.5 User-instruction Feasibility gate (Issue #65)

**Principle**: obey the user's **goal**, not the user's **step order** blindly. Before skipping a step you must state the precondition and ask for confirmation; once confirmed, mandatory steps must be done, and Evidence quality must be labeled honestly.

| Situation | Agent MUST |
|------|------------|
| The user wants X, and the current state can yield **valid** Evidence | Execute X, update Evidence |
| The user wants X, but there is a **known blocking precondition** (e.g. already determined to be packed and the static IAT is unreadable) | **Forbidden** to pretend to complete a meaningful IAT; ① state the blocker in one sentence; ② give the recommended order (unpack/fix IAT first, or go straight to dynamic API capture); ③ **ask the user to confirm** whether to "still force a look at the current garbled table" or "follow the recommended order" |
| The user explicitly **mandates** the current step (e.g. look at the IAT even without unpacking) | Execute and record Evidence; MUST label `quality=unreadable` / `packed` (or equivalent); **forbidden** to draw conclusions such as "no network capability" from it |
| The user accepts the recommended order | Do the precondition step first; after completion do X automatically or on request; **forbidden** to use the precondition step (e.g. unpacking) to **pose as** "completed import table inspection" |

**Relationship with "redo X"**: redoing X still means redoing the named step (or its confirmed legitimate precondition negotiation result); substituting an unrelated step is forbidden. Unpacking is a **precondition** of the import table, not a **substitute** for it.

Typical conflict: on a packed sample the user says "do not unpack yet, look at the import table first" → packers usually tamper with the import directory/encrypted descriptors, so the static table is garbled and meaningless → follow this table's "blocking precondition" row; neither silently unpack and pose as done, nor silently hand over a garbled table as completion.

## 1. Triage (5–15 minutes · mandatory starting point)

```text
□ Compute the sample hash (MD5/SHA256) → unique ID
□ Identify the file type: EXE / DLL / SYS / ELF / Mach-O / .NET / script (bat/ps1/vba) / JS / APK etc.
□ Non-PE/script/APK/driver specifics: see §3.4 and `references/nonpe-format-cookbook.md` (U–AV)
□ file / DIE / entropy / packer signatures (PEiD / DIE / Exeinfo etc.)
□ Architecture: x86 / x64 / ARM; compilation language clues (VC++ / Delphi / .NET / Go / Rust)
□ Packer type clues: UPX / ASPack / VMProtect / Themida / unknown obfuscation
□ strings / rabin2 -z sweep
□ MUST import/export anchors (see "Import-table hard gate and equivalent paths" below); if the user jumps ahead and the sample is packed → follow §0.5 first
□ Output: E-triage (MUST contain an imports or equivalent-anchor classification summary, with quality labels where applicable) + hypothesis list
```

**Phase gate (Triage → Static/Dynamic)**: until E-triage records imports **or** a legitimate equivalent-anchor summary, MUST NOT enter Dynamic (unless IAT repair failure has been recorded and the dynamic bypass chosen, see §1.2), and MUST NOT claim "basic triage complete". On parse failure you still MUST write the failure output into Evidence; do not skip it. When the user asks to "redo the import table inspection" you MUST redo the imports/equivalent step itself (or first complete the precondition negotiated in §0.5); substituting another analysis step to pose as it is forbidden.

### 1.1 Import-table hard gate and equivalent paths

| Sample type | MUST anchor (Evidence) | Notes |
|----------|----------------------|------|
| Native PE/ELF/Mach-O (readable IAT) | `E-imports` / `E-triage-imports`: import classification summary | `rabin2 -i` / IDA imports / equivalent |
| DLL / SYS / shared library | **Side by side** `E-imports` + `E-exports` (`rabin2 -i` + `rabin2 -E`) | The export table has the same priority as the import table (external entry points) |
| .NET managed (no traditional IAT) | **Equivalent path**: dnSpy/IL/metadata/assembly references and sensitive API summary → still written into the `E-imports` or `E-triage-imports` semantic slot | **Forbidden** to skip the hard gate because "there is no IAT"; dnSpy inspection = the native "check the import table" |
| Import table parse failure / empty / packed garbled table | Still record the failure or garbled output as Evidence and label `quality` | Must not be silently skipped; a garbled table must not support a capability-negation conclusion |

**Clean import table warning (MUST warn)**: if the import table is "too clean" (only base DLLs such as kernel32/ntdll, almost no business APIs), strongly suspect `LoadLibrary` + `GetProcAddress` dynamic loading → note the suspicion in Evidence and **SHOULD** move to Dynamic to capture in-memory APIs; do not claim "no network/file capability" from the static IAT alone.

**High-risk API combinations (Patch 8 · SHOULD)**: when the import table is long, prefer outputting **malicious combination clusters** and filter out plain system base calls. Examples (non-exhaustive):

- High-risk cluster: `FindWindowA/W` + `WriteProcessMemory` + `CreateRemoteThread` (injection)
- High-risk cluster: `CryptEncrypt` / `CryptAcquireContext` + many `FindFirstFile` / `DeleteFile` (ransomware tendency)
- High-risk cluster: `InternetOpen` / `WinHttp` / `URLDownloadToFile` + persistence APIs (`RegSetValue` / `CreateService`)
- Standalone `CreateFile` / `ReadFile` etc. are mostly benign noise unless they co-occur with the clusters above

### 1.2 Unpacking and IAT handling (high-risk fork · Issue #65)

```text
Branch A: no packer / .NET managed
  → go directly to §2 Static (.NET uses equivalent anchors)

Branch B: packed / heavily obfuscated
  Step 1: attempt unpacking (automatic unpacker / manual OEP discovery) — must be in an authorized and isolated environment
  Step 2: attempt IAT repair
    Tools: x86 → ImportREC (or equivalent); x64 → Scylla (or equivalent). Do not stubbornly use ImportREC on 64-bit samples.
    Case B1: repair succeeds and is parseable → record E-imports (post-repair) → §2 Static
    Case B2: ImportREC/Scylla errors, the repaired program will not run, or the IAT is all garbage (VMP/encrypted packer)
      → [IAT repair iron rule] immediately stop further static IAT repair
      → MUST record E-iat-repair-fail (command, tool, failure symptom, decision to go dynamic)
      → go directly to §3 Dynamic: API breakpoints / hardware execution breakpoints / memory search to capture imports
      → this does not count as "skipping the import table": the import-table path was attempted and recorded as Evidence
    Case B3 (Patch 6): after unpacking and IAT repair the program crashes on double-click / blue-screens (suspected file CRC/size self-check)
      → abandon further static file patching; record E-self-check-crash or merge into E-iat-repair-fail
      → move to §3 Dynamic: break on CreateFile / GetFileSize / hash-related APIs to locate the check bypass point
```

**IAT repair iron rule (MUST)**: prefer automatic/semi-automatic repair; once the repair tool errors or the repaired program will not run, **stop immediately** grinding on the static import table, switch to dynamic debugging, and capture import functions at runtime with API breakpoints (e.g. `bp CreateFile` / key network APIs).

## 2. Static (basic static anchors → deep dive)

| Tool | When |
|------|------|
| radare2 / rabin2 | Fast functions/imports/strings (imports already MUST-completed in Triage or failure bypass recorded) |
| IDA / Ghidra (MCP or headless) | Deep dive, cross-references, types; re-check import classification in the survey phase |
| jadx / dnSpy | Android / .NET |
| OLLVM docs | Suspected control-flow flattening |

```text
□ Confirm E-imports / E-triage already contain import table or equivalent anchor Evidence (fill first if missing; never defer)
□ If DLL/SYS: confirm E-exports is recorded
□ Sensitive API grouping + high-risk combination clustering (Patch 8)
□ Hardcoded domain/IP/URL strings; whether the resource section hides a payload
□ Locate key functions (crypto/validation/network/authorization) → write addresses/symbols into Evidence
□ If one path fails → switch tools (IDA↔r2↔Ghidra)
□ Time box (Patch 9 · SHOULD default): if static deep dive finds no critical path after ~15 minutes → force move to §3 Dynamic (duration overridable by user/task)
```

**Without MCP**: you may analyze exported decompiled text instead (cf. P4nda0s reverse-skills / IDA-NO-MCP approach); still write the Evidence path.

## 3. Dynamic (cross-validation loop zone)

Core idea: **static provides clues → dynamic verifies → verification stalls → back to static for re-review** (no fixed unique order).

### 3.0 Breakpoint opening sequence (Patches 7 + 10 · MUST order)

Before starting the sample in a user-mode debugger (x64dbg etc.), preset breakpoints per the "four-stage rocket" (names may differ slightly by architecture/tool; the order does not change):

1. **TLS callback** breakpoint (may already have run before the debugger EP)
2. **Entry point EP** breakpoint
3. **Sensitive API** breakpoints (e.g. `CreateRemoteThread` / network / file write)
4. **Fallback**: `ExitProcess` / process-exit path breakpoint (Patch 10) — if it exits immediately due to anti-debug, **do not rush to restart**; dump memory immediately and write the pre-crash image path into Evidence for string/data recovery

```text
□ Frida / x64dbg / gdb / emulator: verify static hypotheses
□ Preset breakpoints per §3.0 before running; single-step the stack/registers (white box)
□ Behavior monitoring: sandbox / Procmon / RegShot (black box)
□ IAT repair failure / self-check crash samples: hardware execution breakpoints or memory search to force-capture APIs; CreateFile/GetFileSize to check CRC
□ Anti-debug/anti-Frida → reverse-engineering/anti-analysis
□ Android: root detection / SSL pinning bypass scripts generated as needed, **must be on an authorized device**
□ Crash logs drive the next hook round (adaptive loop)
□ Time box (Patch 9 · SHOULD default): if single-stepping ~200 instructions yields no malicious-behavior clue → force back to static string search / re-anchor (overridable)
```

### 3.1 Sandbox / no-behavior dynamic emergency branch (MUST)

```text
No behavior, immediate exit, or endless sleep
  → check anti-debug / anti-VM routines (CPUID, high-precision timing, sandbox artifacts, etc.)
  → try hardware breakpoint bypass, patch the detection points, or switch to a physical machine/higher-fidelity environment
  → write "no behavior + suspected anti-VM" into Evidence; forbidden to write "sample is harmless" without qualification
```

### 3.2 Time box strategy (Patch 9 · SHOULD)

| Phase | Default threshold (overridable by user/task) | Action |
|------|------------------------------|------|
| Static deep dive with no critical path | ~15 minutes | Move to Dynamic |
| Dynamic single-step with no progress | ~200 instructions | Back to Static string/xref re-anchoring |
| Any path fails repeatedly | Record Evidence, then switch tool or bypass | Forbidden to idle on the same failing method |


### 3.3 Anti-debug / obfuscation bypass quick reference (Issue #65 Patch A–T · high frequency)

Full index and action details are in `reverse-engineering/anti-analysis.md` "Agent response recipe A–T". Only **P0 must-checks + common transitions** are listed here. Default is an **authorized isolated lab**; patching/changing flags is not an unauthorized production action.

| Trigger signature | Preferred action (summary) | Evidence |
|----------|------------------|----------|
| jz/jnz after `cpuid` (A) | lab: change the flag or patch to take the real branch; record the detection point address | `E-anti-debug-cpuid` |
| `rdtsc` + sub/cmp (B) | bp rdtsc or hook the time source; forbidden to idle until the sandbox times out and call it "harmless" | `E-anti-debug-rdtsc` |
| PEB BeingDebugged / NtGlobalFlag (K) | ScyllaHide or hand-edit the PEB; patch the conditional jump | `E-anti-debug-peb` |
| `NtQueryInformationProcess` DebugPort/Flags/Object (P) | ScyllaHide / hook the return value; record the class parameter | `E-anti-debug-ntqip` |
| Very few imports but rich behavior → API hashing (N) | bp GetProcAddress; reverse the hash and annotate back into IDA | `E-api-hash` |
| Empty strings but network/file behavior → string encryption (I) | Find decode routine xrefs; dump after decryption and annotate back | `E-string-decrypt` |
| Signed but suspicious origin (F) | SigCheck: valid/revoked/timestamp; **invalid does not lower** the threat level | `E-sig-forge` |
| No IOC from standard strings → try wide chars (T) | `strings -el` / UTF-16LE; Alt+A unicode | `E-wide-strings` |
| Debugger-name strings / Toolhelp scanning (C) | bp CreateToolhelp32Snapshot chain | `E-anti-debug-procscan` |
| AddVectoredExceptionHandler + deliberate exception (D) | bp VEH registration; analyze the handler | `E-anti-debug-veh` |
| int3 / DR0–DR7 (M) | patch int3; software breakpoints or ScyllaHide to hide hardware BPs | `E-anti-debug-bp` |
| Multiple PE headers/overlapping sections (G) | True section mapping + entropy; do not trust section names | `E-pe-anomaly` |
| Overlay beyond the sum of sections (J) | Extract the overlay; file/entropy; find load-offset xrefs | `E-overlay` |
| Abnormally large/high-entropy RT_RCDATA in .rsrc (Q) | Extract the resource; FindResource chain + decrypt and dump | `E-rsrc-payload` |
| DLL loaded only at runtime (R) | Check Delay Import; bp delay-load helper | `E-delay-import` |
| while+switch star-shaped CFG (H) | **See** `ollvm-deobfuscation.md`; if the plugin fails, take the dynamic path | `E-cff` |
| Always-true/always-false branches (S) | **See** ollvm / symbolic execution; dynamic wins | `E-opaque-pred` |
| `/proc/self/status` TracerPid (L) | **Linux/ELF**; hook or patch; not mandatory on the main Windows path | `E-anti-debug-tracerpid` |

**Constraint**: bypass failure is also recorded as Evidence; forbidden to write "anti-debug triggered an exit" as "sample is harmless". Full A–T and P2 (E compile timestamp, O junk code) are in the anti-analysis recipe section.

### 3.4 Non-PE / multi-format bypass (Issue #65 Patch U–AV · routing)

Full index: `reverse-engineering/references/nonpe-format-cookbook.md`. Only **type → entry** is listed here; action details are in the cookbook / the corresponding skill.

| Type | Jump to | P0 Evidence anchor (example) |
|------|------|---------------------------|
| BAT/CMD | cookbook §1 + malware | `E-batch-deobf` |
| PowerShell | cookbook §2 + malware | `E-ps-decode-layer-N` |
| VBA macros | cookbook §3 + malware | `E-vba-pcode` |
| Heavily obfuscated JS / JSVMP | **js-reverse** + cookbook §4 | `E-js-vmp` / `E-js-deobf` |
| SYS driver | kernel-driver-reverse + cookbook §5 | `E-driver-irp-handlers` / `E-driver-ioctl` |
| DLL focus | cookbook §6 (AM≡A–T **R**) | `E-dll-tls-dllmain` / `E-exports` |
| Android wiper/hidden icon | **apk-reverse** + cookbook §7–8 | `E-android-wiper-*` / `E-android-hidden-icon-*` |

**Constraint**: do not start a separate "non-PE six phases"; division of labor with §3.3 A–T (PE anti-debug vs multi-format). Authorized lab; wiper/BYOVD/reflection = detection-and-forensics wording.


## 4. Synthesis (IOC / attack chain / report)

### Decision quality overlay (Issue #77)

Before closing Synthesis, apply [analysis-decision-framework.md](../../ops/analysis-decision-framework.md) **P0 checklist**: R41 grounded claims, R4* validated sufficiency, R1 confidence->dynamic, R2 hypothesis exit, R43 deadlock replan (under Feasibility gate), R8/R23 no default malice/IOC. Multi-module -> R50; anti-analysis effort -> R51 + A-T cookbook.

Blindspots (Rust/Go/VMP/injection/OLE/PDF/agent-meta): [analysis-blindspot-cookbook.md](../../ops/analysis-blindspot-cookbook.md) R52-R81 — detection-oriented; not a parallel master flow.



```text
□ Finding: algorithm/validation logic/exploitable points / behavior conclusion
□ Path: callflow or solve steps hang off E-*
□ IOC: network fingerprints + host fingerprints (table if present; n/a + reason if not)
□ Report via docs-generator (malware/apt/null/vuln overlay chosen per task) + optional diagrams
□ Optional: YARA / Snort·Suricata rule codification
□ field-journal sanitization
```

## 5. Six-Phase Practical Mapping (Issue #65 mind map → this file)

| Practical phase | Section in this file | Hard gate / iron rule |
|----------|------------|-------------|
| 1 Initial quick triage | §0–§1 Triage | Hash, architecture, file type, packer check; imports/equivalent anchors; §0.5 instruction gate |
| 2 Unpacking and IAT | §1.2 | IAT iron rule; failure/self-check crash → Evidence → Dynamic |
| 3 Basic static anchors | §2 Static | High-risk API combinations; Time box SHOULD |
| 4 Deep cross-validation | §3 Dynamic | Breakpoint four-stage rocket; no-behavior emergency; Time box; §3.3 A–T; §3.4 U–AV type routing |
| 5 Extract IoCs and attack chain | §4 Synthesis | IOC + Kill Chain / Path |
| 6 Archiving and codification | §4 + docs-generator / YARA | Structured report; rules optional |

## 6. Difference from "stacking RE skill plugins"

- This package uses **phase gates + tool-index** and does not enable Hex-Rays "unsafe fully automated execution" style plugins by default  
- Dynamic instrumentation defaults to the **offline/lab** network_profile  
- IAT/import table: **attempt + record** takes priority over "endless static grinding" or "silent skipping"  
- User instructions: **goal first + precondition negotiation**; substituting unrelated steps for the named step is forbidden
