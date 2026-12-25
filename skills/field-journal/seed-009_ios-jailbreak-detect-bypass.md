# [seed] iOS jailbreak detection bypass + traffic capture

## Scenario category
iOS reverse / mobile security testing

## Target overview
An iOS app crashes on launch or shows "abnormal environment" on a jailbroken device; jailbreak detection must be bypassed before its HTTP requests can be analyzed further.

## Full execution chain

1. Prepare the jailbroken device (Dopamine / palera1n / unc0ver) → install frida-server (Cydia source `build.frida.re`)
2. Drag the IPA onto the device, sign-install with AppSync Unified → launch and confirm `frida-ps -U` works
3. Launch the App → crash or "abnormal environment" popup
4. Use `frida-trace -U -i 'open' -i 'stat' -i 'access' -i 'fork' com.target.app` to see the detection calls
5. Common hits: probing `/Applications/Cydia.app`, `/private/var/lib/apt`, `/usr/sbin/sshd`, whether `fork()` succeeds, `/etc/apt`
6. One-shot bypass with objection: `objection --gadget com.target.app explore -s "ios jailbreak disable"`
7. After a successful launch, hook NSURLSession with frida to capture traffic, or set up mitmproxy with a system certificate

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| Still crashes after the objection bypass | App uses SSL Pinning + jailbreak detection together | Enable both `ios sslpinning disable` and `ios jailbreak disable` | 15min |
| App detects before launch; the hook is too late | Jailbreak detection runs in `+load` or `__attribute__((constructor))` | Use `-f` spawn mode + `frida-trace --aux 'spawn=1'` | 20min |
| App hangs after hooking stat | Hooking stat also affects some system calls | Hook only stat calls triggered by code in the app bundle (filter by caller) | 30min |
| App still detects Frida after frida-server starts | App checks port 27042 and frida strings | Rename `frida-server` + change the default port (`-l 0.0.0.0:1234`), connect the client with `-H ip:1234` | 25min |
| Still SSL errors after installing the mitmproxy certificate | On iOS 14+, the system certificate needs a second switch under "General → About → Certificate Trust Settings" | After installing the cert, tick it in Trust Settings | 10min |

## Toolchain findings

- **objection** is the Swiss Army knife of iOS security testing, bundling jailbreak / sslpin / clipboard / keychain dump modules
- **r2frida** wires radare2 into frida, allowing runtime disassembly + register modification, far stronger than plain frida
- **Hopper / IDA** decompile iOS binaries (IDA 7+ or Ghidra both work on iOS Mach-O)
- **dumpdecrypted** is obsolete; use **frida-ios-dump** for decryption now

## Key code/commands

Generic jailbreak-detection hook template:

```javascript
// Intercept NSFileManager fileExistsAtPath jailbreak-directory checks
var NSFileManager = ObjC.classes.NSFileManager;
Interceptor.attach(NSFileManager['- fileExistsAtPath:'].implementation, {
    onEnter: function (args) {
        var path = ObjC.Object(args[2]).toString();
        var jbPaths = [
            '/Applications/Cydia.app',
            '/Library/MobileSubstrate/MobileSubstrate.dylib',
            '/bin/bash', '/usr/sbin/sshd',
            '/etc/apt', '/private/var/lib/apt/'
        ];
        if (jbPaths.indexOf(path) !== -1) {
            this.shouldFake = true;
            console.log('[+] Hide JB path: ' + path);
        }
    },
    onLeave: function (retval) {
        if (this.shouldFake) retval.replace(0);
    }
});

// Intercept fork() — jailbroken devices can fork, non-jailbroken return -1
var fork = Module.findExportByName(null, 'fork');
Interceptor.replace(fork, new NativeCallback(function () {
    return -1;
}, 'int', []));
```

One-shot decryption (for uploading to jadx etc. for decompilation):

```bash
frida-ios-dump -l com.target.app
# outputs Payload/TargetApp.app + decrypted Mach-O
```

## Improvement suggestions for this package

- Add a new sub-skill `ios-reverse/` (parallel to `apk-reverse/`) covering: decryption, jailbreak detection bypass, SSL Pin, Keychain dump, frida-ios-dump, `+load` timing
- The existing `apk-reverse/` should not carry iOS content, to avoid confusion

## Reusable patterns/script snippets

**iOS security testing cheat sheet**:

```text
1. Prepare the jailbreak environment (Dopamine 16.x / older palera1n)
2. frida-ios-dump to decrypt
3. otool / class-dump to inspect the class hierarchy
4. objection console
5. ios jailbreak disable
6. ios sslpinning disable
7. mitmproxy capture (system certificate + trust settings both enabled)
8. After locating the key logic, dig deeper statically with IDA / Hopper
```

## Evolution actions
- [ ] **Suggest adding an ios-reverse skill** (currently the routing matrix sends iOS to reverse-engineering/platforms.md, which is not detailed enough)
- [ ] Add frida-ios-dump to bootstrap manifest
- [ ] Add an "iOS security testing Checklist" to references/

## Environment info
- Jailbroken device: iPhone X (iOS 16.5) + Dopamine 1.1.7
- Host: macOS 13+ / Kali (mitmproxy + frida-tools)
- frida-server-ios: 16.x

## Sanitization requirements
This entry is seed data written from public technique patterns and involves no real target. The Bundle ID `com.target.app` is a placeholder.
