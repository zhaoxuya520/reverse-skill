---
name: email-security
description: Use for authorized email security review including phishing analysis, header authentication (SPF/DKIM/DMARC), BEC patterns, and mailbox token abuse research.
---

# Email Security & Phishing Analysis

## ACTION REQUIRED (run immediately after reading)

1. `NOW`: confirm authorization (sample email analysis / tenant configuration review)
2. `NOW`: do not re-deliver malicious samples to real users
3. `ACT`: header authentication → content/URL → attachment sandbox → tenant control-plane recommendations

## When to use

- Phishing email decomposition and IOCs
- SPF/DKIM/DMARC configuration assessment
- BEC business email compromise patterns
- OAuth app phishing / mailbox token abuse (combine with llm/cloud identity)
- Security awareness exercise design (authorized)

## Workflow

```text
□ Full raw headers: Received chain, From/Return-Path consistency
□ SPF/DKIM/DMARC alignment results
□ URL sandboxing and attachment statics (combine with malware-analysis)
□ Brand impersonation and reply-to address discrepancies
□ Tenant: anti-phishing policy, external tagging, MFA, OAuth app consent
```

## Toolchain

| Tool | Purpose |
|------|------|
| Mail client "View source" | Headers |
| dig/nslookup | SPF/DMARC records |
| urlscan / sandbox | Links and attachments |
| Tenant admin center | Policies |

## References

- `references/email-auth-checklist.md`
- `../malware-analysis/` `../attack-chain/` (phishing stage) `../windows-ad/` (tokens)

## Routing context

**Upstream**: MASTER R36  
**MUST NOT**: mass-send test phishing to third-party domains without authorization

## Completion checklist

- [ ] Are header authentication conclusions complete?
- [ ] Are IOCs detectable (combine with threat-hunting)?
- [ ] Checklist?
