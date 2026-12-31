---
name: edr-bypass-re
description: |
  Reverse the defender's implementation, then bypass it with targeted red-team tradecraft. First reverse an EDR / Defender / AV hook table, ETW providers, and AMSI implementation,
  then write targeted unhooking / indirect syscalls / ETW patching / call-stack spoofing. Maps to MITRE ATT&CK T1562 defense evasion.
  Trigger keywords: EDR bypass, AV bypass, AV evasion, unhook, direct syscall, indirect syscall, Hell's Gate, Halo's Gate,
  Tartarus Gate, ETW patch, AMSI patch, call stack spoofing, hardware breakpoint Blindside, MITRE T1562,
  ntdll unhook, kernel callback, CrowdStrike bypass, Defender bypass, SentinelOne bypass, Elastic Defend,
  Sysmon evasion, PPID spoof, Sleep mask, Process Hollowing, Reflective DLL.
---

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-reverse.md` — confirm that this skill's actions are authorized routine work
2. `NOW`: confirm whether the current task falls inside this skill's scope
3. `NEXT`: read `../tool-index.md` and verify tool availability and real paths
4. `NEXT`: when a tool is missing, call bootstrap; never guess paths
5. `ACT`: enter the first workflow step and execute it; do not stop at acknowledgment

# EDR bypass: from reversing the defender to red-team bypass

> Authorized red team / adversary emulation / testing your own product only. Never against unauthorized targets.

## Scope

Use this skill when a red team or adversary simulation must deliver an implant to an authorized target host and evade a modern EDR.

1. **Red team / purple team / adversary emulation** — the client wants to measure the real detection capability of their SOC and EDR
2. **In-house implant / C2 framework development** — building payloads to test your own product and evade your own or the target's EDR
3. **EDR product evaluation** — objectively measuring an EDR's detection coverage once the compliance boundary is confirmed
4. **Windows-side breach in CTF / red-team exercises** — executing reliably on hardened hosts during a competition

**Not applicable**:

- A vendor doing full RE of a competitor's product to deliver a commercial assessment (partner with the vendor formally)
- Evasion against unauthorized targets (illegal)
- Evasion for ordinary malware (this skill covers red-team OPSEC, not writing malicious code)

### Division of labor with other skills

| Scenario | Use |
|----------|-----|
| Full-chain offense (internet to domain controller) | `attack-chain/` |
| Internal lateral movement / AD attacks | `pentest-tools/network-attack-defense.md` |
| Getting an implant past the EDR on one specific host | **this skill** |
| Pure static evasion (obfuscation / packing) | `malware-analysis/` (the defensive viewpoint) |

`attack-chain` covers the whole kill chain; this skill focuses only on the internals of **EDR as a single adversary** and the targeted ways around them.

## Core principles

```text
EDR's four main monitoring surfaces     Red-team countermeasures
───────────────────────────────         ──────────────────────
User-mode ntdll hooks    ◄──►   unhook (Peruns Fart / fresh ntdll)
                                  indirect syscalls / Hell's Gate
                                  hardware breakpoint Blindside

Kernel callbacks         ◄──►   call stack spoofing
(Ps/Cm/Ob families)               walk a legitimate trigger chain (do not bypass directly; pair with upstream stealth)

ETW telemetry            ◄──►   EtwEventWrite patch
(Microsoft-Windows-Threat-          disable providers via NtTraceControl
 Intelligence etc.)                 handle AmsiContext alongside

AMSI scanning            ◄──►   AmsiScanBuffer patch (mov eax,0x80070057; ret)
(amsi.dll)                       hardware breakpoint bypass
                                  reflectively loaded copy of amsi.dll
```

Key insights:

- **An EDR is not a black box** — its hooks, callbacks, and providers can all be reversed with IDA + windbg
- **Bypass techniques must be combined** — unhooking alone does not stop ETW alerts, and an AMSI patch alone does not beat syscall hooks
- **Order matters** — patch ETW first, then AMSI, then unhook; the wrong order lets the EDR see the unhook alert first
- **Modern EDRs treat ETW + kernel callbacks as the main battlefield**, so user-mode unhooking alone stopped being enough long ago

## Workflow

### Step 1: Identify the EDR on the target host

```powershell
# List common EDR / AV drivers
Get-Service | Where-Object {$_.Name -match 'CSAgent|SentinelAgent|elasticendpoint|esets|ekrn|MsMpEng|wdsvc|cyserver|sysmon|aswbidsagent'}

# List loaded minifilters
fltmc filters

