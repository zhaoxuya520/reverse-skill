---
name: api-security
description: Use for authorized security assessment of REST, GraphQL, WebSocket, or SOAP APIs, including discovery, authentication, authorization, rate-limit, and CI/CD testing.
---
# API security testing

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-pentest.md` — confirm that this skill's actions are authorized routine work
2. `NOW`: confirm whether the current task falls inside this skill's scope
3. `NEXT`: read `../tool-index.md` and verify tool availability and real paths
4. `NEXT`: when a tool is missing, call bootstrap; never guess paths
5. `ACT`: enter the first workflow step and execute it; do not stop at acknowledgment

> Covers the full REST / GraphQL / WebSocket / SOAP protocol range
> 10-phase methodology, from discovery to CI/CD integration

## Scope

- REST API security testing (OpenAPI/Swagger-driven or blind)
- GraphQL security auditing (introspection, batched queries, alias overload)
- WebSocket security testing
- JWT / OAuth 2.0 authentication testing
- BOLA/IDOR/BFLA authorization flaw detection
- API rate-limit bypass and DoS testing

## 10-phase testing flow

### Phase 1: API discovery and reconnaissance

```text
Active discovery:
[ ] Vespasian: headless-browser crawl -> auto-generate OpenAPI 3.0 / GraphQL SDL specs
[ ] Entropy --discover: extract endpoints from robots.txt + JS files
[ ] Kiterunner / ffuf: brute-force undocumented endpoint paths
[ ] Check common paths: /swagger.json, /openapi.json, /graphql, /api-docs

GraphQL introspection (three-tier attempt):
  1. Standard introspection query
  2. Minimized query (bypass a WAF that blocks the full one)
  3. Only __schema { types { name } } (minimal probe)
```

### Phase 2: Authentication testing

```text
JWT analysis (jwt_tool / Burp):
[ ] alg:none attack: set the header to "alg":"none" and blank the signature
[ ] Key confusion: RS256 public key -> HS256 symmetric key
[ ] Weak HMAC key cracking: jwt_tool -C -d wordlist.txt
[ ] Expiry/claim tampering: modify exp/iat/sub/role claims
[ ] kid injection: ../../etc/passwd -> HMAC signature bypass

OAuth 2.0:
[ ] redirect_uri manipulation -> authorization code leak
[ ] CSRF via a missing state parameter
[ ] Token leaking through the Referer header
[ ] Missing PKCE detection

GraphQL authentication:
[ ] Mutation over a GET request bypasses authentication (CSRF)
[ ] Batched-query authentication bypass
```

### Phase 3: Authorization testing (BOLA/IDOR/BFLA)

```text
BOLA (object-level authorization bypass):
[ ] Enumerate numeric IDs: /user/1 -> /user/2 -> /user/3
[ ] Enumerate UUIDs
[ ] Enumerate usernames/emails
[ ] Burp Autorize: dual-session replay comparison

BFLA (function-level authorization bypass):
[ ] A normal user executing admin APIs
[ ] HTTP method switching: GET -> PUT -> PATCH -> DELETE
[ ] API version downgrade: /v2/admin -> /v1/admin
[ ] Batch operation injection: {"users": [1,2,3]} -> {"users": [1,2,3,admin_id]}

Tools: Burp Autorize, AuthMatrix, Entropy (malicious_insider persona)
```

### Phase 4: GraphQL specifics

```text
Introspection leak -> information exposure check
Alias overload -> 100+ aliases DoS
Batched queries -> 10+ concurrent queries DoS
Field duplication -> __typename x 500
Directive overload -> recursive @skip/@include
Circular queries -> deeply nested introspection recursion
Field suggestions -> information leak via error messages
GraphiQL/Playground exposed -> public IDE risk
GET mutations -> CSRF risk
Tracing/debug mode -> metadata leak

Tools: FireTail, Escape DAST, api.sh (Phases 1-3)
```

### Phase 5: REST input validation

```text
[ ] HTTP method switching: GET->POST->PUT->DELETE->OPTIONS->PATCH
[ ] Content-Type tampering: JSON->XML->multipart
[ ] NoSQL injection: {"username": {"$gt": ""}}
[ ] SSRF via URL parameters: webhook URL/avatar URL/import URL
[ ] XXE in XML endpoints
[ ] Parameter pollution: /api?role=user&role=admin
[ ] Mass assignment: add is_admin: true to the request body
```

### Phase 6: Business logic and differential testing

```text
[ ] Entropy compare: diff v1 vs v2 API -> status-code changes/removed fields/latency regressions
[ ] Multi-role workflow testing: admin/user/readonly permission matrix
[ ] Coupon/points/price manipulation
[ ] Race conditions: concurrent requests for TOCTOU
```

### Phase 7: WebSocket testing

```text
[ ] Endpoint discovery
[ ] Message injection (inject payloads, prototype pollution)
[ ] Oversized message handling
[ ] Type confusion
[ ] Cross-site WebSocket hijacking (CSWH)
```

### Phase 8: Rate limiting and DoS

```text
[ ] Rate-limit bypass via headers: X-Forwarded-For, X-Real-IP
[ ] Path variants: /api/ -> /api -> /Api/ -> /API/
[ ] Slowloris low-bandwidth exhaustion
[ ] GraphQL batched deeply nested query DoS
[ ] IP rotation testing (ProxyCat proxy pool)
```

### Phase 9: Data exposure

```text
[ ] Response over-exposure: compare API response vs UI rendering
[ ] Pagination enumeration: ?page=1&limit=10000
[ ] Error-message information leak: stack traces/internal paths/SQL errors
[ ] GraphQL nested traversal reaching unauthorized data
[ ] OpenAPI spec exposing sensitive endpoints
```

### Phase 10: CI/CD integration

```text
[ ] Entropy --ci --watch: re-run automatically when the spec changes
[ ] Escape DAST: block the build automatically by severity threshold
[ ] Persist findings as regression tests
[ ] StackHawk (developer-first, ZAP core)
```

## Toolchain

| Tool | Purpose | Where |
|------|---------|-------|
| Vespasian | Traffic -> OpenAPI/GraphQL spec | GitHub: praetorian-inc/vespasian |
| Entropy | LLM-generated attack scenarios, 5 personas | GitHub: arjinexe/entropy-chaos |
| Escape DAST | Business-logic security testing | escape.tech |
| api.sh | 8-phase all-protocol attack pipeline | GitHub: Sharon-Needles/api |
| FireTail | 12 GraphQL-specific tests | firetail.ai |
| jwt_tool | Comprehensive JWT testing | GitHub: ticarpi/jwt_tool |
| Burp Autorize | Dual-session authorization comparison | Burp BApp Store |

## References

- `references/rest-graphql-testing.md` — in-depth REST + GraphQL testing
- `references/jwt-oauth-testing.md` — JWT + OAuth security testing

## Task-completion self-check (MUST pass before claiming completion)

- [ ] Did I execute every workflow step (rather than only reading them)?
- [ ] Did I use real tool paths from `tool-index`?
- [ ] Did I produce reproducible evidence (commands/scripts/screenshots/report)?
- [ ] Did I complete and write back the checklist items RULES requires?
