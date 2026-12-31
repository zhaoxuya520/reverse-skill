# Timeline + WorkItem / Coverage

> Replayable engagement record (Z3r0 timeline idea) + coverage checkboxes (WorkItem idea).  
> Everything lands in **`work/<case>/`** (gitignored by the repo), never in the skill package body.

## Directory conventions

```text
work/<case>/
  scope.md           # contract (ops/scope-contract.md)
  timeline.md        # append-only, never edit historical entries
  workitems.md       # work items and coverage
  evidence/          # raw artifacts (screenshots, pcap, logs)
  notes/
  report/            # final report draft or copy
```

Initialize:

```powershell
powershell -File skills\scripts\case-init.ps1 -Hint "full pentest" -CaseName "acme-2026"
```

## timeline.md format

Each record is **append-only**:

```markdown
## {ISO-8601} | {role} | {phase}
- action:
- command_or_ref:
- result_summary:
- artifacts: []      # relative paths under this case
- evidence_ids: []   # E-xxx when promoted
- decision_delta: [] # only decisions changed since the previous transition
- carry_forward_refs: [scope.md] # unchanged authoritative state is referenced, not re-serialized
- next:
```

**MUST NOT** delete or rewrite existing `##` time blocks (correct with a new entry + `corrects: {timestamp}`).

### Decision delta boundary

`scope.md`, `workitems.md`, and existing Evidence are the current authoritative state. `timeline.md` records transitions and does not duplicate full snapshots.

- Every real stage/turn transition **MUST** write `decision_delta`; list only the decisions that actually changed from the previous state to the current one and affect subsequent actions. Write `[]` when nothing changed.
- Unchanged route, auth, scope, network profile, tool capability, and existing hypothesis/Evidence **MUST NOT** be expanded again for handoff; reference the authoritative file or entry in `carry_forward_refs`.
- The consumer **MUST** first resolve `carry_forward_refs`, then overlay `decision_delta` onto the working context; the delta must not be treated as full state.
- A genuine decision boundary exists only when there are two or more materially different, evidence-supported branches and the user's choice would change the next action; deterministic transitions continue directly without restating context just to manufacture a menu.

Representative transition: if auth/scope/route are unchanged for `Triage -> Static`, record only `decision_delta: [phase=triage->static]` and inherit the remaining state via `carry_forward_refs: [scope.md, evidence/E-triage.md]`.

## workitems.md template

```markdown
# Work Items

| ID | title | role | targets | surface | status | evidence | notes |
|----|-------|------|---------|---------|--------|----------|-------|
| WI-001 | Port scan edge | cie | {ip} | network | done | E-001 | |
| WI-002 | Auth bypass check | cpe | /api/login | web | blocked | | need creds |

status: pending | in_progress | blocked | done | cancelled

## Coverage
- [ ] Recon complete for in_scope assets
- [ ] Critical/High candidates triaged
- [ ] Validated findings have Evidence
- [ ] Path documented (attack/call/solve)
- [ ] Timeline continuous (no silent gaps >1 major phase)
- [ ] Report exported via docs-generator
- [ ] field-journal written (anonymized)
```

## attack-chain / pentest hooks

| Skill | MUST |
|-------|------|
| `attack-chain/` | Create a case directory for multi-phase tasks; update workitems + timeline at the end of each phase |
| `pentest-tools/` | At least 1 timeline entry after each tool batch; findings → Evidence draft |
| Other RE skills | Timeline recommended; at minimum complete the Evidence chain before writing the report |

## Differentiators

- Agent-friendly plain text, diff/review friendly  
- Cross-referenceable with tool-index command paths  
- No WebSocket live streaming dependency; paste the timeline into the report when needed  
