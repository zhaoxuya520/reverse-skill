# 2026-10-09 Android APK offline authorization chain and embedded payload analysis

## Scenario category

Android APK / offline static analysis / Kotlin coroutines / Smali fallback / embedded native payload

## Reusable workflow

1. First pin down the original APK's SHA-256, ZIP CRCs, DEX, native libraries, and key assets inventory.
2. Use JADX and Apktool together; Java handles high-level location, Smali confirms facts about key methods.
3. Find the input entry from the login layout and Activity, then recover the authorization data flow along the coroutine class, request builder class, and response model.
4. When JADX emits `Method not decompiled` for a key coroutine method, go straight to the corresponding Smali method; do not guess from incomplete Java.
5. Stream-decompress gzip or other wrapped native asset streams and compute only magic, size, hash, entropy, and characteristic strings; do not execute the payload.
6. Pin Manifest, Java, Smali, scripts, and payload as separate Evidence, then form Findings and a callflow Path.

## Key Evidence patterns

- E-001: original sample hash, ZIP integrity, and content inventory.
- E-006: list of methods JADX did not fully recover, justifying the switch to Smali.
- E-007: request types, proof data, response fields, and success result pinned from Smali.

## Core Finding

The authorization flow can be recovered as "UI input → coroutine login method → local proof Map → encrypted transport request → token/expiry/concurrency limit → local session state". If key methods fail to decompile, Smali provides sufficient call-chain evidence, but the real backend rules still require separately authorized isolated dynamic analysis.

## Pitfalls and improvements

- When PowerShell reads Markdown, regex line endings must tolerate `\r\n`; otherwise pinned hashes may be falsely reported as mismatched.
- Entropy of the compressed file and of the decompressed payload must not be conflated; reports should state which object was measured.
- Do not run embedded scripts, ELF, or APK, or connect to their backend, without approval; static conclusions must explicitly flag the dynamic verification gap.

## Privacy handling

This file records no real sample paths, package names, domains, certificate subjects, third-party app names, tokens, or user data.
