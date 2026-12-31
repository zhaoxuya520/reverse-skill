---
name: threat-hunting
description: Use for blue-team threat hunting, detection engineering with Sigma/YARA, SIEM query design, and incident detection validation.
---

# Threat Hunting & Detection Engineering

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: confirm blue-team/hunting authorization and the data source scope (SIEM, EDR exports)
2. `NOW`: define a hypothesis before querying data; avoid mindlessly scrolling alerts
3. `NEXT`: tools and data access methods
4. `ACT`: hypothesis → query → validation → rule

## When to Use

- Threat hunting (hypothesis-driven)
- Sigma / YARA detection engineering
- Alert tuning, false-positive analysis
- With `malware-analysis/`: sample-side IOCs → detection landing in this skill
- With `digital-forensics/`: case artifacts → lateral hunting

## Workflow

### 1. Build a Hypothesis

```text
Example: an attacker uses living-off-the-land for lateral movement
→ Data sources: Sysmon 1/3/10, Windows Security 4624/4648
→ Success criterion: anomalous parent process or rare account logon source found
```

### 2. Query and Stack

```text
□ Baseline: normal admin behavior time windows and hosts
□ Anomalies: new services, encoded PowerShell, anomalous outbound
□ Correlation: same account logging into many hosts in a short time
```

### 3. Rule Writing

```yaml
# See malware-analysis for the Sigma skeleton; this skill emphasizes:
# - false-positive surface
# - data source field mapping
# - response playbook links
```

### 4. Validation

```text
□ Atomic tests (Atomic Red Team) only in an authorized lab
□ Replay historical logs to validate recall
```

## Toolchain

| Tool | Purpose |
|------|------|
| Sigma CLI / sigmac | Rule conversion |
| YARA | Files/memory |
| SIEM (ELK/Splunk etc.) | Querying |
| osquery | Endpoint hunting |
| Atomic Red Team | Detection validation (lab) |

## References

- `references/hunting-loop.md`
- `../malware-analysis/references/yara-sigma-rules.md`
- `../digital-forensics/`

## Routing Context

**Upstream**: MASTER R27  
**Downstream**: confirmed intrusion → forensics; malicious samples → malware-analysis  
**MUST NOT**: run attack simulations in an unauthorized production environment

## Task Completion Self-Check

- [ ] Is there an explicit hypothesis and conclusion?
- [ ] Do the rules state false positives and data sources?
- [ ] Checklist?