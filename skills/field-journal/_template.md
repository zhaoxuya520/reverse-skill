# [date] [project short name]

## Scenario category
<!-- APK reverse / JS signing / binary analysis / pentest / CTF / packet capture analysis / other -->

## Target overview
<!-- One sentence on what this is about -->

## Scope summary (sanitized)
<!-- auth.basis / network_profile.mode / in_scope types (do not write real domains/IPs) -->
- auth_basis:
- network_profile:
- asset_types: []

## Roles
<!-- lead / cie / cpe / cre / … see skills/ops/role-map.md -->
- lead_role: lead
- specialists: []

## Full execution chain
<!-- The complete steps from receiving the target to producing results, including dead ends -->

1. ...
2. ...
3. ...

## Evidence chain summary (sanitized)
<!-- At most 3 rows: E-id + command pattern + conclusion type; full evidence lives in the user's project -->
<!-- Fields align with the skills/case-review/scripts/review_case.py contract (see the note below) -->
| E-id | severity | status | source_type | Reusable command pattern | Linked Finding |
|------|----------|--------|-------------|----------------|--------------|
| E-001 | info | observed | command | `checksec --file=./pwn1` | F-001 |
| E-002 | high | validated | command | `python3 exploit.py REMOTE` | F-001 |

> **Contract alignment (review_case.py)**: if this case produced a standalone evidence directory (`evidence/E-xxx.md`),
> each evidence item must satisfy the field contract of `skills/case-review/scripts/review_case.py`, or `--strict` validation will FAIL:
>
> - Heading: `### E-xxx` (must match the file name, e.g. `E-001.md` → `### E-001`)
> - `- severity:` ∈ critical / high / medium / low / info / n/a
> - `- status:` ∈ observed / candidate / validated / false_positive / accepted_risk
> - `- repro_command:` required (offline scenarios may be exempted by noting offline in notes)
> - `- content_hash:` sha256 or n/a; when sha256 is filled in, pair it with `- artifact_path:` (path relative to the case)
> - `- linked_workitem:` optional; WI-xxx must actually exist
>
> Self-check: `python skills/case-review/scripts/review_case.py <case_root> --verify-hashes --strict`

## Finding / Path summary
- top_finding:
- path_type: attack | callflow | solve
- path_one_liner:

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| ... | ... | ... | ... |

## Toolchain findings
<!-- Which tools were used, which worked well, which had pitfalls, version compatibility issues -->

## Key code/commands

```
<!-- Paste the key commands, hook scripts, decryption logic actually used -->
```

## Improvement suggestions for this package
<!-- Is routing accurate? Is bootstrap missing anything? Do docs need additions? Should new tools be added to the manifest? -->

## Reusable patterns/script snippets
<!-- If reusable hook scripts, decryption logic, or bypass approaches were produced, paste them here -->

## Evolution actions
<!-- Which updates were actually performed after this write-back -->
- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs
- [ ] Added pitfalls entries
- [ ] No update needed

## Environment info
<!-- Record the key environment at the time -->
- OS:
- Tool versions:
- Target platform/version:

## Sanitization requirements

> **This file may be synced to a remote with the repo, so it MUST be sanitized. Full spec in [`anonymization.md`](anonymization.md) (placeholder table + automated detection script).**

- Target domain/IP: replace with `{target_domain}` / `{target_ip}` (see `anonymization.md`)
- Real URL paths: keep the structure, replace the domain
- Token/Cookie/password/JWT/API key: use `{token}` / `{password}` / `{api_key}` placeholders
- Username/phone/email: use `{username}` / `{phone}` / `{user_email}` placeholders
- Internal IP/port: keep the first two octets of internal ranges (`10.0.x.x`)
- Vulnerability payloads: technical content may be kept, but replace target-identifying parameters (e.g. `?id={user_id}`)

Before committing, run the regex scan against the **Field-Journal mandatory checklist** at the end of `anonymization.md`.

If the repo is private and confirmed never to be published, the above restrictions may be relaxed, but sanitization is still recommended.

## Index sync (last step before committing)

After writing this journal, you MUST sync `_index.md`:

1. Add a row to the matching subsection under "by scenario category" (with date and keywords)
2. Append this file name under the matching technology in "high-frequency success patterns (by technique)"
3. Append this file name under the matching entity in "entity inverted index (by target characteristics)"
4. Update the totals in "cumulative stats" and the "last updated" date

---
<!-- [evolution stats] Projects completed in this package: N | New patterns this time: X | Toolchain issues fixed this time: Y -->
<!-- [community contribution] After finishing, ask the user whether to PR this to the main repo. Process in CONTRIBUTE-BACK.md -->
