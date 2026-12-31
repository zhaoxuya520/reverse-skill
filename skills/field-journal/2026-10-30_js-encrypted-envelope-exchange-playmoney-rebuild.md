# Passive recon of a public exchange + live card-table site, and a play-money rebuild with a "fully controllable, real-time admin backend"

> Date: 2026-10-30
>
> Scenario: Web / JS reverse (R3 js-reverse) + real-time protocol analysis + local rebuild (multi-agent swarm)
>
> Sanitization: target domains, brands, accounts, tokens, and encryption keys are described by placeholders or category; no raw captures included.

## Scenario category

JS signing/encrypted envelope + packet capture analysis + local rebuild

## Target overview

Public passive observation only: extract the information architecture, API shape, and real-time pacing of a sports exchange (match odds / bookmaker / fancy) plus live dealer card tables (dt20 / teen20 / lucky7 etc.),
then rebuild it with an own brand and virtual chips (no real money involved): Next.js player frontend + Next.js admin backend + Spring Boot Modulith backend.
The requirement is that the admin can control all frontend content and backend betting logic in real time.

## Scope summary (sanitized)

- auth_basis: public_passive_observation (no site authorization; active testing excluded)
- network_profile: read-only browsing of public pages + public demo login; separate Chrome profile recorded via CDP
- asset_types: [web, frontend_js, encrypted_api_envelope, websocket_score_feed, screenshot]

## Roles

- lead_role: lead (coordinator)
- specialists: [cie (bundle/realtime analysis), cre (product/odds math), ui-analyst, multiple implementation workers]

## Full execution chain

1. master-route picks R3; case-init states `public_passive_observation` and out_of_scope (no scanning, no brute force, no touching payments); only start capturing after case-guard passes.
2. Separate Chrome profile + CDP (port-isolated) recording: first pass CF on the logged-out home page, then 22 static routes, the sports list, 5 events, 11 card tables; use a detached script for long single tasks to avoid the 10-minute tool timeout.
3. All API responses are AES envelopes; the key hides in obfuscated preamble code. Write an offline decoder (sending no extra requests to the live site) to batch-decode the recorded traffic.
4. From decoded samples, measure the real-time pacing: odds poll about every 500 ms, card tables about every 700 ms, scores go over a separate socket (revision/baseRevision deltas). Based on this, design STOMP push + per-topic seq + Redis replay buffer + REST snapshot fallback.
5. Evidence E-001..E-009 SHA-256 + review_case `--verify-hashes --strict` passes (Gate G1); anonymized copies land in the project Docs.
6. Spec first: backend-contract (module table + migration number ranges + build isolation), realtime (envelope/replay/auth), casino (provably fair algorithm + cross-language test vectors), domain-model, PRD, then distribute to workers.
7. Multiple workers implement in parallel (identity/wallet/cms/realtime/admin/sportsbook/casino + two frontends); the coordinator independently re-verifies each (isolated build directories, Testcontainers, real HTTP + real JWT) before committing per module.
8. Phase 7: 2,000 STOMP subscriber fan-out load test; security self-audit S-01..S-08b all fixed with regression tests; Playwright e2e covers "admin action -> takes effect on the frontend without refresh"; measurable visual consistency checks per the recon's must-match rules.

## Evidence chain summary (sanitized)

| E-id | severity | status | source_type | Reusable command pattern | Linked Finding |
|------|----------|--------|-------------|----------------|--------------|
| E-003 | n/a | observed | network | `node recorder.mjs --cdp 9333 --out runs/r03 --routes routes.txt` (CDP passive recording) | F-001 |
| E-006 | n/a | validated | file | `node decode.mjs runs/r03/*.json --key-from preamble.js > decoded.ndjson` (offline envelope decode) | F-002 |
| E-008 | n/a | observed | runtime_visual | `node crawl.mjs --tables tables.txt --shots 1440,390` (UI baseline + tokens sampling) | F-004 |

## Finding / Path summary

