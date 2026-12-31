# APK security testing quick reference

> Compiled from the OWASP MASTG (Mobile Application Security Testing Guide).
> Covers six dimensions: static analysis, dynamic analysis, network communication, data storage, authentication and authorization, code protection.

---

## Static analysis checklist

### Manifest audit

```text
[ ] android:debuggable="true" -> debuggable (must not ship in production)
[ ] android:allowBackup="true" -> data can be backed up and extracted
[ ] Components with android:exported="true" -> exposed Activity/Service/Receiver/Provider
[ ] Custom permission protectionLevel -> is it normal (should be signature)
[ ] scheme in intent-filter -> can the custom deeplink be hijacked
[ ] android:usesCleartextTraffic="true" -> cleartext HTTP allowed
[ ] minSdkVersion too low -> security features may be missing
```

### Code audit hot spots

```text
[ ] Hardcoded keys/tokens (search "key", "secret", "password", "api_key")
[ ] Insecure randomness (java.util.Random instead of SecureRandom)
[ ] Insecure crypto (ECB mode, DES, MD5 used for passwords)
[ ] WebView configuration (setJavaScriptEnabled + addJavascriptInterface = RCE risk)
[ ] SQL injection (rawQuery concatenating user input)
[ ] Path traversal (ContentProvider openFile without path validation)
[ ] Log leakage (Log.d/Log.i printing sensitive data)
[ ] Clipboard leakage (ClipboardManager holding sensitive data)
[ ] Implicit Intent leakage (sendBroadcast without a package name)
```

### Third-party library audit

```text
[ ] Outdated OkHttp/Retrofit versions (known vulnerabilities)
[ ] Outdated WebView engine
[ ] SDKs with known vulnerabilities (check CVEs)
[ ] Ad SDK data-collection scope
[ ] Push SDK configuration (does it leak tokens)
```

---

## Dynamic analysis checklist

### Frida hook priorities

| Target | Hook point | Purpose |
|--------|-----------|---------|
| Login authentication | `LoginActivity.login()` | Observe credential handling |
| Signature generation | `*Sign*`, `*sign*`, `*encrypt*` | Recover the signing algorithm |
| SSL Pinning | `CertificatePinner.check` | Bypass for traffic capture |
| Root detection | `*root*`, `*su*`, `*magisk*` | Bypass detection |
| Crypto operations | `javax.crypto.Cipher` | Extract key/IV |
| Token storage | `SharedPreferences.getString` | Observe token reads/writes |
| Network requests | `OkHttpClient.newCall` | Observe request construction |

### Common one-line Frida commands

```bash
# Trace all crypto operations
frida-trace -U -f com.target.app -j '*Cipher*!*'

# Trace all HTTP requests
frida-trace -U -f com.target.app -j '*OkHttp*!*'

# Trace SharedPreferences reads/writes
frida-trace -U -f com.target.app -j '*SharedPreferences*!*'

# Trace all native function calls
frida-trace -U -f com.target.app -i 'Java_*'
```

### Objection quick commands

```bash
# Connect
objection -g com.target.app explore

# Common commands
android hooking list activities
android hooking list services
android sslpinning disable
android root disable
android clipboard monitor
env                              # inspect the app directory
sqlite connect <db_path>         # connect to a database
```

---

## Network communication security

### Capture configuration

```text
Method 1: system proxy + Burp/mitmproxy
- Set the Wi-Fi proxy to Burp's listening address
- Install the CA certificate on the device
- Android 7+ needs network_security_config or a Frida bypass

Method 2: VPN mode (recommended)
- Use HttpCanary / Packet Capture
- No root, no proxy configuration
- But it cannot decrypt SSL-pinned traffic

Method 3: Frida + r2frida
- Intercept network calls inside the process
- Not limited by proxy/VPN
```

### Checks

