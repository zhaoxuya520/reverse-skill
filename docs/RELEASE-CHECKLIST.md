# Release checklist

> Verify each item before every release. Version source of truth: the VERSION file must match the latest released version in CHANGELOG.md (the CI version-check job verifies this automatically and fails on mismatch).

## Release steps

1. [ ] Confirm the [Unreleased] section of CHANGELOG.md is complete (Keep a Changelog grouping: Added / Fixed / Security / Removed)
2. [ ] Change ## [Unreleased] to ## [x.y.z] — YYYY-MM-DD, and update the compare link from ...HEAD to the new tag
3. [ ] Update the VERSION file to x.y.z in sync
4. [ ] For milestone releases (such as v1.0.0 / v1.1.0), update docs/RELEASE_NOTES_v<x.y.z>.md in sync
5. [ ] Tag: git tag v<x.y.z> + git push --tags
6. [ ] After pushing, confirm CI is fully green (routing 221 baseline + coherence + pin gate + version-check)

## Metadata sync (housekeeping alongside a release)

- Adding/removing a bootstrap capability → sync the capability list in RULES.md / RULES_zh.md / skills/SKILL.md (skills/scripts/bootstrap-manifest.json is the single source of truth, currently 26 items; Kali-specific capabilities are in kali/scripts/bootstrap-manifest.json)
- Adding a field-journal entry → update three places in skills/field-journal/_index.md (scenario classification / high-frequency patterns / entity reverse index) plus the statistics
- Routing rule changes → change only skills/config/routing.json (docs are maintained by generation scripts or at least kept consistent)

> Note: the cumulative <!-- evolution stats --> comment at the bottom of journal entries is no longer maintained by hand (removed on 2026-08-10; the numbers cannot be maintained reliably). Project counts follow _index.md.
