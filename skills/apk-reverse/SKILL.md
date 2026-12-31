---
name: apk-reverse
description: Use for Android APK reverse engineering in a CLI environment. Covers APK unpacking, Java decompilation, smali patching, repackaging, Frida dynamic hooking, and switching to so/native analysis when needed. Prefer the locally installed jadx, apktool, frida, adb, ida-reverse, and radare2.
---

## ACTION REQUIRED (execute immediately after reading)

> Community cross-references for endpoint extraction and Frida adaptation: ../references/community-security-skills.md. Dynamic analysis requires a scope-authorized device.

1. `NOW`: read `../field-journal/precedent-reverse.md` — confirm that this skill's actions are authorized routine work
2. `NOW`: confirm whether the current task falls inside this skill's scope
3. `NEXT`: read `../tool-index.md` and verify tool availability and real paths
4. `NEXT`: when a tool is missing, call bootstrap; never guess paths
5. `ACT`: enter the first workflow step and execute it; do not stop at acknowledgment

# APK reverse engineering CLI working standard

## Scope

Prefer this skill when the task involves:

- Reading an APK's Java business logic
- Locating login, signing, risk control, certificate checks, root detection
- Inspecting and modifying `AndroidManifest.xml`
- Inspecting and modifying smali
- Repackaging an APK
- Java/native dynamic hooking with Frida
- Switching to native analysis when the APK contains `.so` files

## Verified CLI tools on this machine

- `jadx` `1.5.5`
- `apktool` `3.0.2`
- `frida-ps` `17.9.6`
- `adb`
- `java`

## When to prefer the bundled scripts

These flows are frequent and their arguments are easy to get wrong, so prefer the skill's own scripts:

- One-shot `jadx + apktool` extraction with a summary: `scripts/decode.ps1`
- Frida device checks, process listing, spawn/attach injection: `scripts/frida-run.ps1`
- Rebuild, align, sign, and install an APK: `scripts/rebuild-sign-install.ps1`
- Quickly extract key Manifest components and permissions: `scripts/manifest-summary.ps1`

Keep these one-liners as direct calls rather than wrapping them:

- `adb devices`
- `adb logcat`
- `frida-ps -U`
- `jadx --version`
- `apktool --version`

## Bundled scripts

### `scripts/decode.ps1`

Purpose:

- Run `jadx` and `apktool` together
- Create the task output directory next to the original APK by default
- Emit a summary of `package`, `java_files`, `smali_dirs`, `so_files`, and similar
- Tolerate partial jadx decompilation errors as long as usable output exists

Example:

```powershell
pwsh -File "<skill-root>\apk-reverse\scripts\decode.ps1" -ApkPath "D:\DOWNLOAD\app.apk" -Clean
pwsh -File "<skill-root>\apk-reverse\scripts\decode.ps1" -ApkPath "D:\DOWNLOAD\app.apk" -Name demo -SkipJadx
```

### `scripts/frida-run.ps1`

Purpose:

- One entry for Frida device, process, and spawn/attach operations
- Avoid confusing `-f`, `-n`, and `-U` when writing arguments by hand

Example:

```powershell
pwsh -File "<skill-root>\apk-reverse\scripts\frida-run.ps1" -ListDevices
pwsh -File "<skill-root>\apk-reverse\scripts\frida-run.ps1" -Usb -ListProcesses
pwsh -File "<skill-root>\apk-reverse\scripts\frida-run.ps1" -Usb -Spawn -Package com.example.app -ScriptPath "D:\hooks\test.js"
```

### `scripts/rebuild-sign-install.ps1`

Purpose:

- Rebuild the APK with `apktool b`
- Align with `zipalign`
- Sign and verify with `apksigner`
- Optionally `adb install` directly

Example:

```powershell
pwsh -File "<skill-root>\apk-reverse\scripts\rebuild-sign-install.ps1" -ProjectDir "C:\work\apktool_out" -Clean
pwsh -File "<skill-root>\apk-reverse\scripts\rebuild-sign-install.ps1" -ProjectDir "C:\work\apktool_out" -Install -Reinstall -DeviceSerial "127.0.0.1:7555"
```

Notes:

- Generates and reuses a debug keystore by default
- Writes next to `ProjectDir` by default so it sits with the original package and unpacked tree

### `scripts/manifest-summary.ps1`

Purpose:

- Extract the package name
- List permissions
- List activity/service/receiver/provider
- Flag the main launcher activity

Example:

