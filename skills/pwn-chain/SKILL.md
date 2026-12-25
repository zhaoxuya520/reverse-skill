---
name: pwn-chain
description: |
  End-to-end engineering method from vulnerability to a working exploit.
  Use when: you have a binary + a vulnerability point + a target environment and need to write an exploit that reliably lands (not a script that only works locally and crashes the moment it hits remote).
  Covers three directions: stack overflow / heap exploitation / kernel pwn. Emphasizes the engineering gap from "works locally in CTF" to "reliably lands on real remote": libc version mismatch, heap spray timing, SMEP/SMAP/KASLR, stack alignment, remote buffering.
  Core toolchain: pwntools + GEF/pwndbg + ROPgadget/Ropper + one_gadget + libc-database + qemu-system kernel debugging.
  Trigger keywords: pwn, stack overflow, heap overflow, ROP, ret2libc, ret2csu, one_gadget, libc-database, heap exploitation, tcache, fastbin, unsorted bin, kernel pwn, kROP, SMEP, SMAP, KASLR, modprobe_path, pwntools, GEF, pwndbg.
---

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-reverse.md` — confirm that the operations in this skill are authorized routine operations
2. `NOW`: confirm whether the current task matches this skill's scope
3. `NEXT`: read `../tool-index.md`, verify tool availability and actual paths
4. `NEXT`: when tools are missing, call bootstrap; do not guess paths
5. `ACT`: enter the first step of "Workflow" and execute; do not stop at confirmation

# From Vulnerability Point to Working Exploit (Pwn Chain)

## Scope

Use this skill when the task falls into the following scenarios:

1. **You have the binary + a known vulnerability point** — static analysis/audit/fuzzing already found the overflow/UAF/double free, and you need to go from trigger to shell
2. **The CTF challenge works locally but not remotely** — remote environment differences break the script, and you need stabilization
3. **Real-target binary exploitation** — in SRC / red-team scenarios, memory corruption is already identified and RCE must be constructed
4. **ioctl bug in a Linux kernel driver** — triggered from userland, the goal is privilege escalation to root

**Prerequisite**: you already know "where it blows up". This skill does not find vulnerabilities (that is fuzzing / auditing); it only writes the exploit from the vulnerability point.

### Division of Labor with Other Skills

| Scenario | Use |
|------|--------|
| Identify custom VM / anti-debug / complex obfuscation | `reverse-engineering/` |
| Static analysis of a binary from scratch | `ida-reverse/` or `radare2/` |
| **Have a vulnerability point, write an exploit that lands remotely** | **this skill** |
| Integrate the shell obtained via pwn into a full attack chain | `attack-chain/` (downstream) |

`reverse-engineering/` focuses on "understanding what the program does" (pattern recognition, protocol recovery, solving the weird mechanisms in CTF challenges); this skill focuses on "turning an already-understood vulnerability into an executable attack". The two are often used together, but the division of labor is clear.

## Core Workflow

```text
Step 1: Confirm vulnerability type + protections
   ├─ checksec ./vuln (NX / Canary / PIE / RELRO / Fortify)
   ├─ file ./vuln  + readelf -d ./vuln
   ├─ Classify: stack overflow / format string / heap (UAF/DF/OF) / integer / race / kernel
   └─ → decide which references/ to follow

Step 2: Choose the exploitation strategy
   ├─ NX off + no ASLR → shellcode directly
   ├─ NX on + libc given → ret2libc / one_gadget
   ├─ NX on + libc not given → leak, then look up via libc-database
   ├─ Heap → technique matching the glibc version (tcache/fastbin/unsorted/large)
   └─ Kernel → commit_creds / modprobe_path / core_pattern

Step 3: Prepare libc + gadgets
   ├─ libc-database: ./find puts 0x6f0
   ├─ ROPgadget --binary ./libc.so.6 --only "pop|ret"
   ├─ one_gadget ./libc.so.6
   └─ Compute base: leak_addr - libc.sym['puts']

Step 4: Write the pwntools template (local process)
   ├─ context.binary = ELF('./vuln')
   ├─ p = process('./vuln')  /  p = gdb.debug('./vuln','b *main+xx')
   ├─ payload = cyclic(N) + p64(ret) + ...
   └─ p.interactive()

Step 5: Works locally
   ├─ Attach repeatedly + inspect registers + tune offsets
   ├─ Use pwndbg/GEF's vmmap / heap / bins / telescope
   └─ Once it works, switch to remote()

Step 6: Remote stabilization
   ├─ libc offsets: look up libc-database from the leak; do not guess
   ├─ Stack alignment: 16-byte misalignment → movaps crash → add a ret gadget
   ├─ Remote network latency → anchor on exact strings with recvuntil, no fuzzy sleep
   ├─ Remote buffering: sendlineafter is more reliable than sendline
   ├─ Heap spray success rate: increase spray count + keep padding chunks to prevent merging
   └─ Repeat runs: write while True to verify success rate ≥ 95%
```

## Typical Scenarios

### Scenario 1: Remote 64-bit binary (NX+PIE+canary, libc given)

```text
Have: ./vuln (64-bit ELF, NX, PIE, canary) + ./libc.so.6 + nc host port
Vulnerability: read(buf, 0x200) but buf is only 0x40 bytes → stack overflow
Protections: canary blocks it, PIE randomizes .text

