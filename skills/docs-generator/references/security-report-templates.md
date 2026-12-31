# Security / Reverse Engineering / Penetration Technical Documentation Templates

This file provides documentation templates for security projects such as reverse engineering, penetration testing, and vulnerability analysis. After completing a task, the AI should create a document in the user's project directory and output it according to the matching template.

---

## 0. Evidence Chain (MUST be included in all security reports)

> Full contract: `skills/ops/evidence-finding-path.md`  
> Case directory: `work/<case>/` (`case-init.ps1`)

The report body **MUST** contain the following sections (they may be merged into "Core findings" but fields may not be omitted):

### 0.1 Scope Summary
- Link to `scope.md`: `auth` / `in_scope` / `network_profile`
- No scope → must not claim the task is complete

### 0.2 Evidence
At least 1 item, fields: `E-id` / `source_ref` / `repro_command` / `content_hash|n/a`

### 0.3 Findings
Each: `F-id` / `severity|n/a_re` / `evidence_ids` / `confidence` / `location` / `status`

### 0.4 Path
At least 1 `P-id`: `path_type=attack|callflow|solve`, steps may link to E/F

### 0.5 Timeline Summary
Link to `timeline.md` or embed 3–10 key append records

---

---

## 0.6 Vendor structure overlay (professional vendor report structure)

