---
name: windows-ad
description: Use for authorized Active Directory and Windows identity attacks including Kerberos, AD CS, BloodHound paths, NTLM relay, and domain privilege escalation research.
---

# Windows / Active Directory Security

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-pentest.md`
2. `NOW`: **domain/AD testing requires an explicit authorized scope** (including DCs, whether poisoning/relay is permitted)
3. `NOW`: case-init; write down network_profile and forbidden actions
4. `NEXT`: tool-index (impacket/certipy/bloodhound etc. are often manual installs)
5. `ACT`: start from identity enumeration and the BloodHound graph; do not open with destructive exploitation

## When to Use

- Domain penetration, Kerberoasting, AS-REP, delegation
- AD CS (ESC1–ESC8 etc.) certificate attacks
- BloodHound / SharpHound attack paths
- NTLM Relay / Coercer forced authentication
- Local privilege escalation into a domain path (Potato etc. as a pivot)

## Relationship with attack-chain

- **Multi-stage from internet to domain controller** → PRIMARY can still be `attack-chain/`; this skill is the **AD specialist**
- **Already inside the domain, focused on identity** → PRIMARY = this skill

## Workflow

### 1. Enumeration

```bash
# Examples with Impacket / built-in tools (requires credentials and authorization)
nxc smb <range> -u user -p pass
bloodhound-python -d domain.local -u user -p pass -c All -ns <DC>
```

### 2. Common Paths (graph first, then exploitation)

```text
□ Kerberoast / AS-REP → offline cracking
□ ACL abuse (GenericAll/WriteDacl)
□ Delegation (unconstrained/constrained/resource-based)
□ AD CS template misconfiguration → Certipy
□ Relay: LLMNR/NBT-NS + ntlmrelayx (confirm authorization)
```

### 3. Credentials and Lateral Movement

```text
□ secretsdump / lsassy / mimikatz (strict authorization and cleanup)
□ PtH / PtT / golden ticket only within an authorized red-team scope
□ Write Evidence for every step; await user confirmation for high-risk actions
```

## Toolchain

| Tool | Purpose |
|------|------|
| BloodHound / SharpHound | Path graph |
| Certipy | AD CS |
| Impacket / NetExec | Lateral movement and enumeration |
| Rubeus / Mimikatz | Tickets and credentials (authorized) |
| Coercer / Responder | Forced authentication / poisoning |

## References

- `references/ad-attack-paths.md`
- `../pentest-tools/references/network-attack-defense.md`
- `../attack-chain/`
- seeds: `field-journal/seed-005_ad-certipy-esc1.md` `seed-007_ntlm-relay-coercer.md` `seed-013_kerberoasting-spn.md`

## Routing Context

**Upstream**: MASTER R24  
**Downstream**: reporting `docs-generator`; EDR research `edr-bypass-re`  
**MUST NOT**: DCSync / golden ticket against production without authorization

## Task Completion Self-Check

- [ ] Was there a graph/enumeration before exploitation?
- [ ] Are reproducible commands recorded and redacted?
- [ ] Were scope prohibitions respected?
- [ ] Checklist?