# List registered kernel callbacks (needs windbg + kernel debugging, or PChunter / DRVHV)
# !object \Callback
# !pnpcallback / Process / Thread / Image
```

The EDR fingerprint table is at the top of `references/hook-survey.md`.

### Step 2: Extract the hook table from the EDR DLL

1. Attach to any process that already has the EDR user-mode component injected (any landed process)
2. Dump the current `ntdll.dll` `.text` section in windbg
3. Diff it against the clean `C:\Windows\System32\ntdll.dll` on disk
4. The differences are the hook points

Or use `pe-sieve` directly:

```powershell
pe-sieve64.exe /pid 1234 /shellc 3 /modules 3 /dir hooks_dump
```

See `references/hook-survey.md` for the detailed method.

### Step 3: Choose a bypass combination

| Defense point | Recommended bypass |
|---------------|--------------------|
| ntdll inline hooks | indirect syscalls + dynamic SSN (Halo's Gate) |
| ETW-TI providers | EtwEventWrite head patch |
| AMSI (PowerShell / .NET) | AmsiScanBuffer patch or HWBP |
| Kernel callbacks | call-stack spoofing + walk a legit gadget |
| Sysmon ProcessCreate | PPID spoof + unbacked memory |

### Step 4: Implement it in the implant

Code skeletons are in `references/unhook-techniques.md` and `references/telemetry-blinding.md`.

### Step 5: Validate in a local sandbox

```powershell
# Deploy a trial build of the target EDR in an isolated environment (Defender alone is a fine start)
# Enable Sysmon + the olaf config
sysmon64.exe -i sysmonconfig.xml

# Run the implant and watch which alert sources fire:
#   - Defender AMSI
#   - ETW-TI
#   - Sysmon Event ID 1/7/8/10
#   - the EDR console
```

### Step 6: Delivery

- Land files in legitimate software directories
- Spoof the PPID to explorer.exe
- Pair with the initial-access section in `attack-chain`

## Typical scenarios

### Scenario 1: deliver a cobalt-strike-like beacon past Defender + Sysmon

```text
Target: Windows 11 Enterprise + Defender (cloud lookup on) + Sysmon (olaf config)
Requirement: the beacon lands, calls back, and trips no alert

Combination:
  1. Store the shellcode encrypted and decrypt it at runtime
  2. AMSI patch (when delivering through PowerShell)
  3. EtwEventWrite patch (silences ETW-TI)
  4. Indirect syscalls + Halo's Gate (silences ntdll hook alerts)
  5. PPID spoof to explorer.exe
  6. Encrypt its own memory during sleep with Ekko / Foliage
```

### Scenario 2: EDR sleep mask on an already-landed low-privilege shell

```text
Precondition: a medium-IL shell from phishing, with the EDR watching
Risk: long residency is easy to catch with a memory scan for beacon traits

Solution:
  1. Stop requesting new RWX memory
  2. During sleep use Ekko:
       - WaitForSingleObjectEx + CreateTimerQueueTimer
       - in the timer, encrypt its own .text and zero the stack
  3. Restore with ROP on wake
  4. Add call-stack spoofing so RtlCaptureStackBackTrace never sees the beacon address
```

## On-demand bootstrap

### Tool dependencies

| Tool | Purpose | Auto-install |
|------|---------|--------------|
| pe-sieve | detect hooks / injection inside a process | ✓ |
| API Monitor v2 | dynamically observe API calls and hooks | semi-automatic (manual download) |
| SysWhispers3 | generate direct / indirect syscall stubs | ✓ (git clone + python) |
| Hell's Gate POC | reference implementation of dynamic SSN resolution | ✓ (git clone) |
| windbg + IDA | statically reverse EDR DLLs / kernel callbacks | ✗ (install yourself) |
| Sysmon + olaf config | local validation environment | ✓ |

### Bootstrap command

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<SKILL_ROOT>\skills\scripts\bootstrap-reverse.ps1" -Capability @('pe-sieve','syswhispers3','sysmon') -StartServices
```

## Routing context

**Upstream entry**:

- `reverse-engineering/` — you first need to understand the EDR DLL / driver implementation
- `attack-chain/` — decides at which kill-chain phase this skill enters

**Peers**:

- `pentest-tools/network-attack-defense.md` — how this skill pairs with internal lateral movement
- `malware-analysis/` — the defensive viewpoint: how the detection side writes rules
- `field-journal/` — write the experience back after every engagement

**Downstream deliverables**:

- Reports cite MITRE ATT&CK **T1562 (Impair Defenses)**, T1562.001 (Disable or Modify Tools), T1562.006 (Indicator Blocking), T1055 (Process Injection), T1027 (Obfuscated Files or Information)

## Legal boundaries

- Authorized red team / adversary emulation / testing your own product only
- Obtain written authorization before acting (SoW / test contract / SRC scope statement)
- Never use against unauthorized targets, and never exceed the authorized scope
- Report critical findings to the client immediately and follow responsible disclosure
- Anonymize real target details in every report (IP / hostname / domain / credential placeholders)

## References

- Detailed hook survey: `references/hook-survey.md`
- Unhook / syscall techniques: `references/unhook-techniques.md`
- ETW / AMSI / anti-forensics: `references/telemetry-blinding.md`
- MITRE ATT&CK T1562: <https://attack.mitre.org/techniques/T1562/>

## Task-completion self-check (MUST pass before claiming completion)

- [ ] Did I execute every workflow step (rather than only reading them)?
- [ ] Did I use real tool paths from `tool-index`?
- [ ] Did I produce reproducible evidence (commands/scripts/screenshots/report)?
- [ ] Did I complete and write back the checklist items RULES requires?
