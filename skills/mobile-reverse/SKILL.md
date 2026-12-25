---
name: mobile-reverse
description: Use for authorized Android or iOS application reverse engineering and security testing, including APK or IPA analysis, runtime instrumentation, SSL pinning, and platform protection checks.
---
# Mobile Reverse Engineering

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-reverse.md` — confirm that this skill's actions are authorized routine work
2. `NOW`: confirm whether the current task falls inside this skill's scope
3. `NEXT`: read `../tool-index.md` and verify tool availability and real paths
4. `NEXT`: when a tool is missing, call bootstrap; never guess paths
5. `ACT`: enter the first workflow step and execute it; do not stop at acknowledgment

> Unified Android + iOS reverse-engineering methodology
> Frida / Objection / OWASP MSTG / SSL pinning bypass

## Scope

- Android APK reverse engineering and security testing
- iOS IPA reverse engineering and security testing
- Runtime instrumentation of mobile applications
- SSL pinning / root detection / jailbreak detection bypass
- Extracting mobile crypto (AES/RSA/HMAC keys)
- Mobile application penetration testing (OWASP MASTG)
- Testing apps on non-rooted / non-jailbroken devices

## Four-phase workflow

### Phase 1: information gathering

```text
Android:
[ ] Obtain the APK (Google Play / APKMirror / adb pull)
[ ] Manifest analysis: permissions, exported components, intent filters, backup flag
[ ] androguard: androguard analyze APK -> components/permissions/signature
[ ] APKLeaks: scan for hardcoded API keys / tokens / secrets
[ ] Hardening detection: is it packed (360/Tencent/Bangcle/Ijiami)

iOS:
[ ] Obtain the IPA (App Store / ipatool / Apple Configurator)
[ ] Decrypt the App Store binary: frida-ios-dump / Clutch (device online); fairplay-decrypt (offline, needs account credentials)
[ ] Info.plist analysis: ATS configuration, URL schemes, query schemes
[ ] class-dump: export ObjC class structure
[ ] Hardening detection: is Swift/ObjC obfuscation in use
```

### Phase 2: static analysis

```text
Cross-platform:
[ ] JADX-GUI: APK -> Java source (Android)
[ ] Ghidra / Hopper: .so / Mach-O decompilation
[ ] radare2 / Cutter: quick CLI recon

Android specifics:
[ ] apktool d app.apk -> smali code + resources
[ ] dex2jar: DEX -> JAR -> JD-GUI
[ ] smali/baksmali: Dalvik bytecode modification

iOS specifics:
[ ] class-dump: export ObjC headers
[ ] Swift symbol recovery: swift-demangle
[ ] dsymutil: extract debug symbols
[ ] otool -L: inspect dynamic library dependencies
[ ] jtool2: Mach-O analysis
```

### Phase 3: dynamic analysis

```text
Frida — general instrumentation:
[ ] frida-ps -U: list device processes
[ ] frida-trace -U -i "open*" com.app: trace function calls
[ ] Custom hook scripts: modify arguments/return values, call private methods

Objection — Frida enhancement layer (no scripting needed):
[ ] objection -g "com.app" explore
[ ] android root disable / ios jailbreak disable
[ ] android sslpinning disable / ios sslpinning disable
[ ] android keystore list / ios keychain dump
[ ] env / ls / sqlite connect

Frida Gadget (no root/jailbreak needed):
[ ] Inject frida-gadget.so / FridaGadget.dylib into the APK/IPA
[ ] Re-sign -> install -> hook without device privileges
[ ] objection patchapk --source app.apk (fully automatic)
```

### Phase 4: network analysis

```text
[ ] Burp Suite: intercept HTTP/HTTPS, modify requests/responses
[ ] mitmproxy: scriptable proxy (Python API)
[ ] Wireshark: PCAP capture analysis
[ ] Certificate install: Android user cert -> system cert (Magisk + MoveCert)
[ ] SSL pinning bypass: Frida/Objection/Xposed/SSL Kill Switch 2
[ ] WebSocket / gRPC traffic analysis
```

## Common bypass quick reference

### SSL pinning

```bash
# Objection (simplest)
objection -g "com.app" explore
android sslpinning disable

# Frida generic script
frida -U -l ssl_pinning_bypass.js -f com.app

# Xposed (Android)
TrustMeAlready module -> disable certificate validation globally
```

### Root / jailbreak detection

```bash
# Objection
android root disable
ios jailbreak disable

# Frida custom (multi-layer detection)
Java.perform(function() {
    var RootBeer = Java.use("com.scottyab.rootbeer.RootBeer");
    RootBeer.isRooted.implementation = function() { return false; };
    // Extra bypasses: Magisk su detection, frida-server detection, /proc/self/maps detection
});
```

### Anti-debugging

```bash
# Android
frida -U -l anti_debug_bypass.js -f com.app
# Bypass: ptrace(TracerPid), /proc/self/status, isDebuggerConnected()

# iOS
# Bypass: PT_DENY_ATTACH, sysctl CTL_KERN/KERN_PROC/KERN_PROC_PID
frida -U -l ios_anti_debug.js -f com.app
```

## Mobile crypto extraction

```javascript
// Android — hook Cipher.getInstance to capture the key and algorithm
Java.perform(function() {
    var Cipher = Java.use("javax.crypto.Cipher");
    Cipher.getInstance.overload('java.lang.String').implementation = function(algo) {
        console.log("[Cipher] Algorithm: " + algo);
        return this.getInstance(algo);
    };
    Cipher.init.overload('int', 'java.security.Key').implementation = function(mode, key) {
        console.log("[Cipher] Key: " + bytesToHex(key.getEncoded()));
        return this.init(mode, key);
    };
});

// iOS — hook CCCrypt
Interceptor.attach(Module.findExportByName("libcommonCrypto.dylib", "CCCrypt"), {
    onEnter: function(args) {
        console.log("CCCrypt op: " + args[0] + " alg: " + args[1]);
        console.log("Key: " + hexdump(args[3], { length: args[4].toInt32() }));
    }
});
```

## Toolchain

| Tool | Platform | Purpose |
|------|:--:|---------|
| JADX-GUI | A | Java decompilation |
| apktool | A | APK unpacking/rebuild |
| Ghidra | A+I | Multi-architecture decompilation |
| Hopper | I | iOS-specific disassembly |
| Frida | A+I | Dynamic instrumentation |
| Objection | A+I | Frida REPL enhancement |
| MobSF | A+I | Automated SAST+DAST |
| class-dump | I | ObjC class export |
| frida-ios-dump | I | IPA decryption (device online) |
| fairplay-decrypt | I | Offline IPA decryption (16-byte account credential; see references/ios-reverse-guide.md) |
| jtool2 | I | Mach-O analysis |
| Burp Suite | A+I | HTTP interception |
| mitmproxy | A+I | Scriptable proxy |

> A = Android, I = iOS

## References

- `references/frida-objection-deep.md` — in-depth Frida + Objection usage
- `references/ios-reverse-guide.md` — iOS reverse-engineering specifics
- `references/anti-detection-bypass.md` — root/jailbreak/anti-debug/SSL pinning bypass

## Task-completion self-check (MUST pass before claiming completion)

- [ ] Did I execute every workflow step (rather than only reading them)?
- [ ] Did I use real tool paths from `tool-index`?
- [ ] Did I produce reproducible evidence (commands/scripts/screenshots/report)?
- [ ] Did I complete and write back the checklist items RULES requires?