```text
[ ] Is HTTPS used (all API calls)
[ ] Is SSL Pinning present (certificate binding)
[ ] Is certificate validation correct (self-signed rejected)
[ ] Is certificate transparency (CT) checked
[ ] Are API keys sent in cleartext in requests
[ ] Do tokens expire
[ ] Is there request signing for tamper resistance
[ ] Is replay protection present (nonce/timestamp)
[ ] Is the WebSocket encrypted
[ ] Is sensitive data passed in URL parameters (which get logged)
```

---

## Data storage security

### Where to look

| Location | Risk | Check command |
|----------|------|---------------|
| SharedPreferences | Plaintext tokens/passwords | `adb shell cat /data/data/pkg/shared_prefs/*.xml` |
| SQLite databases | Unencrypted sensitive data | `adb pull /data/data/pkg/databases/` |
| External storage | Readable by any app | `adb shell ls /sdcard/Android/data/pkg/` |
| Application logs | Debug information leak | `adb logcat \| grep pkg` |
| Backup files | allowBackup=true | `adb backup -f backup.ab pkg` |
| Keyboard cache | Input history | Check whether `inputType` is `textPassword` |
| Screenshot protection | Sensitive screens can be captured | Check `FLAG_SECURE` |

### Encrypted storage options compared

| Option | Security | Notes |
|--------|----------|-------|
| Plaintext SharedPreferences | ❌ | Readable directly once rooted |
| EncryptedSharedPreferences | ✓ | AndroidX Security library |
| SQLCipher | ✓ | Encrypted SQLite |
| Android Keystore | ✓✓ | Hardware-backed key protection |
| Custom AES | ⚠️ | Depends on key management |

---

## Authentication and authorization

### Common vulnerabilities

| Vulnerability | Test method |
|---------------|-------------|
| Weak password policy | Try 123456, password, and similar |
| No lockout | Brute-force the login endpoint |
| Tokens never expire | Replay an old token after logout |
| Broken access control | Change user_id in the request |
| Guessable SMS codes | 4/6-digit codes with no rate limit |
| OAuth misconfiguration | Tamper with redirect_uri |
| Biometric bypass | Hook BiometricPrompt |
| Device binding bypass | Modify device_id |

### Test payloads

```bash
# Broken access control
curl -H "Authorization: Bearer USER_A_TOKEN" \
     "https://api.target.com/users/USER_B_ID/profile"

# Token replay
# 1. Log in normally and capture the token
# 2. Log out
# 3. Request with the old token -> should return 401

# SMS code brute force
for code in $(seq 0000 9999); do
    curl -X POST "https://api.target.com/verify" \
         -d "phone=13800138000&code=$code"
done
```

---

## Code protection assessment

| Protection | Detection method | Bypass difficulty |
|------------|------------------|-------------------|
| ProGuard obfuscation | Check in jadx whether class names are a/b/c | Low (renaming only) |
| String encryption | Find the decryptor and hook it for plaintext | Medium |
| Anti-debugging | Try attaching a debugger | Medium (Frida bypasses it) |
| Root detection | Run on a rooted device | Medium (generic scripts bypass it) |
| Emulator detection | Run on an emulator | Low-medium |
| Integrity checks | Install a modified APK | Medium (patch the check) |
| Hardening/packing | Inspect the entry class and .so | Medium-high (unpacking needed) |
| Native protection | Core logic in .so | High (IDA analysis needed) |
| VMP virtualization | Code runs virtualized | Very high |

---

## Quick test flow (30 minutes)

```text
1. [5min] Unpack + Manifest audit
   apktool d app.apk
   Check debuggable/allowBackup/exported/cleartext

2. [10min] Quick code audit
   jadx -d out app.apk
   Search: password, key, secret, token, http://

3. [5min] Network testing
   Configure the proxy -> exercise the app -> check for cleartext/weak crypto

4. [5min] Storage checks
   adb shell -> inspect shared_prefs and databases

5. [5min] Dynamic verification
   Frida hook the key functions -> confirm the finding
```