- top_finding: the site's "real time" is actually high-frequency polling plus an AES envelope; the rebuild switches to push (STOMP + seq + replay), dropping latency from polling-cycle level to sub-second, and the admin can control it directly.
- path_type: callflow
- path_one_liner: admin action -> module service (audit written in the same transaction) -> after-commit publish -> Redis seq/buffer/fan-out -> STOMP -> frontend merges by seq, gaps go to REST replay or snapshot.

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| Worker does not persist for a long time; context lost after session interruption | Big task conceived in one go; the session was paused or interrupted | Require "persist per slice" (migration -> domain -> controller -> test); after interruption start a new worker and state explicitly "finish and verify on the existing files, do not rewrite" | ~1 h cumulative |
| JWT `adm` (= can enter the admin panel) treated as "platform admin", causing the proxy layer to read all-platform data beyond its scope | One boolean carried two semantics: "audience" and "data scope" | Split into `console()` (audience) and `globalScope()/canReach()/scopePath()` (scope); write an HTTP regression test that must fail on the old code before fixing | ~40 min |
| Frontend/backend field names mismatch (marketId/selectionId/limits/delaySec vs id/minStake/betDelaySec) | The UI guessed field names from the spec; the backend used its own domain names | Put a single wire normalizer in the shared SDK; both frontends go through it; unit tests use real backend samples | ~25 min |
| Parallel builds overwrite each other's target/ | Multiple workers running mvn at once | Use an env var to give each worker its own build directory (e.g. `{build_dir_env}=target-<name>`) | ~15 min |
| Player login/accept rules bumped the optimistic-lock version, causing an occasional 409 in the immediately following admin lock | Used entity save for "bookkeeping" updates | Change bookkeeping fields to a native targeted UPDATE without touching version; add regression tests | ~15 min |
| Next keeps the previous route's hidden DOM; e2e selectors match two elements | Client-side route cache | Restrict assertions to `:visible`; use different test ids for duplicated desktop/mobile components | ~10 min |

## Toolchain findings

- CDP direct-connect to a logged-in separate profile passes CF more easily than a fresh headless instance, and does not pollute the daily browser.
- Node 22 ships WebSocket: a dependency-free STOMP 1.2 framer can run a 2,000-connection load test, p99 182 ms, 0 loss.
- Spring Modulith's ModularityTests effectively blocks cross-module direct coupling; put the shared kernel in port interfaces (FeatureFlags, ApprovalGateway, RealtimePublisher).
- Provably fair: HMAC-SHA256 byte stream + rejection sampling (no modulo bias) + reverse Fisher-Yates. Java and browser-side TS align card by card using the same test vectors; e2e recomputes the hash and the deal inside the browser.

## Key code/commands

```
# Evidence integrity
python skills/case-review/scripts/review_case.py {case_root} --verify-hashes --strict
# Isolated build + targeted tests
{build_dir_env}=target-<name> ./mvnw -q -Dtest='ModularityTests,<Module>IntegrationTest' test
# Full gate (incl. e2e)
scripts/verify.sh --e2e
# Fan-out load test
node tools/load/ws-load.mjs --url ws://{remote_host}:{port}/ws --topic /topic/site-config --clients 2000 --trigger ./publish.sh
```

## Improvement suggestions for this package

- The R3 route could add an "encrypted API envelope" sub-branch: locate the key in the preamble code first and decode offline, avoiding extra requests to the target.
- The case-init template could add default out_of_scope values for "rebuild-type tasks" (do not copy brand/assets/copy, do not wire real-money payments).
- For multi-agent scenarios, suggest adding a hard step to role-map: "the coordinator must independently re-verify worker output" (isolated build directory + real HTTP tests).

## Reusable patterns/script snippets

- "Audience vs scope" separation: `console()` only decides whether the admin panel can be entered; all data queries go through `globalScope()/canReach()/scopePath()`.
- Real-time push trio: per-topic monotonic seq + Redis bounded buffer (200 entries / 10 min) + gap replay or `{reset:true}` to trigger a REST snapshot.
- After-commit publishing: rolled-back changes are never broadcast; audit writes use `Propagation.MANDATORY` in the same transaction as the business logic.

## Evolution actions

- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs
- [x] Added pitfalls entries (this item)
- [ ] No update needed

## Environment info

- OS: macOS (colima 4 CPU / 6 GB)
- Tool versions: Node 22, JDK 21, Spring Boot 4.1, Next.js 16, Postgres 17, Redis 7, Playwright (system Chrome)
- Target platform/version: public web (Angular frontend + encrypted JSON API + score socket), capture date 2026-10-29

---
<!-- [evolution stats] New patterns this time: 3 | Toolchain issues fixed this time: 0 -->
<!-- [community contribution] User consent obtained; submitting a PR per CONTRIBUTE-BACK.md -->
