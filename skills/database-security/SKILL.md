---
name: database-security
description: Use for authorized database security assessment covering PostgreSQL/MySQL/MSSQL/Mongo/Redis exposure, authz, UDF/command paths, and misconfiguration review.
---

# Database Security Assessment

## ACTION REQUIRED (run immediately after reading)

1. `NOW`: read precedent-pentest; **destructive statements are forbidden on production databases** unless explicitly permitted
2. `NOW`: scope must state the instance, account privileges, and whether writes/deletes are allowed
3. `NEXT`: client tool paths
4. `ACT`: exposure surface → authentication → authorization → configuration → exploit chain verification (safe)

## When to use

- Unauthenticated database access / weak passwords / bound to 0.0.0.0 by mistake
- Excessive privileges, dangerous features (xp_cmdshell, COPY PROGRAM, UDF)
- Lateral movement: from application account to DBA
- NoSQL injection and Redis file writes, etc. (authorized environments)

## Workflow

```text
□ Network exposure and TLS
□ Account roles and grantees
□ Access control on sensitive tables
□ Dangerous configuration: file_priv, xp_cmdshell, load_file
□ Whether audit logging is enabled
□ Backup and snapshot permissions
```

## Toolchain

| Tool | Purpose |
|------|------|
| Official CLI | Connect and enumerate |
| sqlmap | Injection verification (authorized) |
| nuclei | Known-exposure templates |
| Cloud RDS console audit | Configuration |

## References

- `references/db-misconfig-checklist.md`
- `../pentest-tools/` `../cloud-k8s/`

## Routing context

**Upstream**: MASTER R35  
**Downstream**: OS command obtained → attack-chain; cloud-hosted → cloud-k8s

## Completion checklist

- [ ] Was unauthorized write/delete avoided?
- [ ] Are configuration issues distinguished from exploitable chains?
- [ ] Checklist?
