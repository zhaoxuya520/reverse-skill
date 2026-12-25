# reverse-skill identity declaration (relative to Z3r0)

> This file pins down **who we are**. It absorbs Z3r0's ideas on evidence/scope/division of labor/timeline, but **does not** become a Z3r0 platform.

## We are

| Dimension | reverse-skill |
|------|----------------|
| Form | **Skill routing package** — methodology + tool bootstrap for any AI client (Claude/Cursor/Codex…) |
| Entry | `RULES.md` → `MASTER-ROUTING` / `master-route.ps1` → sub-skill |
| Tool truth | `tool-index.md` + `bootstrap-manifest.json` (local paths, no guessing) |
| Evolution | `field-journal/` sanitized experience write-back |
| Artifacts | Markdown report + `work/<case>/` local engagement directory (gitignored) |
| Deployment | Just `git clone`; no mandatory PG/UI/Docker pool |

## We are not

| Z3r0 has | reverse-skill **deliberately does not** |
|---------|---------------------------|
| React operations console | ❌ |
| FastAPI control plane + WebSocket sessions | ❌ |
| PostgreSQL evidence store | ❌ |
| LightRAG service | ❌ |
| Docker host pool / noVNC control proxy | ❌ (may **document** optional sandbox profiles) |
| Multi-Agent process runtime | ❌ (only **role → skill mapping + handoff protocol**) |

## What we learn from Z3r0 (scaled-down implementation)

| Idea | reverse-skill form |
|------|-------------------|
| Authorization and project boundaries | `ops/scope-contract.md` → per-case `scope.md` |
| Evidence→Finding→Path | `ops/evidence-finding-path.md` + report template |
| Specialist division of labor | `ops/role-map.md` (Lead/cie/cpe/cre… → skill) |
| Replayable | `work/<case>/timeline.md` append-only |
| WorkItem/coverage | `workitems.md` + coverage checkboxes |
| Complete sandbox tooling | `ops/sandbox-profile.md` vs bootstrap-manifest |
| Egress control | `network_profile` field (offline/lab/authorized) |

## Differentiators (must be preserved)

1. **Three-axis routing + PRIMARY fast path** (target type / intent / toolchain)  
2. **bootstrap installs tools on demand**, across Windows/Kali/Linux/macOS  
3. **MCP-friendly** (IDA/Burp/jshook/anything-analyzer)  
4. **field-journal sanitized evolution**  
5. **Compliance engineering**: ACTION REQUIRED / completion self-check / no fake stops  

## Healthy relationship with Z3r0

```text
Z3r0 = red team operating system / team collaboration platform
reverse-skill = Agent's security engagement router + manual

Possible future: mount this package's skill content into Z3r0 sandbox-local skills
Now: works fully with a zero-dependency Z3r0 install
```

## Relationship with "800+ community micro-skills"

- **Do not** submodule giant skill libraries (poisoning surface and maintenance cost, see `skill-supply-chain.md`)  
- **Do** maintain `references/community-security-skills.md` as an index and borrowing rules  
- **Do** use `domain-coverage-map.md` to prove: deep skills + routing > stacking fragmented skills  
- External skill installation: AST10 mindset + trust only curated sources (e.g. Trail of Bits curated)  
