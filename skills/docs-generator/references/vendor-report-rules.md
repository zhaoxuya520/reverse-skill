# Vendor Report Rules (professional-vendor report structure overlay)

> Issue #65 question 2.  
> **Extract structure and writing rules only; copying any vendor report body text, charts, real IOC examples, or long passages is forbidden.**  
> This file is an **overlay**: it does not replace the task templates in `security-report-templates.md`, and does not weaken §0 Evidence→Finding→Path.

Structure references (public samples, skeleton only):

| Flavor | Main reference | Scenario |
|--------|--------|------|
| `malware` | Huorong Security virus/technical analysis reports | Clearly ordinary trojans, white-plus-black (signed loader + malicious payload), phishing droppers, malicious samples |
| `apt` | Kaspersky Securelist / APT campaign reports (e.g. MATA) | APTs, group campaigns, multi-stage infection chains, industry targeting |

Principle: **templates favor precision over quantity** — only 2 vendor full flavors (`malware` / `apt`) + Base universal elements + **optional thin overlay** (e.g. `vuln` vulnerability technical analysis). Ordinary reverse engineering, penetration testing, CTF, and JS reports keep the task template and are not disguised as malware reports by default; `vuln` is **not** a third default full flavor.

---

## 0. When to Enable

When `docs-generator` produces a **security** report (reverse engineering / malware / penetration wrap-up / the user explicitly asks for a "professional report" or "vendor style") it **MUST** read this file. Choose a vendor flavor only when task evidence or an explicit user request supports it; otherwise use `flavor = null` and overlay only the universal professional elements on the original task template.

| Signal | Flavor / Overlay |
|------|------------------|
| APT / group / campaign / multi-stage C2 / industry targeting / ICS / spear-phish campaign | `apt` |
| Clear malicious sample, trojan, data stealer, white-plus-black, impersonation site | `malware` |
| The user explicitly requests vulnerability/patch/CVE technical analysis, or the task evidence is OS/component vulnerability research | `flavor = null` + **thin overlay `vuln`** (see §3b) |
| Ordinary APK/ELF/PE/Mach-O reverse engineering, algorithm analysis, firmware analysis, penetration testing, CTF, JS signing | `flavor = null`; use the original task template and the minimal set of universal professional elements |

When the user explicitly specifies "follow Kaspersky/APT", "follow Huorong/virus report", or "follow vulnerability technical analysis", that overrides automatic selection.  
**Forbidden** to default ordinary malware/APT/ordinary reverse engineering into the `vuln` outline.

---

## 1. Universal Professional Elements (Base)

The Base elements below apply by report type. Those marked **MUST** cannot be omitted; elements tied to a specific flavor must not appear in unrelated tasks just to fill the template. When there is no applicable content, use `n/a` and state the reason.

| # | Element | Requirement |
|---|------|------|
| G1 | Executive summary / overview | **MUST**: 3–8 sentences: what was analyzed, the most severe conclusion, impact surface, recommended action |
| G2 | Scope and authorization | **MUST**: link to the case `scope.md` (see template §0.1) |
| G3 | Evidence→Finding→Path | **MUST**: see `security-report-templates.md` §0 and `skills/ops/evidence-finding-path.md` |
| G4 | IOC table | `malware` / `apt` **MUST**; other tasks include it only when relevant indicators exist |
| G5 | Recommendations / handling | `malware` / `apt` **MUST**: at least 1 actionable recommendation; other tasks follow the original task template |
| G6 | Appendix metadata | **SHOULD**: tools and versions, sample hashes, complete reproduction commands |
| G7 | ATT&CK mapping | **MUST** (under `apt`; `n/a` + reason when no technique applies); other tasks **SHOULD** |

### 1.1 Minimum IOC table columns

```markdown
| Type | Value | Context | First/last seen | Source evidence | Confidence |
|------|----|--------|---------------|----------|--------|
| file_sha256 / file_md5 / domain / ip:port / url / mutex / path / registry | … | where found | YYYY-MM-DD / n/a | E-id | high/med/low |
```

### 1.2 Copyright and Safety Boundaries

- Do not paste vendor PDF/web page paragraphs or figure captions as your own analysis.
- Use placeholders for real tokens, internal URLs, and customer identifiers.
- Unauthorized targets must not be given directly exploitable attack-step details (follow case scope / RULES).

---