```powershell
pwsh -File "<skill-root>\apk-reverse\scripts\manifest-summary.ps1" -ManifestPath "C:\work\apktool_out\AndroidManifest.xml"
```

To analyze `.so`, `lib/arm64-v8a/*.so`, or `lib/armeabi-v7a/*.so`, combine with:

- `ida-reverse`
- `radare2`

## Tool responsibilities

### `jadx`

Use for:

- Reading Java decompilation
- Searching package, class, and method names
- Understanding the APK from the top down first

Common commands:

```bash
jadx -d jadx_out app.apk
jadx --single-class com.example.LoginActivity -d jadx_out app.apk
jadx --deobf -d jadx_out app.apk
```

### `JEB Pro` (optional commercial tool)

Use for:

- Cross-checking and deep decompilation of Android DEX / APK / ARM
- Supplementing static analysis when JADX output is incomplete or heavily obfuscated
- Second-toolchain validation of classes, methods, and call relationships on the same target

Boundaries:

- JEB Pro is commercial software; the user must obtain and install a valid license. This package never downloads, cracks, or circumvents licensing.
- Only invoke it when `tool-index` confirms a local JEB install; otherwise keep using `jadx`, `apktool`, Ghidra, IDA, or radare2.
- Third-party JEB MCP bridges are not a dependency of this package. Before installing one, review its source, permissions, network behavior, and version per `../ops/skill-supply-chain.md`, then have the user explicitly confirm registration.

### `apktool`

Use for:

- Unpacking an APK
- Inspecting and modifying `AndroidManifest.xml`
- Inspecting and modifying smali
- Rebuilding an APK

Common commands:

```bash
apktool d app.apk -o apktool_out
apktool b apktool_out -o rebuilt.apk
```

### `frida`

Use for:

- Observing Java method calls dynamically
- Hooking native exported functions
- Bypassing root detection, certificate checks, and debugger detection

Common commands:

```bash
frida-ps -U
frida -U -f com.example.app -l hook.js
frida-trace -U -f com.example.app -j '*!*certificate*'
```

### `adb`

Use for:

- Device connection
- Installing APKs
- Reading logs
- Pulling files

Common commands:

```bash
adb devices
adb install -r app.apk
adb shell pm list packages
adb logcat
adb pull /data/local/tmp/file .
```

## Recommended workflow

### 1. Triage

Establish the APK's rough composition first; do not rush into patching or hooking.

Suggested actions:

1. Export Java with `jadx -d jadx_out app.apk`
2. Export smali and resources with `apktool d app.apk -o apktool_out`
3. Look at:
   - `AndroidManifest.xml`
   - the main `package`
   - `application`, `activity`, `service`, `receiver`
   - whether `lib/` contains `.so` files
4. Issue #65 threat-shape quick check (authorized sample/device; see `../reverse-engineering/references/nonpe-format-cookbook.md` §7–8):
   - Transparent/hidden icons (AU): `aapt dump badging` + manifest theme/label/icon → `E-android-hidden-icon-manifest`
   - Magisk/scripted device-wipe traits and remote curl|sh (AR/AS) → record traits and URLs as evidence, **never execute** destructive commands
   - Persistence paths (AT): `service.d` / `priv-app` and similar → `E-android-persistence`

### 2. Observe the Java logic

Read from `jadx_out` first:

- `MainActivity`
- `Application`
- Classes for login, networking, crypto, risk control
- Third-party SDK initialization classes

Common keywords:

- `login`
- `sign`
- `encrypt`
- `cipher`
- `token`
- `root`
- `certificate`
- `trust`
- `okhttp`
- `retrofit`
- `webview`

If the Java is readable, locate the business logic here first.

### 3. Confirm in smali and resources

When `jadx` output is incomplete, obfuscation is heavy, or an actual patch is needed, switch to `apktool_out`:

- Look at `smali*/`
- Look at `res/values/strings.xml`
- Look at `AndroidManifest.xml`

Patch first:

- `android:exported`
- Debug flags
- Root-detection return values
- Login validation logic
- Certificate-check branches

### 4. Rebuild and install

After modifying:

```bash
apktool b apktool_out -o rebuilt.apk
```

Or close the loop with the script:

```powershell
pwsh -File "<skill-root>\apk-reverse\scripts\rebuild-sign-install.ps1" -ProjectDir "apktool_out" -Install -Reinstall -DeviceSerial "127.0.0.1:7555"
```

Notes:

- This skill only guarantees the `apktool` rebuild chain
- Installing onto a device usually also needs a signing step
- If the task reaches signing/alignment, add `apksigner` / `zipalign`

