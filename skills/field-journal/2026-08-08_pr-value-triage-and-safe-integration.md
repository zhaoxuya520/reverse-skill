# 2026-08-08 Open PR value triage and safe integration

## Scenario category

Other / repo maintenance / contribution review

## Target overview

Sync with upstream main while preserving uncommitted working tree content, review multiple open PRs, and safely integrate low-risk, high-reuse-value contributions into the local mainline.

## Full execution chain

1. Check the remotes, how far the branch is behind, and working tree changes.
2. Isolate the user's changes with stash, fast-forward to latest mainline, then restore and verify.
3. Fetch the open PR refs, compare commits, file scope, and three-way merge results.
4. Classify contributions containing only sanitized field-journal content as low-risk candidates.
5. For core script PRs, check conflicting files, change size, and duplicate implementations already on mainline.
6. Merge the 4 journal PRs, correct the index uniformly, and run smoke plus routing coherence.

## Pitfall log

| Problem | Cause | Fix |
|---|---|---|
| Pulling mainline would overwrite local index edits | Upstream and the working tree both modify `_index.md` | Isolate with stash, restore after fast-forward |
| Index stats from old PRs overwrite each other | Multiple PRs based on the same stale baseline | Merge content files first, then recompute the index uniformly |
| Large PR looks high-value but cannot be merged directly | Mainline has moved on; core scripts conflict on content | Defer; require a rebase and dedicated testing |

## Reusable patterns

- Layer by "docs vs. executable code" first, then rank by reuse value, conflict surface, and test evidence.
- For journal-only PRs, handle content merging separately from index reconciliation.
- For core infrastructure PRs, conflicts are not a simple text problem; re-verify behavioral equivalence.

## Verification results

- smoke: all passed.
- routing coherence: all passed.
- User working tree content: fully restored, no conflicts.

## Sanitization re-check

Contains no credentials, private targets, user identities, or internal URLs.
