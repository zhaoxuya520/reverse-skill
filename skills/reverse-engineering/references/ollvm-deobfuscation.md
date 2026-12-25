# OLLVM Deobfuscation / Obfuscator-LLVM Deobfuscation

> An OLLVM deobfuscation workflow for APK .so files, ELF binaries, and control-flow flattening scenarios.
> Tool and variant information is based on a 2026 survey of community-active projects, not on training memory.
> Applies to: Android NDK hardening, CTF reverse engineering, packed .so analysis, countering commercial obfuscators.

---

## 0. Quick Decision: Which Tool Should I Use?

Match your situation directly to the table below:

| Your situation | First choice | Alternative | Notes |
|---------|---------|------|------|
| Have IDA Pro 7.5-7.7 + Hex-Rays, want one-click unflattening | **obpo-plugin** | d810-ng | obpo uses microcode + data flow + concolic execution; strongest results, but a cloud plugin (network required, closed-source core) |
| Have IDA Pro (any recent version), want a local one-stop deobfuscator | **d810-ng** | original D-810 | Local, open source, integrates Z3, supports OLLVM/Tigress/Hodur/Approov variants |
| Have Binary Ninja | **ollvm-breaker** | — | Field-tested on Android .so (hardened samples such as libvdog) |
| No IDA/BN, pure script, target x86/x64 | **ollvm-unflattener** (Miasm) | angr deflat | Built on Miasm symbolic execution, BFS multi-layer processing |
| No IDA/BN, pure script, target x86/x64 | **ollvm-unflattener** (Miasm) | angr deflat | Built on Miasm symbolic execution, BFS multi-layer processing |
| Pure Python symbolic execution, CTF scenario | **angr** Deobfuscator | Triton | No GUI dependency, scriptable |
| Target is an ARM64 .so, no IDA | **deollvm** (Unicorn) | angr | ARM64 deflat built on Unicorn |
| Encounter BR obfuscation (indirect branches) | **DeObfBR** | Make the data segment read-only | Goron/Arkari-style BR obfuscation can be countered simply by making the data segment read-only |
| Encounter Tigress obfuscation | d810-ng `UnflattenerSwitchCase`/`UnflattenerTigressIndirect` | — | d810-ng bundles dedicated Tigress unflatteners |

> **Core recommendation:** prefer **d810-ng** (local, actively maintained, broad variant coverage). When cloud services are acceptable, **obpo-plugin** gives the best results. Only when both fail should you move to **angr/Miasm** symbolic execution for custom handling.

---

## 1. The Modern OLLVM Variant Ecosystem (2026 community survey)

OLLVM is long past the original 2017 repository. Below are the currently active obfuscator branches; **you must determine the variant before deobfuscating**, because countermeasures differ substantially between variants:

### 1.1 Obfuscator Branch Lineage

| Variant | Base LLVM | New features over original OLLVM | Countermeasure focus |
|------|----------|----------------------|---------|
| **Obfuscator** (original) | 3.3~4.0 | sub + bcf + fla (the three base passes) | Standard tools handle it |
| **Hikari** | 6~8 | Anti Class Dump, Function Call Obfuscate, Function Wrapper, Indirect Branching, Split BB, String Encryption | Must decrypt strings first + repair indirect jumps |
| **Hikari-LLVM15** | 15~19 | + Anti Debugging, Anti Hook, Constant Encryption | Closed source; Constant Encryption raises static-analysis difficulty |
| **goron** | 7~10 | Indirect Branch/Call/GlobalVariable | ⚠️ Goron-style indirect obfuscation can be countered simply by "making the data segment read-only" |
| **Arkari** (komimoe/Hikari) | 14~latest | Based on goron, actively maintained | Same as goron; a read-only data segment partially counters it |
| **Pluto** | 14 | MBA Obfuscation, Random CF, Split BB, **Trap Angr** (specifically breaks angr) | ⚠️ The Trap Angr pass breaks angr symbolic execution; switch tools or route around the traps |
| **Polaris** (formerly Pluto) | 16 | Alias Access, Indirect Branch/Call, String Encryption, Merge Function, Linear MBA, Dirty Bytes Insertion, Function Splitting, Junk Insertion | Combines Hikari+Pluto; the most difficult, requires layered handling |
| **O-MVLL** | open-obfuscator | Python-driven pass manager; Anti Hooking, Arithmetic (MBA), BB Duplicate, CF Breaking, Function Outline, Indirect Branch/Call, Opaque Constants | Common in modern Android hardening; Python configuration is easy to customize |
| **amice** (Rust) | Rust implementation | Full set + VM Flatten, Instruction Virtualization, Delayed Offset Loading, Parameter Aggregation | Includes VM-ification; requires VM handler recovery rather than plain deflat |
| **VMP family** (SmallVmp/VMPilot/xVMP/VMPacker) | — | Instruction virtualization | **Not OLLVM territory**; requires VM reverse engineering, see VM-specific tools |

