---
name: docs-generator
description: |
  Creates task-oriented technical documentation with progressive disclosure. Use when writing READMEs, API docs, architecture docs, or markdown documentation.
  Also use this skill at the END of any completed reverse engineering, penetration testing, CTF, or security analysis task to generate a formal report in the user's project directory.
  Trigger keywords: write a report, write docs, produce a report, writeup, technical documentation, report, documentation.
---

# Technical Documentation

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: confirm whether the current task falls inside this skill's scope
2. `NOW`: read `../tool-index.md` and verify tool availability and real paths
3. `NEXT`: when a tool is missing, call bootstrap; never guess paths
4. `ACT`: enter the first workflow step and execute it; do not stop at acknowledgment

For writing style, tone, and voice guidance, use `Skill(ce:writer)` with **The Engineer** persona.

## Security / reverse-engineering documentation output

After a reverse-engineering / pentest / CTF / security analysis task completes, this skill produces the formal technical document in the **user's project directory**.

### When it triggers

1. A reverse-engineering task completed with core conclusions (algorithm recovery, signature cracking, bypass approach, and similar)
2. A penetration test completed with discovered and verified vulnerabilities
3. A CTF challenge solved with the flag in hand
4. The user explicitly asks for "a report/document/writeup"

### Template selection

| Task type | Template |
|-----------|----------|
| APK/binary/so reverse engineering | `references/security-report-templates.md` → reverse engineering report |
| Penetration testing / vulnerability research | `references/security-report-templates.md` → penetration test report |
| CTF solving | `references/security-report-templates.md` → CTF writeup |
| JS/Web signature reverse engineering | `references/security-report-templates.md` → signature reverse report |
| Malware / APT / virus analysis report | `references/security-report-templates.md` + **`references/vendor-report-rules.md`** |
| General technical documentation | `references/templates.md` → README / API docs |

### Vendor report structure (Issue #65)

A formal security report **MUST** read `references/vendor-report-rules.md` (structure only; never copy vendor prose). Pick a vendor flavor only when the task evidence or the user explicitly calls for it; ordinary reverse engineering and other tasks use `flavor = null`.

| Flavor / Overlay | When | Primary skeleton |
|------------------|------|------------------|
| `malware` | Clearly malicious samples, trojans, signed-binary abuse, phishing droppers | Vendor-style: overview → flow → sample analysis → response → IOCs |
| `apt` | APT/campaign/group/multi-stage infection chain/sector targeting | Securelist-style: summary → infection chain → investigation narrative → interesting findings → technical analysis → detection and mitigation → IOCs |
| `flavor = null` | Ordinary APK/ELF/PE/Mach-O reverse engineering, algorithm/firmware analysis, pentest / CTF / JS signature work | Original task template + Base common elements; no malware/APT-specific sections |
| thin `vuln` | The user explicitly asks for vulnerability/patch/CVE technical analysis | Overview → impact/reproduction → crash and patch analysis → hardening advice (layered on null, not a third default full flavor) |

Principle: **fewer, better templates** — only 2 vendor full flavors; `vuln` is an optional thin overlay, never a third default full template.
Applies together with §0 Evidence→Finding→Path; on conflict the Evidence contract wins.

### Output conventions

- **Location**: the user's current project directory (not the skill package directory)
- **Filename**: `YYYY-MM-DD_[type]-[target-slug]-report.md`
- **If the project has a `docs/` directory**: prefer placing it there
- **Encoding**: UTF-8
- **Language**: follow the conversation language (Chinese conversation → Chinese report, English conversation → English report)

### Quality requirements

- Every code block must run as-is or carry explicit context
- No placeholders or TODOs
- Every key finding must be backed by evidence
- Reproduction steps must let a third party reproduce independently
- Replace sensitive values (real tokens, passwords, internal URLs) with placeholders
- **MUST** include the Evidence → Finding → Path chain (see `../ops/evidence-finding-path.md` and template §0)
- **MUST** read `references/vendor-report-rules.md`: choose `malware` / `apt` or `flavor = null` (vulnerability tasks may layer a thin `vuln`); with no flavor, emit only the original task template and applicable Base elements — IOCs/ATT&CK are not mandatory
- **SHOULD** reference the case `scope.md` / `timeline.md` (`../scripts/case-init.ps1`)