> Full rules: `references/vendor-report-rules.md` (Issue #65)  
> **MUST** be read and used for selection when generating a formal security report; **extract structure only; copying vendor text/IOC examples is forbidden**.

| Flavor / Overlay | Scenario | Skeleton in one line |
|------------------|------|------------|
| `malware` | Clear malicious sample/ordinary trojan/white-plus-black | Huorong style: overview→flow→sample analysis→emergency handling→IOC |
| `apt` | APT/campaign/multi-stage chain | Kaspersky style: summary→infection chain→investigation→Interesting findings→technical analysis→detection and mitigation→IOC |
| `flavor = null` | Ordinary reverse engineering/penetration/CTF/JS signing | This section's task template + applicable Base universal elements |
| thin `vuln` | Vulnerability/patch/CVE technical analysis (explicit) | Overview→impact/reproduction→crash and patch analysis→protection recommendations |

**Universal elements (G1–G7) summary**: G1 executive summary MUST · G2 Scope MUST · G3 E/F/P MUST · G4 IOC MUST only for `malware`/`apt` · G5 recommendations MUST for `malware`/`apt`/`vuln` · G6 appendix SHOULD · G7 ATT&CK MUST under `apt`

Flavor selection and section order follow `vendor-report-rules.md`; on conflict with §0.1–0.5 the **Evidence contract takes priority**.

## 1. Reverse Engineering Report Template

```markdown
# [Target name] Reverse Engineering Report

> Analysis date: YYYY-MM-DD
> Analyst: [AI / human]
> Toolchain: [jadx / IDA / radare2 / Frida / ...]

## 1. Target Overview

| Attribute | Value |
|------|---|
| File name | |
| File type | APK / ELF / PE / Mach-O / ... |
| Size | |
| MD5 | |
| SHA256 | |
| Package name/entry | |

## 2. Analysis Objective

<!-- The core question this reverse engineering must answer -->

## 3. Static Analysis

### 3.1 Basic Information
<!-- Architecture, compiler, protections, string characteristics -->

### 3.1.1 Import table / dependencies (MUST for binaries)
<!-- Write the E-imports / E-triage-imports summary; record Evidence even on failure; skipping is forbidden -->

### 3.2 Key functions/classes
<!-- List the key logic located, with code excerpts -->

### 3.3 Encryption/signing algorithm
<!-- If encryption is involved, explain the algorithm, key source, and parameter construction -->

## 4. Dynamic Analysis

### 4.1 Hook records
<!-- Targets and results of Frida / xposed / other hooks -->

### 4.2 Runtime behavior
<!-- Network requests, file operations, process behavior -->

## 5. Core Findings

<!-- List key conclusions as a numbered list -->

1. ...
2. ...
3. ...

## 6. Reproduction Steps

<!-- Let others reproduce your analysis results -->

```bash
# Key commands
```

## 7. Open Questions

<!-- Points not fully resolved -->

## 8. Attachments

<!-- Hook scripts, decryption code, screenshots, etc. -->
```

---

---

## 1b. Malware / APT Report (vendor flavor)

When the task is malware analysis, a virus report, or APT/campaign analysis, **do not** settle for the "reverse engineering" skeleton above; ordinary reverse engineering tasks keep the original template and do not automatically select a vendor flavor:

1. Read `vendor-report-rules.md` and choose `malware` or `apt`
2. Output following the corresponding section order
3. Still **MUST** include the §0 Evidence chain; the `malware` / `apt` flavors additionally **MUST** include an IOC table
4. Static analysis of binary samples **MUST** include import-table Evidence (consistent with the radare2/ida/malware hard gates)

## 1c. Vulnerability technical analysis (thin `vuln` overlay)

When the task is **OS/component vulnerability, patch comparison, CVE technical analysis**, or the user explicitly requests a "vulnerability technical analysis report":

1. Read `vendor-report-rules.md` §3b and use the thin `vuln` section order (**not** the malware/apt full-text flavor)
2. **MUST** include: affected scope, reproduction within authorization or an explicit n/a, crash/root-cause or patch-difference Evidence, protection/patch recommendations
3. **MUST** include §0 Evidence→Finding→Path
4. **MUST NOT** expand PoCs on unauthorized targets or copy external exploitation weaponization details

## 2. Penetration Test Report Template

```markdown
# [Target] Penetration Test Report

> Test date: YYYY-MM-DD
> Test scope: [URL / IP / application name]
> Authorization status: [authorized / CTF / learning environment]

## 1. Executive Summary

<!-- One paragraph: what was tested, what was found, risk level -->

## 2. Test Scope

| Item | Details |
|------|------|
| Target | |
| Test type | Black box / gray box / white box |
| Test window | |
| Tools | |

## 3. Findings Summary

| # | Vulnerability name | Risk level | Status |
|---|---------|---------|------|
| 1 | | High/Medium/Low/Info | Validated/Pending |

## 4. Vulnerability Details

### 4.1 [Vulnerability name]

**Risk level**: High / Medium / Low

**Description**:

**Impact**:

**Reproduction steps**:

1. ...
2. ...
3. ...

**Evidence**:

```
<!-- request/response/screenshot/payload -->
```

**Remediation**:

## 5. Attack Path

<!-- If there is a complete attack chain, draw the path -->

```
Entry → Information gathering → Exploitation → Privilege escalation → Objective achieved
```

## 6. Tools and Environment

| Tool | Version | Purpose |
|------|------|------|
| | | |

## 7. Remediation Summary

| Priority | Recommendation |
|--------|------|
| P0 | |
| P1 | |
| P2 | |

## 8. Appendix

<!-- Full payloads, scripts, configuration files, etc. -->
```

---

## 3. CTF Writeup Template

```markdown
# [Competition] - [Challenge] Writeup

> Category: Web / Reverse / Pwn / Crypto / Misc / Forensics
> Difficulty: Easy / Medium / Hard
> Points: N pts
> Solve time:

## Challenge Description

<!-- Original challenge description -->

## Solution Approach

### Step 1: Information gathering
<!-- What was observed -->

### Step 2: Vulnerability/breakthrough
<!-- What key point was found -->

### Step 3: Exploitation
<!-- How it was exploited -->

## Key Code/Payload

```python
# exploit code
```

## Flag

```
flag{...}
```

## Pitfalls

<!-- Detours taken -->

## Takeaways

<!-- Knowledge points involved in this challenge, for later review -->
```

---

## 4. JS/Web Signature Reverse Engineering Report Template

```markdown
# [Site/App] Signature Parameter Reverse Engineering Report

> Analysis date: YYYY-MM-DD
> Target endpoint: [URL]
> Signature field: [field name]

## 1. Target Request

```http
POST /api/xxx HTTP/1.1
Host: example.com

param1=xxx&sign=<target field>
```

## 2. Location Process

### 2.1 Breakpoint/Hook method
<!-- How the signature generation site was found -->

### 2.2 Call stack
<!-- Key call chain -->

## 3. Algorithm Recovery

### 3.1 Algorithm type
<!-- HMAC-SHA256 / AES / custom / ... -->

### 3.2 Parameter construction
<!-- Which fields participate in signing, ordering rules, separators -->

### 3.3 Key source
<!-- Hardcoded / returned by an API / derived from a timestamp / ... -->

## 4. Local Reproduction Code

```javascript
// Node.js reproduction
```

## 5. Verification Result

<!-- Compare the signature generated by the reproduction code with the actual request -->

## 6. Anti-Scraping/Risk Control Notes

<!-- Rate limits, device fingerprints, environment checks, etc. -->
```

---

## 5. Documentation Output Standards

### Output Location

- Documents go to the **user's current project directory** by default (not the skill package directory)
- File name format: `YYYY-MM-DD_[type]-[target short name]-report.md`
- If the user's project has a `docs/` directory, prefer placing it under `docs/`

### Output Timing

The AI invokes this skill to generate documents automatically at the following points:

1. A reverse engineering task is complete and core conclusions have been produced
2. A penetration test is complete and vulnerabilities have been found and validated
3. A CTF challenge is solved and the flag obtained
4. The user explicitly asks to "write a report/document"

### Quality Requirements

- Every code block must be directly runnable or have clear context
- No placeholder/TODO (if a part is genuinely incomplete, mark it "to be completed" and state why)
- Key findings must be supported by evidence (command output, screenshot description, code excerpts)
- Reproduction steps must let a third party reproduce independently