## 2. Flavor: `malware` (Huorong style · explicit choice)

**Narrative goal**: let the reader understand within 5 minutes "what it is → how it arrived → what the sample does → how to handle it → which IOCs exist".

### 2.1 Recommended section order

```markdown
# [Title: one-sentence threat characterization]

> Analysis date / analyst / sample identifier (hash)

## 1. Overview
(G1: discovery channel, disguise technique, core technical points, whether the product can detect/remove it — write n/a if unknown)

## 2. Attack / infection flow
(Flow diagram: Mermaid or step list; corresponds to Path `path_type=attack`)

## 3. Sample analysis
### 3.1 Sample provenance
### 3.2 Static analysis
(**MUST** include import table / basic identity Evidence: E-imports or equivalent; see radare2/ida/malware hard gates)
### 3.3 Dynamic analysis / behavior
(n/a + reason when there are no dynamic conditions)
### 3.4 Core findings (Findings table or numbered list, linked to evidence_ids)

## 4. Emergency handling
(Execute only within the authorized scope: confirm scope and preserve evidence first — samples, memory, process tree, network connections, and logs — then isolate the host; after the owner approves, terminate processes, isolate/remove files, check hosts/startup entries, run a full scan, and re-verify — never delete files before evidence is preserved.)

## 5. Summary
(Risk reminders and prevention for ordinary users/operations)

## 6. IOC information
(G4 table)

## 7. Evidence chain summary
(§0: E / F / P / Timeline; may be merged into §3.4 but fields may not be omitted)

## 8. Appendix
(Tool versions, reproduction commands, script paths)
```

### 2.2 Style

- Chinese for Chinese-speaking users by default; conclusion first, details after.
- Layer static analysis by "component/phase"; avoid unstructured long log pastes.
- Handling steps must be independently executable; no empty filler such as "raise security awareness".

---

## 3. Flavor: `apt` (Kaspersky Securelist style)

**Narrative goal**: tell the campaign-level story clearly — who hit whom, when, and with what chain; how the investigation progressed; how components divide the work; and what defenders can use to detect it.

### 3.1 Recommended section order

```markdown
# [Campaign/cluster name]: [one-sentence impact]

> Date / team / industry and geographic scope (if known)

## 1. Executive summary
(G1: time window, victim profile, entry point, family/cluster attribution, duration, most important conclusion)

## 2. The infection chain
(Staged: delivery → exploit/loader → main implant → post-exploitation/stealing; explicitly state "limited visibility" for unknown segments.
Corresponds to Path; a chain diagram is recommended)

## 3. Incident investigation
(Investigation narrative: key turning points, internal proxy/C2 characteristics, how the scope was expanded; link to Timeline)

## 4. Interesting findings
(3–7 non-obvious points, each linked to E-id / F-id where possible)

## 5. Technical analysis
### 5.1 Component overview table (loader / trojan / stealer / …)
### 5.2 Per-component behavior and configuration
### 5.3 Static points (including import table/packing/persistence Evidence)
### 5.4 Network and C2
(ATT&CK table G7 may be attached)

## 6. Detection and mitigation
(Detection approach / hunting leads / mitigation priority; not empty slogans)

## 7. IOC
(G4; grouped by type)

## 8. Evidence chain summary
(§0 fields)

## 9. Appendix
(Sample list and hashes, tool versions, public reference IDs; do not copy external report body text)
```

### 3.2 Style

- Be honest about the timeline and "visibility limits".
- Interesting findings ≠ a repeat of the overview; write the truly critical anomalies from the investigation.
- Analyze components in a table: role / persistence / C2 / dependencies, then expand.

---


## 3b. Thin overlay: `vuln` (vulnerability technical analysis · optional)

> Issue #65 addition. The structure references the outline of public "OS/component vulnerability technical analysis" reports; **only the section skeleton is extracted**, and copying PoC messages, exploitation details, or unauthorized attack steps from screenshots/body text is forbidden.  
> It is not a third default full flavor; overlay it only on vulnerability research tasks or when the user explicitly requests it.

**Narrative goal**: the reader can quickly see "who is affected → how to confirm/reproduce (within authorization) → root cause and patch difference → how to mitigate".

### Recommended section order

