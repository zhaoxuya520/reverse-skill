# [seed] APK Frida bypass of OkHttp SSL Pinning

## Scenario category
APK reverse / mobile security testing

## Target overview
For an Android app using OkHttp + a custom CertificatePinner, bypass certificate validation dynamically with Frida so Burp can see plaintext traffic.

## Full execution chain

1. Install Frida + frida-server, start the target app, confirm the process name
   ```bash
   adb shell "ps -A | grep com.target.app"
   frida-ps -U | grep target
   ```
2. Try capturing with Burp → certificate error, meaning Pinning is enabled
3. Open the APK in jadx and decompile → search for `CertificatePinner` or `checkServerTrusted`
4. Determine whether it is OkHttp's built-in `CertificatePinner` or a custom `X509TrustManager`
5. Write a Frida script to hook the key validation points
6. Start Frida injection: `frida -U -f com.target.app -l bypass.js --no-pause`
7. Capture again → Burp sees plaintext HTTPS

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| Frida fails with `unable to connect to remote frida-server` | server not started or port taken | `adb forward tcp:27042 tcp:27042` + start the server | 10min |
| Hook has no effect | App starts too fast; Frida injected too late | Use `-f` spawn mode together with `--no-pause` | 15min |
| Some requests still fail SSL after hooking | App uses both OkHttp and native HttpsURLConnection | Also hook `X509TrustManager.checkServerTrusted` and `HostnameVerifier.verify` | 20min |
| Anti-detection: app exits after detecting Frida | App self-checks the frida-server port / `/data/local/tmp/re.frida.server` | Switch to frida-gadget (inject the .so into the APK) or magisk + zygisk-frida | 30min+ |
| Class names not found after ProGuard obfuscation | Class names become short names like `a.b.c` | Use `Find Usages` in jadx to trace who instantiates OkHttpClient.Builder | 25min |

## Toolchain findings

- **objection** ships `android sslpinning disable`, one command covering 80% of cases without writing a Frida script yourself
- **frida-multiple-unpinning** (GitHub: WithSecureLabs) covers OkHttp 3/4, Retrofit, HttpsURLConnection, Conscrypt, and Cordova; a universal script
- The **MEDUSA** framework bundles various Android bypass modules and is faster to get going with than raw Frida

## Key code/commands

Minimal working OkHttp Pin bypass script:

```javascript
Java.perform(function () {
    // 1. OkHttp 3/4 built-in CertificatePinner
    try {
        var CertificatePinner = Java.use('okhttp3.CertificatePinner');
        CertificatePinner.check.overload('java.lang.String', 'java.util.List').implementation = function (host, peers) {
            console.log('[+] OkHttp CertificatePinner.check bypassed: ' + host);
            return;
        };
    } catch (e) {}

    // 2. Custom X509TrustManager.checkServerTrusted
    try {
        var TrustManagerImpl = Java.use('com.android.org.conscrypt.TrustManagerImpl');
        TrustManagerImpl.verifyChain.implementation = function (untrusted, holdHost, host, clientAuth, ocspData, tlsSctData) {
            console.log('[+] TrustManagerImpl.verifyChain bypassed: ' + host);
            return untrusted;
        };
    } catch (e) {}

    // 3. Let HostnameVerifier pass everything
    var HostnameVerifier = Java.use('javax.net.ssl.HostnameVerifier');
    // Fill in using the objection template...
});
```

One-liner (recommended):

```bash
objection --gadget com.target.app explore -s "android sslpinning disable"
```

## Improvement suggestions for this package

- `apk-reverse/references/` should have a dedicated `ssl-pinning-bypass.md` consolidating OkHttp 3/4, Conscrypt, custom TrustManager, and Flutter (boringssl) into one cheat sheet
- Add `objection` (pip package) to the bootstrap manifest

## Reusable patterns/script snippets

**General bypass flow**:

```text
1. Capture → identify the error class (CertPin / Hostname / TrustManager)
2. jadx search for key classes (CertificatePinner / X509TrustManager / HostnameVerifier)
3. Try objection one-liner first → then frida-multiple-unpinning → then hand-write
4. If anti-Frida detection exists → switch to frida-gadget or zygisk
5. Handle Flutter apps separately (hook ssl_verify_peer_cert in libflutter.so)
```

## Evolution actions
- [x] Routing matrix already covers this (apk-reverse + Frida)
- [x] frida status checked in tool-index
- [ ] Suggest adding the ssl-pinning-bypass.md cheat sheet

## Environment info
- Kali / Windows + adb + frida-tools 16.x
- Target Android: 8-14 (TrustManagerImpl paths differ across versions)
- Injection method: USB debugging + frida-server / or zygisk-frida for hiding

## Sanitization requirements
This entry is seed data written from public technique patterns and involves no real target. The package name `com.target.app` is a placeholder.