### 1.2 Key Identification Clues

- **Trap Angr** (Pluto/Polaris): if angr explodes midway or hits path explosion, suspect the target used the Trap Angr pass → switch to d810-ng or a Unicorn dynamic approach
- **Goron/Arkari indirect jumps**: if the dispatcher uses indirect jumps (BR x8 rather than switch), first try making the relevant data segment read-only; indirect jump targets then often become statically solvable
- **Constant Encryption** (Hikari-LLVM15/Polaris/O-MVLL): constants are decrypted at runtime, so pure static analysis cannot see the real values → requires Unicorn dynamic execution of the decryption stub
- **VM Flatten** (amice): control flow becomes a VM dispatch loop; **do not treat it as ordinary fla** — identify the VM handler table first

---

## 2. Detecting OLLVM Obfuscation Types

Identification signatures for OLLVM's three core passes:

### 2.1 Control Flow Flattening / `fla`

**IDA view signatures:**
- The function entry jumps to a single dispatcher block
- The main logic is split into many basic blocks, each jumping back to the dispatcher at the end
- The dispatcher uses a **state variable** to decide the next block to execute
- A huge `switch` structure with no logical relation between cases

```
Original:             OLLVM flattened:
  block_A               entry -> dispatcher
  block_B                 ↓
  block_C              state_machine:
                         switch(state):
                           0 → block_A
                           1 → block_B
                           2 → block_C
```

**Variant shapes (multiple dispatchers recognized by d810-ng):**
- O-LLVM: switch / if-chain + state variable
- Tigress: `m_jtbl` (switch-case) or `m_ijmp` (indirect jump, needs `goto_table_info` configuration)
- Hodur (PlugX): nested `while(1)` state machine, `jnz state, #CONST`, **no switch dispatcher**
- Approov: `while(v8 != C)`, state constants clustered in `0xF6000–0xF6FFF`

### 2.2 Bogus Control Flow / `bcf`

- **Unreachable fake branches** are inserted between every real branch
- Fake branches are guarded by **opaque predicates** (conditions always true/false, but static analysis cannot prove it directly)
- Large amounts of dead code inflate function size

```c
// Classic opaque predicate: x(x+1) is always even; the compiler cannot prove it
if (x * (x + 1) % 2 == 0) {
    // real logic
} else {
    // unreachable junk code
}
```

### 2.3 Instruction Substitution / `sub` → MBA

- Simple arithmetic/bitwise operations are replaced with equivalent complex expressions (MBA, Mixed Boolean-Arithmetic)

```
a + b  →  (a ^ b) + 2*(a & b)
a ^ b  →  (a | b) - (a & b)
a - b  →  a + (~b) + 1
```

### 2.4 Quick Classification Table

| Obfuscation type | IDA signature | Main countermeasure |
|---------|---------|------------|
| fla (flattening) | Huge switch + dispatcher | obpo / d810-ng / deflat |
| bcf (bogus control flow) | Unreachable branches + dead code | d810-ng opaque predicate removal / symbolic execution |
| sub/MBA | Complex arithmetic expressions | d810-ng MBA simplifier / SiMBA (Z3) |
| fla + bcf + sub | All of the above, massive inflation | **Layered deobfuscation (bcf first, then fla, then sub)** |

