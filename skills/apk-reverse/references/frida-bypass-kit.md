# Frida Bypass Kit — Android General Security Bypass Framework

> Source: [FridaBypassKit](https://github.com/okankurtuluss/FridaBypassKit) (2025)
> Use case: Dynamic APK analysis where you need to bypass root detection, SSL pinning, emulator detection, and anti-debugging

## Overview

FridaBypassKit is a Frida script integrating four bypass capabilities, requiring no per-app customization and ready to use out of the box.

## Four Bypass Capabilities

### 1. Root Detection Bypass

- Hook `File.exists()` to hide the su binary
- Intercept root-check calls via `Runtime.exec()`
- Hide root-related packages (Magisk, SuperSU, etc.) from PackageManager
- Modify system properties so the device appears not rooted

### 2. SSL Pinning Bypass

- Hook `TrustManagerImpl.verifyChain()`
- Hook `TrustManagerImpl.checkTrustedRecursive()`
- Bypass certificate chain verification
- Return an empty certificate chain to avoid validation
- Compatible with OkHttp, Retrofit, and custom implementations

### 3. Emulator Detection Bypass

- Spoof TelephonyManager return values
- Return fake phone numbers and carrier names
- Modify Build properties

### 4. Anti-Debug Bypass

- Hook `Debug.isDebuggerConnected()`
- Block debugger detection
- Bypass anti-debug checks

## Usage

```bash
# 前置条件
pip install frida-tools
adb push frida-server /data/local/tmp/
adb shell chmod 755 /data/local/tmp/frida-server
adb shell su -c /data/local/tmp/frida-server &

# 注入目标 APP
frida -U -f com.example.app -l FridaBypassKit.js
```

## Other Recommended Frida Bypass Scripts

| Project | Feature | Link |
|------|------|------|
| httptoolkit/frida-interception-and-unpinning | Directly MitM all HTTPS traffic | [GitHub](https://github.com/httptoolkit/frida-interception-and-unpinning) |
| 0xCD4/SSL-bypass | Generic, non-customized SSL bypass | [GitHub](https://github.com/0xCD4/SSL-bypass) |
| incogbyte/ssl-bypass gist | Bypasses common SSL pinning methods | [Gist](https://gist.github.com/incogbyte/1e0e2f38b5602e72b1380f21ba04b15e) |
| Zero3141/Frida-OkHttp-Bypass | Dedicated to OkHttp CertificatePinner | [GitHub](https://github.com/Zero3141/Frida-OkHttp-Bypass) |

## Integration with This Package

In the `apk-reverse` workflow, use it when you encounter any of the following:

1. The app detects root and refuses to run → enable Root Detection Bypass
2. HTTPS requests show no plaintext when capturing traffic → enable SSL Pinning Bypass
3. The app detects an emulator and refuses to run → enable Emulator Detection Bypass
4. The app crashes after Frida is attached → enable Debug Detection Bypass

Recommended combination: run the full FridaBypassKit first, then adjust it to the specific target.
