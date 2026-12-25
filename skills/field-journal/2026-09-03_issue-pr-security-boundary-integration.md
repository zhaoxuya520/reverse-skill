# 2026-09-03 Multi Issue/PR security boundary integration

## Scenario

Maintaining a public security skill routing repo: the local main worktree has many user changes and is behind remote, and you must review multiple open PRs, resolve historical Issues, add features, publish a security review, and ensure GitHub status and cross-platform CI close the loop.

## Reusable patterns

1. **Dirty worktree isolation:** fetch remote first, then create a separate worktree from `origin/main`; all PR merges, conflict resolution, testing, and commits happen in the isolated directory.
2. **Preserve PR attribution:** merge accepted PR heads into the integration branch as merge commit parents; after the final fast-forward push to main, GitHub automatically marks the corresponding PRs merged/closed.
3. **State freezing:** record each PR's head SHA before merging; re-fetch before pushing, require remote main to still equal the review baseline, and verify every accepted PR head is an ancestor of the final HEAD.
4. **Reviewing under AV quarantine:** for payload docs that Defender may quarantine, do not rely on worktree files; use `git show :path` / Git index blobs for hashing, linking, and content-boundary checks.
5. **Reference vs. executable layering:** passive Markdown/JSON payloads may stay, but executable scripts must not reference them; CI pins corpus hashes, a binary allowlist, symlinks, dangerous patterns, and GitHub Action full SHAs.
6. **Do not blindly merge feature PRs:** beyond running the original PR's tests, also check cross-instance state, path/port isolation, and new mainline constraints. This time the IDA keepalive file was not isolated per port; it was fixed in the merge commit.
7. **Issue cleanup needs justification:** first post a traceable conclusion on each Issue, then close it as completed / duplicate / not_planned; never omit the explanation under the pretext of "batch cleanup".

## Pitfalls

| Problem | Cause | Handling |
|---|---|---|
| PR shows mergeable on GitHub, but merging into latest mainline still has semantic conflicts | PR base is behind, and several PRs modify the same CI/routing files | Simulate the merge locally, resolve against the latest SSoT, then rerun the full test set |
| AV deletes payload worktree files, so ordinary scans miss them | Markdown extensions can also hit signature heuristics | Read from Git index blobs; never "skip because it cannot be read" |
| Binary Ninja MCP's origin is easily mistaken for official | The MCP project is a community GPL plugin, not a Vector 35 official component | State the origin explicitly in the skill, review the commit, bridge version, and loopback binding |
| Git Bash cannot faithfully simulate Linux Python→bash subprocesses | Windows CreateProcess resolves system `bash.exe`/WSL first | Run Bash syntax and direct contracts locally; defer final judgment to Ubuntu/macOS CI |

## Verification

- Routing regression: 175/175
- Windows PowerShell 5.1 and PowerShell 7: P0, encoding, Evidence, IDA, smoke all passed
- Python: case-review, doc links, repository security all passed
- Bash: syntax, case workflow, new Binary Ninja routing passed
- GitHub: Windows, Ubuntu, macOS, Gradle Wrapper Validation all passed
- Remote open Issues / PRs: 0 each

## Environment

- OS: Windows
- Git: isolated worktree + PR head ancestor verification
- CI: Windows, Ubuntu, macOS
- Data handling: public repo metadata and sanitized method notes only
