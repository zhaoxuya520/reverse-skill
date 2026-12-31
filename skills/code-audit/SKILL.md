---
name: code-audit
description: Use for authorized source-code security review and SAST workflows including Semgrep, CodeQL patterns, dangerous API hunting, and fix verification.
---

# Source Code Security Audit

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-pentest.md` or the code-audit authorization
2. `NOW`: confirm **source/repository access** (binary with no source → switch to an RE skill)
3. `NOW`: define the language stack and scope (directory/service/PR diff)
4. `NEXT`: tool-index; semgrep etc.
5. `ACT`: threat-model sketch → automated scan → manual validation

## When to Use

- White-box audits, PR/diff security review
- SAST with Semgrep / CodeQL / Bandit / gosec etc.
- Dangerous APIs, injection points, missing authorization, crypto misuse
- Division with `supply-chain-security/`: this skill covers **your own code logic**, supply chain covers dependencies and pipelines

## Workflow

### 1. Scope and Threat Model

```text
□ Trust boundaries: user input, files, deserialization, SSRF, auth middleware
□ High-value assets: authentication, payments, admin surfaces, key handling
```

### 2. Automated Scanning

```bash
semgrep --config auto .
# or the project ruleset
semgrep --config p/owasp-top-ten .
```

### 3. Manual Validation (MUST)

```text
□ For every SAST hit: reachable? exploitable? false positive?
□ Authorization: IDOR/broken access control, missing checks, faulty tenant isolation
□ Injection: SQL/command/template/LDAP
□ Crypto: hardcoded keys, ECB, custom crypto
```

### 4. Deliverables

```text
Finding: location + data flow + PoC + remediation advice
Optional ATT&CK / CWE IDs
```

## Toolchain

| Tool | Language/Scenario |
|------|-----------|
| Semgrep | Fast multi-language rules |
| CodeQL | Deep data flow (GitHub) |
| Bandit | Python |
| gosec / staticcheck | Go |
| SpotBugs / FindSecBugs | Java |

## References

- `references/sast-review-checklist.md`
- `../supply-chain-security/` `../api-security/` `../llm-security/` (agent code)

## Routing Context

**Upstream**: MASTER R26  
**Role**: `ops/role-map.md` cae  
**Downstream**: dependency vulnerabilities → supply-chain; runtime validation → pentest-tools

## Task Completion Self-Check

- [ ] Was each finding manually validated rather than only pasting scanner output?
- [ ] Does it include remediation advice?
- [ ] Was work confined to the authorized repository scope?
- [ ] Checklist?