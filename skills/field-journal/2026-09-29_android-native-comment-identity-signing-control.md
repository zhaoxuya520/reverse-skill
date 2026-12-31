# Anonymous lessons from Android legacy-client comment targets and re-sign launch comparison

Status: fix task complete; records the reusable method and verification boundaries.

## Scenario

A legacy Android video client shows image-text posts with a comment count but no comment body, and some portrait videos close the page when switching to fullscreen. The fix task ran on an authorized physical phone; the original sample and old candidates were retained.

## Reusable findings

A visible comment count does not imply a valid comment target. When parsing an old-format card fails, the comment branch may carry an invalid business ID, while the same native feed expansion still holds a usable business identity. First confirm that the content identity matches, the business ID is positive, and the type maps to existing client semantics, then reuse the native comment component; an explicit server comment URI should keep priority. Unknown, conflicting, cross-content, or overflowing inputs must not be force-completed.

Web fallback introduces extra faults. A mobile web page may redirect, and HTTP 200 does not guarantee the expected declarative metadata. Record the response status and limited structural info, but prefer the native business fields already received.

Launch faults after a business patch need a signing comparison that does not touch business code. A comparison matching the original signature format helps narrow container/initialization assumptions; it cannot alone prove that a specific native library is the primary cause. A process surviving briefly at the first prompt also does not count as a recommended home-screen launch passing.

## Verification and boundaries

The two given samples of the final build passed user acceptance on a real device and were linked to the correct content and comment business targets. Parse/type-context regression, original class retention, signing/alignment, and install hashes were recorded separately. Fix acceptance covers only this build, this phone, and the given samples; the original failure encoding and the first caller of the historical native error remain UNKNOWN.

This record contains no real domains, content IDs, accounts, phone serial numbers, local paths, signing keys, original APK, or original phone logs.
