# Kali Linux entry (short redirect)

> **Authoritative details live in [kali/README-kali.md](kali/README-kali.md).**  
> This file is only a quick Kali entry point at the repository root, to avoid maintaining duplicate prose alongside `kali/`.

## AI: execute immediately after reading

```text
1. Detect the package root (the directory containing README.md / skills/)
2. Read kali/README-kali.md -> then read kali/RULES-kali.md and execute
3. bash kali/scripts/refresh-tool-index.sh
4. Task routing is shared with Windows: skills/MASTER-ROUTING.md, skills/ops/ (scope gate)
5. Report the configuration result to the user
```

## Human: 30-second start

```bash
cd /path/to/reverse-skill
bash kali/scripts/refresh-tool-index.sh
# detailed bootstrap / MCP: see kali/README-kali.md
```

## Relation to the main package

| Content | Location |
|------|------|
| Shared skills / routing / ops | `skills/`, `RULES.md` |
| Kali scripts and manifest | `kali/scripts/` |
| Full Kali documentation | **[kali/README-kali.md](kali/README-kali.md)** |

General AI guidance still lives in [README_AI.md](README_AI.md) (switch to this directory's docs when choosing the Kali branch).