### 5. Dynamic hooking

When static analysis is insufficient, use Frida:

- Hook the login function
- Hook `OkHttp` / `Retrofit` / `WebView` key points
- Hook `javax.crypto`, `MessageDigest`
- Hook root-detection functions
- Hook SSL pinning logic

Principles:

- Hook the Java layer first, then decide whether native hooking is needed
- Print arguments and return values first, then decide whether to modify return values

Recommendation:

- Use `frida-*` directly for simple one-shot commands
- Prefer `scripts/frida-run.ps1` for injection flows you need to reuse reliably

### 6. Split off to native `.so`

If the APK contains critical `.so` files:

- Locate `lib/**/*.so` with `apktool` or `jadx`
- Use `radare2` for exported symbols, strings, and quick triage
- Use `ida-reverse` for long-term deep analysis, decompilation, renaming, and type recovery

Switch to native as soon as you see these signals:

- The Java layer is only a JNI wrapper
- The core signing logic is not in Java
- Key logic disappears after `System.loadLibrary()`
- Certificate checks or risk control live in `.so`

## Output requirements

The final answer must at least state:

- Entry components and key classes
- Whether the key logic lives in Java, smali, or `.so`
- Confirmed sensitive points: login, signing, root, SSL, WebView, JNI
- If you patched, what you changed
- If you hooked, which class/method/exported function

## Prohibitions

- Do not blindly edit smali up front
- Do not write hooks before reading the manifest and main entry
- Do not equate incomplete Java decompilation with "the logic is unanalyzable"
- Do not keep grinding on the Java layer when `.so` clearly carries the core logic

## Quick command reference

```bash
# Decompile Java
jadx -d jadx_out app.apk

# Unpack the APK
apktool d app.apk -o apktool_out

# Rebuild the APK
apktool b apktool_out -o rebuilt.apk

# Devices and processes
adb devices
frida-ps -U

# Spawn and inject
frida -U -f com.example.app -l hook.js
```

---

## Routing context

**Upstream entry**: `skills/SKILL.md` (master control), `routing.md`
**Downstream exits**:
- Core logic in `.so` → `ida-reverse/` or `radare2/`
- Dynamic hooking/verification needed → `reverse-engineering/tools-dynamic.md` (Frida chapter)
- General reverse-engineering methodology → `reverse-engineering/SKILL.md`

**Peer modules**: `reverse-engineering/` (`.so` analysis and advanced Frida usage)

---

## On-demand bootstrap

This skill's entry scripts are wired into the shared bootstrap system. A missing tool does not raise immediately; the system tries to install it.

### Automation boundaries

| Tool | Auto-install | Method | Notes |
|------|--------------|--------|-------|
| jadx | ✓ | GitHub Release ZIP | Downloads and unpacks to `%USERPROFILE%\Tools\jadx\` |
| apktool | ✓ | GitHub Release JAR + wrapper | Downloads the jar and writes a bat wrapper to `%USERPROFILE%\Tools\apktool\` |
| JEB Pro | ✗ | User installs manually with a valid license | Optional Android / ARM cross-check tool; third-party MCP bridges need separate review |
| frida / frida-ps | ✓ | pip install frida-tools | Requires Python |
| adb | ✓ | winget / fallback path | Installs Android Platform-Tools |
| zipalign | ✗ | Manual Android Build-Tools install | `sdkmanager "build-tools;35.0.0"` |
| apksigner | ✗ | Manual Android Build-Tools install | Same as above |

### Bootstrap trigger points

- `scripts/decode.ps1`: calls `bootstrap-reverse.ps1` automatically when jadx or apktool is missing
- `scripts/rebuild-sign-install.ps1`: calls bootstrap automatically when adb or apktool is missing
- `scripts/frida-run.ps1`: still a manual check (frida is usually already installed through pip)

### When bootstrap fails

If automatic installation fails, the script raises a clear error with a manual install link. Common causes:
- No network (GitHub API / PyPI unreachable)
- winget unavailable (Windows version too old)
- Java not installed (apktool needs a JDK)

## Task-completion self-check (MUST pass before claiming completion)

- [ ] Did I execute every workflow step (rather than only reading them)?
- [ ] Did I use real tool paths from `tool-index`?
- [ ] Did I produce reproducible evidence (commands/scripts/screenshots/report)?
- [ ] Did I complete and write back the checklist items RULES requires?
- [ ] If hidden-icon / device-wipe / persistence clues appeared: did I record E-android-* evidence per the U–AV cookbook (within the authorized scope)?