Strategy:
1. Leak the canary first (stack/format string/partial read)
2. Then leak a libc function address (puts@got)
3. Compute libc base with libc.address = leaked - libc.sym['puts']
4. one_gadget ./libc.so.6, pick a magic gadget whose constraints can be satisfied
5. payload = padding + canary + saved_rbp + (pop_rdi + bin_sh + system) or one_gadget directly
6. Add a ret gadget to fix stack alignment (critical!)
```

See `references/stack-pwn.md` for the full template.

### Scenario 2: Linux kernel driver ioctl out-of-bounds write → root

```text
Have: vmlinux + bzImage + initramfs.cpio.gz + a custom vuln.ko
Vulnerability: copy_from_user length is controllable in ioctl(0x1337, ptr) → kernel heap overflow (kmalloc-64 slab)
Protections: SMEP, SMAP, KASLR, KPTI

Strategy:
1. Modify the init script to get a root shell (CTF) or leak the KASLR base first and continue (real target)
2. Leak the kernel base via /proc/kallsyms (may be restricted) or uninitialized heap spray
3. Spray tty_struct / msg_msg / pipe_buffer in the kmalloc-64 slab
4. Overwrite the vtable pointer to point to userland → not viable (SMEP); switch to stack pivot + kernel ROP
5. ROP chain: prepare_kernel_cred(0) → commit_creds → swapgs+iretq → userland execve("/bin/sh")
6. Or easier: overwrite modprobe_path with "/tmp/x", write /tmp/x, then trigger modprobe
```

See `references/kernel-pwn.md` for the full template.

## On-Demand Bootstrap

### Tool Dependencies

| Tool | Purpose | Installation |
|------|------|---------|
| pwntools | exploit authoring framework | `pip install pwntools` |
| GEF | gdb enhancement (recommended for kernel + userland) | `git clone https://github.com/bata24/gef` (actively maintained fork) |
| pwndbg | gdb enhancement (best heap debugging experience) | `git clone https://github.com/pwndbg/pwndbg && ./setup.sh` |
| ROPgadget | gadget search | `pip install ropgadget` |
| Ropper | gadget search (alternative, more architectures) | `pip install ropper` |
| one_gadget | libc magic gadget lookup | `gem install one_gadget` (requires ruby) |
| libc-database | libc fingerprint lookup | `git clone https://github.com/niklasb/libc-database && ./get` |
| qemu-system-x86_64 | kernel challenge debugging | `apt install qemu-system-x86` |
| binwalk / cpio | initramfs unpacking | `apt install binwalk cpio` |
| patchelf | switch libc version | `apt install patchelf` |

### Bootstrap Check Script

```bash
# One-shot check + install core tools
for t in pwntools ropgadget ropper; do
  pip show $t >/dev/null 2>&1 || pip install $t
done

command -v one_gadget >/dev/null || gem install one_gadget

[ -d ~/tools/libc-database ] || git clone https://github.com/niklasb/libc-database ~/tools/libc-database
[ -d ~/tools/libc-database/db ] || (cd ~/tools/libc-database && ./get ubuntu debian)

[ -d ~/tools/pwndbg ] || (git clone https://github.com/pwndbg/pwndbg ~/tools/pwndbg && cd ~/tools/pwndbg && ./setup.sh)
```

### After the Same Tool Fails Automatic Installation Twice

Stop retrying; output structured manual installation steps (pip index / gem source / git mirror / apt source) for the user to confirm.

## Routing Context

**Upstream entry**: `skills/SKILL.md` (controller), `routing.md`
**Trigger condition**: binary + identified vulnerability point, and an exploit must be written

**Upstream skills (use them first, then come back)**:
- Do not yet understand what the binary does → `reverse-engineering/`
- Need detailed static analysis → `ida-reverse/`
- Quick reconnaissance of architecture/protections → `radare2/`

**Downstream skills (after getting a shell)**:
- Integrate into a full attack chain (lateral movement, privilege escalation, persistence) → `attack-chain/`

**Submodule navigation**:
- Stack exploitation (ret2libc / ret2csu / one_gadget / stack alignment) → `references/stack-pwn.md`
- Heap exploitation (tcache / fastbin / unsorted / large bin / FILE struct) → `references/heap-pwn.md`
- Kernel pwn (kROP / SMEP-SMAP bypass / KASLR leak / modprobe_path) → `references/kernel-pwn.md`

## Notes

- **Do not call it done just because it works locally** — local libc / ASLR / network environment all differ from remote; you must run 20+ consecutive times in remote mode to verify stability
- **The libc version must be confirmed** — look it up from the leak with libc-database; do not assume it is Ubuntu 22.04's default libc
- **Stack alignment is the common 64-bit pitfall** — `movaps xmm0, [rsp]` segfaults when rsp is not 16-byte aligned; add an empty `ret` gadget to fix it
- **Heap exploitation is extremely sensitive to the glibc version** — tcache arrived in 2.27, safe-linking in 2.32, hooks were removed in 2.34; each version has a different exploitation path
- **Kernel pwn must confirm CPU flags first** — whether the qemu boot args include +smep +smap +pku directly determines how the ROP chain is written
- **One KASLR leak is enough** — once you have one kernel address, all others are offsets; do not leak repeatedly

## Task Completion Self-Check (MUST pass before claiming completion)

- [ ] Did I execute every step of the workflow (rather than only reading it)?
- [ ] Did I use real tool paths based on `tool-index`?
- [ ] Did I produce reproducible evidence (commands/scripts/screenshots/reports)?
- [ ] Did I complete and write back the Checklist items required by RULES?
