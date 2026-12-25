---
name: fidelity-verification-layering
description: Fidelity verification of a 1:1 clone must be layered three deep: implemented or not → values match → response structure matches. The first two all-green still miss field-level differences
metadata:
  type: project
---

# Fidelity verification needs three layers (first two all green, only the third caught the problems)

**Date**: 2026-10-16
**Scenario category**: Web / API (1:1 clone acceptance)
**Target**: `{target_domain}` (original site) and its in-house clone

## Background

The clone had already been completed via another independent path. To accept its fidelity, check layer by layer, **each layer giving a different conclusion**:

| Layer | What it checks | Result |
|---|---|---|
| **L1 implemented or not** | Are all endpoints/features present | 22/22 full coverage → looks fine |
| **L2 values match** | Do key constants match the original (tiers, coefficients, enums, time limits) | **character-for-character identical** (including self-check traces like "previously a 0.675 fitted value, corrected to match the original") → looks very thorough |
| **L3 response structure matches** | The **response body field structure** of each endpoint | **3 differences caught** — one endpoint missing 8 fields, two others missing 2-3 each |

**Examples of L3 findings** (the general shape of this class of problem):
- Config endpoint: the clone returned 6 fields, the original returns 11 — **missing** `usage` / `constants` / `uploadBlocked` / `suspendedUntil` / a second set of constants …
- Knowledge-base endpoint: **missing** `categories` / `quota` / `revealedToday` (quota and "number revealed today" — the basis for the frontend showing "how many more you can view")
- Asset endpoint: **missing** `total` / `quota`

**Why L1/L2 all-green still has problems**: L1 only asks "is it there", L2 only asks "are the values right".
**Missing field structure** violates neither "has an implementation" nor "values are correct" — it only becomes visible when the **response body field sets** of both sides are placed side by side.

## Layered verification method (directly reusable)

**The right way to do L3**: call **read-only endpoints** directly on a **logged-in** real page and capture the real response structure.

```js
(async () => {
  const out = {};
  const G = async (p) => {
    const r = await fetch(p, { credentials: 'include' });
    let j = null; try { j = await r.json(); } catch {}
    return { status: r.status, ok: j && j.ok,
             topKeys: j ? Object.keys(j) : null,
             dataKeys: j && j.data && typeof j.data === 'object'
               ? (Array.isArray(j.data) ? `[array ${j.data.length}]` : Object.keys(j.data))
               : null };
  };
  out['config'] = await G('/api/<service>/config');
  return JSON.stringify(out, null, 1);
})()
```
Then compute the **set difference** against the fields returned by the corresponding handler in the clone.

**Two kinds of information you also pick up along the way**:
- **Unified response envelope**: measured as `{ok:true, data}` / `{ok:false, error}` — usable as a site-wide contract baseline
- **Parameter validation behavior**: on a missing required parameter, does it return **400 + `{ok:false,error}`** or **200 + empty array**? Both styles must be aligned

## Security boundaries (mandatory during L3)

- **GET only**. Generative/revealing POST endpoints (`score` / `cards` / `convert` / `kb/:id/reveal` etc.)
  **consume quota or cause side effects**; before scripting them, run **one** to see whether the response has `charged` / `quota` fields,
  and the moment it is billable, stop and truthfully tell the user how much was consumed.
- **Do not treat static extraction as final**: the clone-side fields were statically scraped from code, may miss uncovered return branches,
  or fields may be supplied by **other endpoints**. The report must state "needs confirmation from the other party, not final".

## Reusable patterns

**Verification depth determines what you can find**:
"is it there" → "is it right" → "**does it look the same**".
The first two layers are cheap and easily all-green, **most likely to make people wrongly conclude "the clone is done"**;
the third layer requires hitting real APIs and costs more, but is usually the real fidelity gate.

## Evolution actions

- [x] Added pitfalls entries

## Environment info

- OS: win32 x64 ｜ Tool versions: Chrome 155 / Node 26

---

<!-- [evolution stats] New patterns this time: 1 (three-layer fidelity verification) | Toolchain issues fixed this time: 0 -->
