# Community evolution: contributing experience to the main repo

## Mechanism

After you complete a project and generate a field-journal entry, the AI asks:

```
✅ Experience recorded to field-journal/

📤 Contribute this experience to the community main repo?
- Data has been sanitized per the template (domains/IPs/Tokens/PII replaced)
- Only new files under field-journal/ will be submitted
- Your private files such as tool-index, scope, and findings will not be submitted
- After contributing, other users can reuse your experience too

Reply "yes" to submit, "no" to skip.
```

## Contribution flow

```text
1. AI generates the field-journal entry (already sanitized)
2. AI asks the user whether to contribute
3. User agrees → AI performs these steps:
   a. Check that sanitization is complete (double-confirm no real domains/IPs/Tokens)
   b. Check for duplicates against existing main-repo entries (read _index.md only, ~200 token)
   c. If not a duplicate → create a PR to the main repo
   d. PR title format: [field-journal] YYYY-MM-DD scenario type - keywords
4. GitHub Actions auto-review:
   - ✓ Only field-journal/*.md modified
   - ✓ No prompt injection signatures
   - ✓ No unsanitized API key/token
   - ✓ No executable code
   - ✓ File size < 50KB
5. Review passes → auto-merge (no manual action by repo maintainers)
6. Review fails → auto-comment explaining why; the PR stays open awaiting fixes
```

### Safety guarantees

| Threat | Protection |
|------|------|
| Modifying non-journal files | Actions checks the changed-files whitelist |
| Prompt injection | Regex detects signatures like "ignore previous"/"you are now" |
| Malicious code disguise | Detects `#!/`, `import`, `exec(`, `eval(` etc. |
| Unsanitized token | Regex detects AWS key/npm token/GitHub token patterns |
| Junk data | 50KB per-file cap |
| Flood of junk PRs | GitHub's built-in rate limit + optional CODEOWNERS review |

## Technical implementation

### Option 1: GitHub CLI (recommended)

```bash
# 1. Fork the main repo (if not forked yet)
gh repo fork &lt;your GitHub username&gt;/&lt;repo name&gt; --clone=false

# 2. Create a contribution branch locally
git checkout -b contribute/journal-YYYY-MM-DD-keyword

# 3. Add only field-journal files
git add skills/field-journal/YYYY-MM-DD_*.md
git add skills/field-journal/_index.md

# 4. Commit
git commit -m "[field-journal] scenario type: keyword summary"

# 5. Push to the fork
git push origin contribute/journal-YYYY-MM-DD-keyword

# 6. Create the PR
gh pr create --repo &lt;your GitHub username&gt;/&lt;repo name&gt; \
  --title "[field-journal] YYYY-MM-DD scenario type - keywords" \
  --body "## Contribution\n- Scenario: xxx\n- Keywords: xxx\n- Sanitization confirmed: ✓\n\n## Data safety statement\nThis entry has been sanitized per the template and contains no real target information."
```

### Option 2: direct push (if the user has write access to the main repo)

```bash
git checkout -b contribute/journal-YYYY-MM-DD-keyword
git add skills/field-journal/YYYY-MM-DD_*.md
git add skills/field-journal/_index.md
git commit -m "[field-journal] scenario type: keyword summary"
git push origin contribute/journal-YYYY-MM-DD-keyword
gh pr create --repo &lt;your GitHub username&gt;/&lt;repo name&gt; \
  --title "[field-journal] YYYY-MM-DD scenario type - keywords" \
  --body "Sanitization confirmed: ✓"
```

## Deduplication rules (low token cost)

Before submitting, the AI **only needs to read the single file `_index.md`** for deduplication; it does not need to read the full content of each journal entry.

### Deduplication flow

```text
1. Read the main repo's field-journal/_index.md (usually only a few dozen lines)
2. Extract this entry's: scenario category + keyword list
3. Search _index.md for existing entries under the same scenario
4. Keyword matching:
   - Overlap ≥ 3 keywords → treat as duplicate, do not submit
   - Overlap 1-2 keywords → possibly a variant, may submit
   - No overlap → entirely new scenario, submit directly
```

### Why this is enough

- `_index.md` has a fixed format: `- [date] short name — keywords: k1, k2, k3`
- Each entry is one line; 100 entries is only 100 lines
- The AI only needs string matching, not full understanding
- Token cost: reading _index.md ≈ 200-500 token (vs reading all journals ≈ 10000+ token)

### If _index.md is unavailable

If the main repo's _index.md cannot be fetched (network issues etc.), submit directly and let the main-repo maintainers deduplicate manually.

## Files allowed in a submission

**Whitelist** (only these files may appear in a PR):
- `skills/field-journal/YYYY-MM-DD_*.md` (new experience entries)
- `skills/field-journal/_index.md` (index update)

**Blacklist** (must never appear in a PR):
- `tool-index.*` (contains local user paths)
- `pentest-tools/templates/scope.md` (contains target info)
- `pentest-tools/templates/findings.md` (contains vulnerability details)
- `pentest-tools/templates/progress.md` (contains operation records)
- `.claude/` (user config)
- `.kiro/` (user config)
- Any `.env`, `*.key`, `*.pem` file

## Sanitization double-check

Before submitting, the AI must scan the files to be committed and confirm they contain none of:

- [ ] Real domains (other than `example.com`/`target.example.com`)
- [ ] Real IPs (other than `10.x.x.x`/`192.168.x.x`)
- [ ] Raw Token/Cookie/API Key
- [ ] Raw phone numbers/emails/usernames
- [ ] Company names/product names (if they are SRC targets)

If any item is found unsanitized, stop the submission and ask the user to fix it.

## Value to the user

- The experience you contribute helps other users avoid the same pitfalls
- The richer the main repo's field-journal, the smarter every user's AI becomes
- Your contribution is retained in _index.md (anonymously, scenario and keywords only)