### Diagram integration

While producing the report, call the `diagram-generator` skill at appropriate points for visual diagrams:

| Report type | Suggested diagrams | Diagram type |
|-------------|--------------------|--------------|
| Reverse engineering report | Function call graph, data-flow diagram | Mermaid flowchart / sequenceDiagram |
| Penetration test report | Attack-path diagram, network topology | Mermaid flowchart / Graphviz |
| CTF writeup | Solution flow diagram | Mermaid flowchart |
| JS signature reverse report | Request-chain sequence diagram, algorithm flow | Mermaid sequenceDiagram / flowchart |

Embed diagrams as Mermaid code blocks in the report markdown so GitHub/GitLab renders them directly.

---

## Core Principles

### 1. Progressive Disclosure

Reveal information in layers:

| Layer | Content | User Question |
|-------|---------|---------------|
| 1 | One-sentence description | What is it? |
| 2 | Quick start code block | How do I use it? |
| 3 | Full API reference | What are my options? |
| 4 | Architecture deep dive | How does it work? |

**Warnings, breaking changes, and prerequisites go at the TOP.**

### 2. Task-Oriented Writing

```markdown
<!-- Bad: Feature-oriented -->
## AuthService Class
The AuthService class provides authentication methods...

<!-- Good: Task-oriented -->
## Authenticating Users
To authenticate a user, call login() with credentials:
```

### 3. Show, Don't Tell

Every concept needs a concrete example.

## Formatting Standards

- **Sentence case headings**: "Getting started" not "Getting Started"
- **Max 3 heading levels**: Deeper means split the doc
- **Always specify language** in code blocks
- **Relative paths** for internal links
- **Tables** for structured data with 3+ attributes

## Quality Checklist

- [ ] Code examples tested and runnable
- [ ] No placeholder text or TODOs
- [ ] Matches actual code behavior
- [ ] Scannable without reading everything
- [ ] Reader knows what to do next

## Anti-Patterns

| Problem | Fix |
|---------|-----|
| Wall of text | Break up with headings, bullets, code, tables |
| Buried critical info | Warnings/breaking changes at TOP |
| Missing error docs | Always document what can go wrong |

## Templates

For README, API endpoint, and file organization templates, see [references/templates.md](references/templates.md).

## Related Skills

- `Skill(ce:writer)` - Writing style, tone, and voice (load The Engineer persona)
- `Skill(ce:visualizing-with-mermaid)` - Architecture and flow diagrams

---

## On-demand bootstrap

This skill depends on no external tool; it is pure text generation, so no bootstrap is needed.

When diagrams must be rendered into the report, it calls the `diagram-generator/` skill.

---

## Routing context

**Upstream entry**: every security/reverse-engineering skill calls this skill automatically when its task completes
**Trigger**:
- Automatic: executed as step 9 of the behavior chain after a task completes
- Manual: the user says "write a report", "produce docs", or "writeup"

**Peer modules**:
- `apk-reverse/` — produce a reverse report after APK work
- `ida-reverse/` — produce a reverse report after binary analysis
- `radare2/` — produce a reverse report after CLI analysis
- `js-reverse/` — produce a signature report after JS signature work
- `reverse-engineering/` — produce a reverse report after general RE work
- `field-journal/` — the report content also feeds the evolution journal

**Security report templates**: `references/security-report-templates.md`
**Vendor report rules**: `references/vendor-report-rules.md` (flavor: malware | apt | null; optional overlay: vuln)
**General doc templates**: `references/templates.md`

## Task-completion self-check (MUST pass before claiming completion)

- [ ] Did I execute every workflow step (rather than only reading them)?
- [ ] Did I use real tool paths from `tool-index`?
- [ ] Did I produce reproducible evidence (commands/scripts/screenshots/report)?
- [ ] Does the report contain Evidence / Finding / Path (the ops contract)?
- [ ] Did I complete and write back the checklist items RULES requires?