---

## 3. Mainstream Tools in Detail (community-active projects)

### 3.1 obpo-plugin — strongest results, cloud plugin

> [obpo-project/obpo-plugin](https://github.com/obpo-project/obpo-plugin) · 629⭐ · active as of 2026-06

A pseudocode optimizer built on Hex-Rays **microcode** that reconstructs flattened control flow using **data-flow tracking + program slicing + concolic execution**. Widely regarded as one of the strongest options in the community.

**Key features:**
- Operates at the microcode level, directly optimizing decompiler output (not rewriting ASM)
- Supports IDA 7.5.0 / 7.6.0 / 7.7.0 + Hex-Rays
- Architectures: ARM, ARM64, x86, x86_64, PowerPC, PowerPC64, MIPS (7.6/7.5)
- **Cloud plugin**: the target function's binary is uploaded to obpo-server for processing (closed-source core, free open-source plugin)
- The server is self-funded; timeout 600s; **no multithreading/malicious calls**

**Installation and usage:**
```text
1. Download obpo_plugin.py and the obpoplugin directory
2. Copy them into the IDA plugins path
3. Restart IDA and open the target binary
4. Locate the dispatch block in the CFG; it usually looks like this:
   [see the repo's assets/dispatchblock.png]
5. Right-click → OBPO → Mark and process function
6. Refresh the decompiler after processing completes
7. Continue marking new dispatch blocks as the decompilation changes (iterate for nested fla)
```

**Scenarios and limitations:**
- ✅ Standard and nested fla, with good results
- ⚠️ Requires network access; use caution with sensitive samples (undisclosed internal vulnerabilities, trade secrets) — the binary is uploaded
- ⚠️ The server may go down; depends on the author's maintenance
- ❌ Cannot solve every obfuscation (the author states this explicitly)

### 3.2 d810-ng — local one-stop first choice

> [w00tzenheimer/d810-ng](https://github.com/w00tzenheimer/d810-ng) · 223⭐ · updated 2026-06-26

The modern maintained/refactored (Next Generation) version of D-810. Runs locally, open source, integrates the **Z3 SMT** solver, and has the broadest variant coverage.

**Core capabilities (per the d810-ng README):**

*Instruction-level optimization:*
| Category | Description |
|------|------|
| MBA simplification | `(a+b)-2*(a&b) => a^b`, Z3-verified DSL rules |
| Hacker's Delight | Bitwise identities (from the Hacker's Delight book) |
| O-LLVM patterns | Obfuscator-LLVM-specific MBA patterns |
| Constant folding | 22 constant-simplification rules |
| Predicate simplification | Opaque predicate removal (setz/setnz/lnot/smod) |
| Z3 rules | Falls back to SMT solving when template matching fails |
| Hodur-specific | PlugX (Hodur) malware MBA patterns |

*Control-flow Unflatteners (grouped by target obfuscation):*
| Unflattener | Target | Description |
|------------|------|------|
| `Unflattener` | O-LLVM | Standard switch/if-chain + state variable |
| `UnflattenerSwitchCase` | Tigress | Tigress switch-case dispatch (`m_jtbl`) |
| `UnflattenerTigressIndirect` | Tigress | Tigress indirect jumps (`m_ijmp`), needs `goto_table_info` configuration |
| `HodurUnflattener` | Hodur (PlugX) | Nested `while(1)` + `jnz state, #CONST`, no switch |
| `BadWhileLoop` | Approov | `while(v8 != C)`, state constants in 0xF6000–0xF6FFF |
| `UnflattenerFakeJump` | Generic | Removes always-true/always-false conditional jumps |
| `SingleIterationLoopUnflattener` | Residual | Cleans up single-iteration loops where `INIT == CHECK` and `UPDATE != CHECK` |
| `UnflattenControlFlowRule` (experimental) | Generic | Path-emulation-based CFG unflattener |

**Installation and usage:**
```text
1. clone d810-ng
2. Install dependencies (including Z3)
3. Copy into the IDA plugins directory
4. Press Ctrl-Shift-D in IDA to load the plugin
5. Tick the rule sets to apply in the GUI
6. Apply them to the target function
```

**Why choose d810-ng over the original D-810:**
- The original D-810 is less maintained
- d810-ng has CI tests, refactored code, and new dedicated Tigress/Hodur/Approov unflatteners
- Integrates Z3, falling back to SMT solving when template matching fails, for a higher success rate

### 3.3 ollvm-unflattener — Miasm symbolic execution, pure script

> [cdong1012/ollvm-unflattener](https://github.com/cdong1012/ollvm-unflattener) · 265⭐ · active as of 2026-06

Built on the **Miasm** symbolic execution engine; no IDA/BN dependency, pure Python CLI.

**Features:**
- Uses Miasm symbolic execution to recover the original control flow (unlike MODeflattener's purely static method)
- **BFS multi-layer processing**: automatically follows calls from the target function and recursively deobfuscates
- Supports Windows/Linux x86/x64
- Outputs a new deobfuscated binary

**Installation and usage:**
```bash
git clone https://github.com/cdong1012/ollvm-unflattener.git
cd ollvm-unflattener
pip install -r requirements.txt   # miasm, graphviz, keystone-engine

# Basic usage
python unflattener -i <input.bin> -o <output.bin> -t <function_addr> -a
# -a: automatically follow calls for multi-layer processing
```

**Applies to:** no IDA, x86/x64 targets, batch scripted processing.

### 3.4 ollvm-breaker — Binary Ninja field use

> [amimo/ollvm-breaker](https://github.com/amimo/ollvm-breaker) · 441⭐

Uses **Binary Ninja** for unflattening. The repository ships an Android hardened sample `libvdog.so` as a test case, with JNI_OnLoad, crazy::GetPackageName, prevent_attach_one and other functions already fixed.

**Applies to:** Binary Ninja users, Android .so field work.

### 3.5 deollvm — ARM64 Unicorn

> [GeT1t/deollvm](https://github.com/GeT1t/deollvm) · 34⭐ · 2026-04

ARM64 OLLVM deflat built on **Unicorn**. The fallback for ARM64 .so work when IDA is unavailable.

### 3.6 DeObfBR — BR obfuscation specialist

> [Mrack/DeObfBR](https://github.com/Mrack/DeObfBR) · 96⭐ · 2026-06-25

Dedicated removal of **BR obfuscation** (indirect-branch obfuscation, Goron/Arkari style).

**⚠️ Simple countermeasure (from awesome-ollvm):** Goron/Arkari-style indirect obfuscation can be countered simply by **making the data segment read-only** — indirect jump targets often depend on a runtime-writable data segment, which becomes statically solvable once read-only.

### 3.7 angr — general symbolic execution framework

```python
import angr

proj = angr.Project("target.so", auto_load_libs=False)
cfg = proj.analyses.CFGFast()
func = proj.kb.functions[0x12345]

# Built-in Deobfuscator
deob = proj.analyses.Deobfuscator(func=func)
deob.normalize()
```

**⚠️ The Pluto/Polaris Trap Angr pass:** these two variants specifically implement traps to break angr symbolic execution. If angr hits path explosion or exceptions, suspect Trap Angr → switch to d810-ng or a Unicorn dynamic approach.

---

## 4. Complete Deobfuscation Workflow (by scenario)

### 4.1 General Decision Tree

```
Target binary
  ↓
1. Identify the OLLVM variant (see the clues in section 1.2)
  ├── Original OLLVM / Hikari / O-MVLL  → standard fla/bcf/sub
  ├── Pluto / Polaris                → watch for Trap Angr, avoid angr
  ├── Goron / Arkari                 → try read-only data segment first, then handle BR
  ├── Tigress                        → d810-ng Tigress unflattener
  ├── Hodur (PlugX)                  → d810-ng HodurUnflattener
  └── amice (with VM)                → not plain fla; requires VM handler recovery
  ↓
2. Choose a tool (see the decision table in section 0)
  ├── Have IDA + network OK + non-sensitive sample → obpo-plugin
  ├── Have IDA + local              → d810-ng
  ├── Have Binary Ninja             → ollvm-breaker
  ├── No GUI + x86/x64              → ollvm-unflattener (Miasm)
  ├── No GUI + ARM64                → deollvm (Unicorn) / angr
  └── Pure symbolic execution / CTF → angr
  ↓
3. Layered deobfuscation (order matters)
  a) Remove opaque predicates first (bcf)   → d810-ng opaque predicate removal
  b) Then remove control-flow flattening (fla) → unflattener
  c) Finally simplify MBA (sub)             → d810-ng MBA simplifier / SiMBA
  ↓
4. Verify
  ├── Did the function size drop significantly?
  ├── Did the CFG change from star/radial to chain/tree?
  └── Does a Frida hook of key functions confirm the logic is correct?
```

### 4.2 Android NDK .so Deobfuscation Specifics

OLLVM-hardened .so files built with the Android NDK are the most common APK reverse engineering scenario.

**Step 1 — Extract the .so:**
```bash
adb pull /data/app/~~/lib/arm64/libnative.so
# Or unpack straight from the APK: unzip target.apk -d out/ ; find out -name "*.so"
```

**Step 2 — Identify OLLVM and the variant:**
```bash
readelf -a libnative.so | grep -E "Size|text"   # abnormally large .text with few functions → likely OLLVM
# Open in IDA and check the function signatures:
#   huge switch → fla
#   unreachable branches → bcf
#   complex arithmetic → sub/MBA
#   indirect jumps BR x8 → Goron/Arkari, try a read-only data segment
#   while(1) + jnz state → Hodur, use d810-ng HodurUnflattener
```

**Step 3 — Deobfuscate (layered):**
```
a) bcf: d810-ng opaque predicate removal  (or obpo handles it automatically)
b) fla: d810-ng Unflattener / obpo-plugin / deollvm(ARM64)
c) sub: d810-ng MBA simplifier
```

**Step 4 — Frida dynamic verification:**
```javascript
// Trace the OLLVM state variable to help deflat locate the state variable address
const target = Module.findBaseAddress("libnative.so");
console.log("[+] libnative.so @", target);

// Hook the dispatcher entry and observe the state change sequence
Interceptor.attach(target.add(0x1234), {  // dispatcher offset
    onEnter(args) {
        // Read the state variable (register/stack location must be determined from the decompilation)
        console.log("[state]", this.context.x8);  // assuming state is in x8
    }
});
```

### 4.3 Fast CTF Deobfuscation

CTF work is usually time-pressured, so take the fastest path:

```python
#!/usr/bin/env python3
"""CTF OLLVM quick deflat with angr"""
import angr

proj = angr.Project("challenge", auto_load_libs=False)
cfg = proj.analyses.CFGFast()

# Find the largest functions (most likely the obfuscated ones)
funcs = sorted(cfg.functions.values(), key=lambda f: f.size, reverse=True)[:5]
for func in funcs:
    print(f"[*] {func.name} @ {hex(func.addr)} size={hex(func.size)}")
    try:
        deob = proj.analyses.Deobfuscator(func=func)
        deob.normalize()
        print(f"    [+] deobfuscated")
    except Exception as e:
        print(f"    [-] failed: {e}")
        # angr failed → suspect Trap Angr → switch to d810-ng / Unicorn
```

---

## 5. MBA Expression Simplification

### 5.1 Common OLLVM MBA Patterns

```python
# These identities are the simplification targets for expressions produced by the OLLVM sub pass
"(a | b) + (a & b)"        # → a + b
"(a | b) - (a & b)"        # → a ^ b
"(a ^ b) + 2*(a & b)"      # → a + b
"(a | b) & ~(a & b)"       # → a ^ b
"~(~a & ~b)"               # → a | b (De Morgan)
```

### 5.2 Tool Selection

| Tool | Approach | Applies to |
|------|------|------|
| **d810-ng MBA simplifier** | Batch inside IDA, Z3-verified | First choice, integrated into the decompilation flow |
| **SiMBA** (`pip install simba-simplifier`) | CLI/library | Pure expression simplification, batch processing |
| **Arybo** | Symbolic bit vectors | Large numbers of MBA expressions |
| **Direct Z3 solving** | SMT | The most general; used when all template matching fails |

```python
# SiMBA example
from simba import simplify_mba
exprs = ["(a | b) + (a & b)", "(a ^ b) + 2*(a & b)"]
for e in exprs:
    print(f"{e}  →  {simplify_mba(e)}")
```

---

## 6. Complete Deobfuscation Case Script

```bash
#!/bin/bash
# OLLVM deobfuscation pipeline (2026 community tools)
# Applies to ELF/.so hardened with standard OLLVM / Hikari / O-MVLL

BINARY=$1

echo "[*] Stage 0: basic analysis and variant identification"
file $BINARY
readelf -h $BINARY 2>/dev/null | head -5
echo "    → confirm the variant in IDA (see section 1)"

echo "[*] Stage 1: d810-ng local deobfuscation (first choice)"
echo "    IDA → Ctrl-Shift-D to load d810-ng"
echo "    Tick: MBA + Opaque predicate + Unflattener"
echo "    Apply to target functions"
echo "    Save the IDB"

echo "[*] Stage 2: obpo-plugin (if d810-ng results are insufficient and network access is allowed)"
echo "    IDA → right-click dispatcher → OBPO → Mark and process"
echo "    ⚠️ Do not use on sensitive samples (the binary is uploaded to a cloud service)"

echo "[*] Stage 3: no-IDA fallback (x86/x64)"
echo "    python unflattener -i $BINARY -o deobf.bin -t <func_addr> -a"

echo "[*] Stage 4: ARM64 .so no-IDA fallback"
echo "    deollvm (Unicorn) or angr Deobfuscator"

echo "[+] Done. Re-analyze and verify in IDA."
```

---

## 7. Common Pitfalls (community field notes)

| Problem | Cause | Solution |
|------|------|---------|
| angr path explosion/abnormal exit | Pluto/Polaris **Trap Angr** pass | Switch to d810-ng or a Unicorn dynamic approach |
| obpo-plugin cannot connect | The server is self-funded and may be down | Switch to local d810-ng; file an issue in the obpo repo |
| Goron/Arkari indirect-jump deflat fails | The dispatcher uses BR x8 rather than switch | Make the data segment read-only first, then use DeObfBR |
| Functions still messy after d810-ng | OLLVM customized pass parameters/seed | Symbolically remove opaque predicates first, then unflatten |
| Nested fla (multi-layer flattening) not fully cleaned in one pass | obpo/d810-ng clears only one layer per run | **Iterate**: mark the newly appearing dispatchers each time |
| deflat errors on ARM64 .so | Old deflat scripts support x86 only | Use d810-ng / obpo (ARM64 support) / deollvm |
| Hikari strings not visible | String Encryption pass | Emulate the decryption stub with Unicorn and dump the decrypted strings |
| deflat completely ineffective on amice targets | Includes VM Flatten / Instruction Virtualization | **Not OLLVM fla**; requires VM handler recovery (see VM reverse engineering) |
| Hodur (PlugX) samples have no switch dispatcher | Nested while(1) + jnz state | Use d810-ng **HodurUnflattener**, not the plain Unflattener |
| Approov sample state constants show no pattern | Constants clustered in 0xF6000–0xF6FFF | Use the d810-ng **BadWhileLoop** unflattener |
| Sensitive sample mistakenly used with obpo | The binary is uploaded to a cloud service | For confidential/undisclosed-vulnerability samples **use local tools only** (d810-ng/angr) |
| Frida hangs when hooking OLLVM functions | The state variable is modified, causing an infinite loop | Add a conditional breakpoint at the dispatcher entry to limit execution count |

---

## 8. Tool Quick Reference (2026 community activity)

| Tool | Platform | Approach | Stars/Price | Last update | Open source | Notes |
|------|------|------|---------|---------|------|------|
| **obpo-plugin** | IDA | microcode+concolic (cloud) | 629 | 2026-06 | Plugin open / core closed | Strongest results, network required |
| **ollvm-breaker** | Binary Ninja | BN API | 441 | 2026-06 | ✅ | Android .so field use |
| **ollvm-unflattener** | CLI | Miasm symbolic execution | 265 | 2026-06 | ✅ | x86/x64, BFS multi-layer |
| **d810-ng** | IDA | microcode+Z3 | 223 | 2026-06 | ✅ | **Local first choice**, broad variant coverage |
| **DeObfBR** | — | BR obfuscation specialist | 96 | 2026-06 | ✅ | Goron/Arkari indirect branches |
| **IDA_Ollvm-unflattener** | IDA | Miasm plugin version | 90 | 2026-04 | ✅ | IDA plugin wrapper around ollvm-unflattener |
| **deollvm** | CLI | Unicorn | 34 | 2026-04 | ✅ | ARM64 specialist |
| **angr** | CLI | Symbolic execution | — | active | ✅ | General-purpose; countered by Trap Angr |
| **SiMBA** | CLI/library | MBA simplification | — | — | ✅ | Expression simplification |
| **Triton** | CLI | Symbolic execution + taint | — | active | ✅ | Dynamic symbolic execution |

---

## 9. Reference Links

**Obfuscators (to understand the countermeasure target):**
- [obfuscator-llvm/obfuscator](https://github.com/obfuscator-llvm/obfuscator) — original OLLVM
- [HikariObfuscator/Hikari](https://github.com/HikariObfuscator/Hikari) — Hikari
- [komimoe/Hikari](https://github.com/komimoe/Hikari) — Arkari (goron-based, LLVM 14+)
- [amimo/goron](https://github.com/amimo/goron) — goron
- [bluesadi/Pluto](https://github.com/bluesadi/Pluto) — Pluto
- [za233/Polaris-Obfuscator](https://github.com/za233/Polaris-Obfuscator) — Polaris (formerly Pluto)
- [open-obfuscator/o-mvll](https://github.com/open-obfuscator/o-mvll) — O-MVLL
- [fuqiuluo/amice](https://github.com/fuqiuluo/amice) — Rust implementation of OLLVM passes
- [lich4/awesome-ollvm](https://github.com/lich4/awesome-ollvm) — **variant ecosystem overview (strongly recommended reading first)**

**Deobfuscation tools:**
- [obpo-project/obpo-plugin](https://github.com/obpo-project/obpo-plugin) — strongest cloud plugin
- [w00tzenheimer/d810-ng](https://github.com/w00tzenheimer/d810-ng) — local first choice
- [cdong1012/ollvm-unflattener](https://github.com/cdong1012/ollvm-unflattener) — pure Miasm script
- [amimo/ollvm-breaker](https://github.com/amimo/ollvm-breaker) — Binary Ninja
- [GeT1t/deollvm](https://github.com/GeT1t/deollvm) — ARM64 Unicorn
- [Mrack/DeObfBR](https://github.com/Mrack/DeObfBR) — BR obfuscation specialist
- [maskelihileci/IDA_Ollvm-unflattener](https://github.com/maskelihileci/IDA_Ollvm-unflattener) — IDA plugin version
- [angr](https://angr.io/) — symbolic execution framework
- [SiMBA](https://github.com/tech-srl/simba) — MBA simplification

**Academic/blog:**
- [Quarkslab: Deobfuscation: Recovering an OLLVM-protected program](https://blog.quarkslab.com/deobfuscation-recovering-an-ollvm-protected-program.html) — classic deflat principles
- [MODeflattener](https://github.com/mrT4ntr4/MODeflattener) — static deflat (the counterpart to ollvm-unflattener)

> Related documents: [[anti-analysis.md]] (anti-debugging/anti-analysis master table), [[tools-advanced.md]] (advanced tool set), [[elf-analysis.md]] (ELF file analysis), [[ai-assisted-re.md]] (AI-assisted reverse engineering)
