# [seed] Web API unauthenticated access + IDOR

## Scenario category
Pentest

## Target overview
Black-box test a web app's REST API and find unauthenticated access and IDOR vulnerabilities.

## Full execution chain

1. Recon: Nmap scan → port 443 runs Nginx + a backend API
2. Directory discovery: FFUF fuzzing → find the `/api/v1/` path
3. API enumeration: visit `/api/v1/docs` → Swagger docs exposed
4. Auth analysis: register two test accounts A and B
5. Test IDOR: use account A's token to access account B's resource → success (horizontal privilege escalation)
6. Test unauthenticated access: drop the Authorization header → some endpoints still return data (unauthenticated access)
7. Confirm impact: verify arbitrary users' personal info can be read (name, email, phone)
8. Evidence collection: save request/response screenshots, sanitize, and compile the report

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| FFUF blocked by WAF | Request rate too high, triggering throttling | Lower the rate `-rate 10`, add `-H "User-Agent: Mozilla/5.0..."` | 10min |
| Swagger docs 404 | Path is not the standard /swagger | Try `/api/v1/docs`, `/api-docs`, `/openapi.json` | 5min |
| Unsure whether IDOR succeeded | Returned data has no obvious user identifier | Compare the two accounts' responses and find the user_id field difference | 15min |
| Report rejected by SRC | Only screenshots submitted, no complete repro steps | Add curl commands + full request/response | 20min |

## Toolchain findings

- FFUF is faster than Gobuster but needs rate control to avoid bans
- Exposed Swagger/OpenAPI docs are the fastest way to enumerate an API
- IDOR testing must use two of your own accounts against each other; never touch other people's data
- SRC reports must include reproducible curl commands, not just screenshots

## Key code/commands

```bash
# Directory discovery
ffuf -u https://target.example.com/api/v1/FUZZ -w /path/to/SecLists/Discovery/Web-Content/api/api-endpoints.txt -rate 10

# IDOR test
# Use account A's token to access account B's resource
curl -H "Authorization: Bearer <token_A>" https://target.example.com/api/v1/users/USER_B_ID

# Unauthenticated test
curl https://target.example.com/api/v1/users/USER_B_ID
# If it returns 200 + data → unauthenticated access
```

## Improvement suggestions for this package

- pentest-tools should add a dedicated "API pentest" checklist
- src-hunter's IDOR playbook is useful but lacks guidance on "how to determine IDOR impact scope"

## Reusable patterns/script snippets

**Three-step API unauthenticated test**:
```text
1. Normal request (with token) → record the normal response
2. Drop the token → see whether data is still returned (unauthenticated)
3. Swap in another user's token → see whether access succeeds (privilege escalation)
```

**Quick IDOR verification**:
```text
1. Register two accounts A and B
2. Obtain A's resource ID and B's resource ID
3. Request B's resource ID with A's token
4. If B's data is returned → IDOR confirmed
```

## Evolution actions
- [ ] No routing matrix update needed
- [ ] No bootstrap-manifest update needed
- [ ] No sub-skill doc update needed

## Environment info
- OS: Windows (local) → target Linux server
- Tool versions: FFUF 2.x, curl, Burp Suite
- Target platform: Web API (REST, JSON)

## Sanitization requirements
This entry is seed data written from public technique patterns and involves no real target.

---
<!-- [community contribution] Seed data, no PR needed -->
