# 2026-08-20 Flutter APK server-driven ad removal (third-party clone package)

## Scenario category
APK reverse / Flutter AOT patching

## Target overview
Remove server-driven banner/popup ads from a locally owned APK (`{target_app}` 1.0.8, a third-party clone package) and output a re-signed build.

## Scope summary (sanitized)
- auth_basis: user-owned local file, modified for personal use
- network_profile: pure static analysis + local build, no ACT against external systems
- asset_types: [android_apk, flutter_aot_libapp.so]

## Roles
- lead_role: lead
- specialists: []

## Full execution chain

1. Target identification: `{target}.apk` — Flutter 3.4.4 (libapp.so 13MB) + 360 hardening shell (`com.frezrik.jiagu.StubApp`; the real dex is encrypted in a 2.58MB payload at the tail of classes.dex)
2. Static recon: apktool d / jadx → manifest has no third-party ad SDK; scan libapp.so strings → find the server-driven ad system (`ad_slot_key`/`ad_show:`/`wcstream_*` slots, `system/banner/bannerListByMAcct` API)
3. Toolchain setup: gitee prebuilt blutter is ARM64-Linux (unusable) → download blutter-unmgr source → Windows MSVC build (VS2026 BuildTools + cmake + ninja) → compile the dartvm3.4.4_android_arm64 static library (~15min) → blutter.exe analyzes libapp.so → outputs pp.txt/objs.txt/asm/ + frida scripts
4. Ad system recovery: class `qya` (ad model, 11 fields), `pya` (banner list), `GBg` (Map<String,dynamic>→Map<String,List<qya>> parser), all slot keys and API endpoints
5. Patch design (v2 revision): **same-length string replacement** (31 ad strings × 2 ABIs): JSON keys→junk strings (parse returns null), slot keys→junk strings (lookup fails), reporting labels→junk strings. **API path strings are kept unreplaced** (the first version replaced them and the real device hit 404 and hung at startup; see the last pitfall). The client stays self-consistent while the server contract breaks.
6. String table format adaptation: arm64 packed table `[0x80|(len<<1)][chars]`; armv7 object table `[len*2 u32le][chars]`. Prefix validation + longest-string-first to avoid substring overlap (welfare_ad_top/welfare_ad, ad_click:/ad_click).
7. Repackaging: Python zipfile copies 1010 entries (replace libapp.so×2, delete old signature) → zipalign -p 4 → apksigner v1+v2+v3 (debug keystore)
8. Verification: Blutter re-analysis of the patched libapp.so passes (snapshot intact); apksigner verify passes; aapt badging consistent; zip diff only libapp.so+signature; 0 ad strings left inside the APK
9. **Real-device runtime verification (supplementary)**: install on an arm64 device → enters the main screen normally, ads gone; logcat confirms zero Flutter exceptions (see the pitfall log)

## Evidence chain summary
| E-id | source_type | Reusable command pattern | Linked Finding |
|------|-------------|----------------|--------------|
| E-001 | blutter_out/pp.txt | `[pp+0x210a8] String: "wcstream_banner_top"` | F-001 |
| E-002 | patch script | `work/patch_libapp.py` | F-001 |
| E-003 | Blutter re-analysis | `python blutter.py <patched_dir> <out>` exit 0 | F-002 |

## Finding / Path summary
- top_finding: for a Flutter app with server-driven ads, removing ads needs no code-logic change — same-length replacement of the JSON keys/slot keys in the string table is enough; the client stays internally consistent while the server contract breaks; **but API path strings must not be replaced** (the startup flow requests 404 → jsonDecode throws → hangs at startup)
- path_type: solve
- path_one_liner: locate the string table → same-length replacement of ad JSON keys/slot keys (keep API paths) → repackage and sign → verify on a real device with logcat

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| 360 hardening: real Java dex encrypted | jadx only sees shell classes (com.frezrik.jiagu + a.*) | Ad logic is in the Flutter Dart layer (libapp.so); no unpacking needed | 0.5h |
| gitee prebuilt blutter cannot run | The binary is ARM64-Linux (for Termux) | Download blutter-unmgr source and build x64 yourself | 1h |
| Windows build: cmake cannot find cl | %PATH% is expanded at parse time in cmd, overriding the vcvars environment | `cmd /V:ON` + `set PATH=...;!PATH!` delayed expansion | 0.2h |
| `string(REPLACE "/EHsc" ...)` CMake error | REPLACE gets too few arguments when CMAKE_CXX_FLAGS is empty (newer CMake) | Patch in an `if(CMAKE_CXX_FLAGS)` guard (template + generated files) | 0.2h |
| asm missing for obfuscated app ad functions (size=-1) | Blutter fails on obfuscated/complex functions | Abandon code-level patching; switch to string-table replacement | 0.5h |
| Manual pool-entry reference lookup fails | Snapshot pool entries are compressed-pointer encoded with offsets relative to the pool base | Abandon manual encoding reverse; use Blutter pp.txt to locate string objects directly | 1h |
| substring false matches | "welfare_ad" hits inside "welfare_ad_top" | Longest string first + validate prefix bytes (arm64: 0x80\|len<<1; armv7: len*2) | 0.3h |
| ⚠️ **Real device hangs on the startup logo after replacing API paths** | The first version also replaced `system/banner/bannerListByMAcct` → the startup ad fetch hit a nonexistent endpoint → server 404 (error body not valid JSON) → the startup flow's `jsonDecode` threw `FormatException` (logcat `E flutter`) → the Future that enters the home page was interrupted and the UI stayed on the splash screen forever | **Do not replace API path/URL strings**; only replace JSON keys/slot keys/reporting labels. Locate by variable isolation (re-signed control build only) + `adb logcat -d \| grep "E flutter"`; MIUI install interception needs `settings put global verifier_verify_adb_installs 0` | 1h |

## Toolchain findings
- blutter-unmgr (gitee.com/fest_1/blutter-unmgr): the prebuilt package is ARM64-Linux; the source includes `blutter.py` (auto-detects the Dart version + builds + runs in one go)
- Blutter Windows build deps: VS BuildTools (with cl) + cmake (≥3.20) + ninja + ICU/capstone (init_env_win.py downloads automatically)
- The CMakeLists REPLACE bug needs patching (see above)

## Reusable patterns
**General server-driven ad removal flow** (Flutter or native):
1. Decompile to find the ad API endpoint/model key/slot key strings
2. Confirm the string table format (arm64 packed / armv7 object / generic length-prefixed)
3. Same-length ASCII replacement of **JSON keys/slot keys/reporting labels** (preserving offsets) → server contract breaks; **keep API paths**
4. Repackage + zipalign + apksigner (remember to remove the old signature first)
5. Install on a real device + verify with `adb logcat` (watch for uncaught `E flutter` exceptions; ensure the startup flow has no 404)