```markdown
## 1. Vulnerability overview
### 1.1 Affected scope (version/component/configuration prerequisites)
### 1.2 Vulnerability reproduction (authorized environment; steps repeatable by a third party; no weaponization-tutorial tone)

## 2. Vulnerability analysis
### 2.1 Crash / anomaly analysis (Evidence: crash logs, trigger conditions)
### 2.2 Patch analysis (diff/guard conditions/fix points — linked to E-*)
### 2.3 PoC or trigger analysis (only material already held within the authorized scope; a protocol/input-construction-level explanation suffices)

## 3. Protection recommendations
### 3.1 Mitigations (configuration/mitigation switches etc.)
### 3.2 Official patches and verification

## 4. Evidence → Finding → Path (may be merged into sections or kept as a standalone table)
```

### Hard constraints

- **MUST** scope/authorization: reproduction and PoC expansion are forbidden on unauthorized targets
- **MUST** E/F/P: reproduction, crash, and patch conclusions all link to evidence_ids
- **MUST NOT** treat `vuln` as a default shell for malware/APT
- **MUST NOT** copy exploitation code or complete attack-weaponization steps from external reports/screenshots
- IOC table: appears only when network/file indicators exist; otherwise n/a or omit

---
## 4. Hooking into Existing Task Templates

| Task template (`security-report-templates.md`) | Overlay method |
|------------------------------------------|----------|
| 1. Reverse engineering report | `flavor = null` by default; keep the original "static/dynamic/reproduction" skeleton and import-table hard-gate Evidence; apply §2 only for clearly malicious samples |
| 2. Penetration test report | `flavor = null`; add the applicable G1–G3 from Base, align attack paths with §0 Path, do not force IOC |
| 3. CTF Writeup | `flavor = null`; keep the original challenge, solution approach, and reproduction structure; do not force IOC/ATT&CK |
| 4. JS/Web signature reverse engineering | `flavor = null`; use the original overview → locate → algorithm → reproduction skeleton; do not apply malware |
| Malware / APT special | Explicitly choose the `malware` or `apt` full-text skeleton |

**Conflict resolution**: §0 Evidence chain fields and the scope gate **always take priority**; a flavor changes only narrative order and professional wrapping and must not remove E/F/P.

---

## 5. Selection Pseudocode

```
if user_requests_kaspersky or apt or threat_campaign:
    flavor = apt
elif user_requests_huorong or vir_report or explicit_malware:
    flavor = malware
else:
    flavor = null  # original task template + applicable Base elements
overlay = null
if user_requests_vuln_tech_report or cve_patch_analysis:
    overlay = vuln  # thin only; never a third default full flavor
emit(base_report)
if flavor in (malware, apt):
    emit(report with flavor outline)
elif overlay == vuln:
    emit(report with vuln thin outline)
```

---

## 6. Completion Checklist (self-check at the end of writing)

- [ ] A flavor or an explicit "task template + minimal set" was chosen
- [ ] G1 overview exists and is not empty filler
- [ ] §0 E/F/P fields are complete
- [ ] `malware` / `apt` reports have an IOC table (or n/a + reason)
- [ ] `malware` / `apt` reports have actionable recommendations/handling
- [ ] Tasks without a flavor were not forced into malware/APT-only sections
- [ ] `vuln` is enabled only for vulnerability tasks; includes overview/analysis/protection skeleton and E/F/P; no unauthorized PoC weaponization
- [ ] No pasted vendor text, no placeholder/TODO
- [ ] Hard-gate Evidence such as the import table has entered static/technical analysis (if binary analysis was performed in this task)

---

## 7. Source Registration

- Kaspersky Securelist, "Updated MATA attacks industrial companies in Eastern Europe": <https://securelist.com/updated-mata-attacks-industrial-companies-in-eastern-europe/110829> (structure reference; accessed: 2026-08-11)
- Huorong Security public technical article entry: <https://www.huorong.cn/> (site entry; accessed: 2026-08-11. The specific article URL, title, and access date should be registered on actual citation)
- ATT&CK technique IDs serve only as normalized mapping and must be supported by Evidence from this engagement; IOCs from external reports must not be carried into the current report automatically.

---

## 8. Non-goals

- Do not maintain additional full-text templates for Mandiant/CrowdStrike/QiAnXin etc. (the structure is already covered for common needs by the two flavors + optional thin overlay).
- Do not upgrade `vuln` to a default full-text flavor on par with malware/apt.
- Do not automatically crawl vendor sites to fill reports.
- Do not lower the Evidence contract or the authorization scope because of a flavor.
