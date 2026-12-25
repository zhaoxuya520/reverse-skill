# Android advanced reverse engineering reference

> Covers native SO analysis, advanced Frida usage, SSL pinning bypass, root-detection countermeasures, unpacking hardened apps, and Flutter/React Native reverse engineering.

## Native SO reverse engineering

### Analysis flow

```bash
1. Extract the .so files from the APK
   unzip app.apk 'lib/*'
```

```bash
2. Confirm architecture and basic information
   file lib/arm64-v8a/libnative.so
   rabin2 -I lib/arm64-v8a/libnative.so
```

```bash
3. Find the JNI entry
   - Search for JNI_OnLoad (dynamic registration)
   - Search for Java_com_xxx_yyy (static registration)
```

```bash
4. Load it in IDA/Ghidra
   - Import JNI headers (jni.h types)
   - Type the JNIEnv* parameters
   - Find RegisterNatives calls (the dynamically registered function table)
```

```bash
5. Locate the key logic
   - Trace from the Java-layer native method names
   - Cross-reference from strings (keys, URLs, error messages)
   - Trace from crypto library calls (AES/MD5/SHA)
```

### JNI function registration

```c
// Static registration: function name = Java_package_class_method
JNIEXPORT jstring JNICALL Java_com_example_app_Native_getSign(
    JNIEnv* env, jobject thiz, jstring input);

// Dynamic registration: call RegisterNatives from JNI_OnLoad
static JNINativeMethod methods[] = {
    {"getSign", "(Ljava/lang/String;)Ljava/lang/String;", (void*)native_getSign}
};
```

### IDA tips for JNI

```text
1. Import the JNI type library
   File -> Load File -> Parse C Header File -> jni.h

2. Type the first parameter as JNIEnv*
   Right-click the parameter -> Set type -> JNIEnv*
   This makes env->FindClass / env->GetMethodID calls resolve automatically

3. Find RegisterNatives
   Search for calls to the JNIEnv vtable offset 0x35C (ARM64)
   -> the third argument is the JNINativeMethod array
   -> extract every native function address from that array
```

## Advanced Frida usage

### Hook native functions

```javascript
// Hook a libc function
var openPtr = Module.findExportByName("libc.so", "open");
Interceptor.attach(openPtr, {
    onEnter: function(args) {
        console.log("[open] path: " + Memory.readUtf8String(args[0]));
    },
    onLeave: function(retval) {
        console.log("[open] fd: " + retval);
    }
});
```

```javascript
// Force a failure return
Interceptor.attach(Module.findExportByName("libc.so", "open"), {
    onLeave: function(retval) {
        retval.replace(-1);  // return failure
    }
});
```

```javascript
// Hook a function inside a custom SO
var base = Module.findBaseAddress("libnative.so");
var targetFunc = base.add(0x1234);  // offset address
Interceptor.attach(targetFunc, {
    onEnter: function(args) {
        console.log("arg0: " + args[0]);
    },
    onLeave: function(retval) {
        console.log("retval: " + retval);
    }
});
```

### Hook Java methods

```javascript
Java.perform(function() {
    var TargetClass = Java.use("com.example.app.SignUtil");

    // Hook an instance method
    TargetClass.getSign.implementation = function(input) {
        console.log("[getSign] input: " + input);
        var result = this.getSign(input);  // call the original
        console.log("[getSign] result: " + result);
        return result;
    };

    // Hook a constructor
    TargetClass.$init.implementation = function(a, b) {
        console.log("[ctor] a=" + a + " b=" + b);
        this.$init(a, b);
    };

    // Hook an overloaded method
    TargetClass.encrypt.overload('java.lang.String').implementation = function(s) {
        console.log("[encrypt] " + s);
        return this.encrypt(s);
    };
});
```

### Memory search and patching

```javascript
// Search memory for a string
var ranges = Process.enumerateRanges('r--');
ranges.forEach(function(range) {
    var matches = Memory.scanSync(range.base, range.size, "74 61 72 67 65 74");
    matches.forEach(function(m) {
        console.log("found at " + m.address);
    });
});
```

```javascript
// Patch memory (rewrite instructions)
var addr = Module.findBaseAddress("libnative.so").add(0x2A4C);
Memory.protect(addr, 4, 'rwx');
var writer = new Arm64Writer(addr);
writer.putNop();  // replace with NOP
writer.flush();
```

## SSL pinning bypass

### Universal approach (recommended)

```javascript
// Generic Frida SSL pinning bypass
// Source: https://github.com/0xCD4/SSL-bypass
Java.perform(function() {
    // 1. TrustManager bypass
    var TrustManagerImpl = Java.use('com.android.org.conscrypt.TrustManagerImpl');
    TrustManagerImpl.verifyChain.implementation = function(untrustedChain, anchorChain, host, clientAuth, ocspData, tlsSctData) {
        console.log("[SSL] verifyChain bypassed for " + host);
        return untrustedChain;
    };

    // 2. SSLContext replacement
    var SSLContext = Java.use('javax.net.ssl.SSLContext');
    SSLContext.init.overload('[Ljavax.net.ssl.KeyManager;', '[Ljavax.net.ssl.TrustManager;', 'java.security.SecureRandom').implementation = function(km, tm, sr) {
        console.log("[SSL] SSLContext.init intercepted");
        var TrustAllManager = Java.registerClass({
            name: 'com.frida.TrustAllManager',
            implements: [Java.use('javax.net.ssl.X509TrustManager')],
            methods: {
                checkClientTrusted: function(chain, authType) {},
                checkServerTrusted: function(chain, authType) {},
                getAcceptedIssuers: function() { return []; }
            }
        });
        var trustAll = [TrustAllManager.$new()];
        return this.init(km, trustAll, sr);
    };
});
```

```javascript
// OkHttp CertificatePinner bypass
Java.perform(function() {
    var CertificatePinner = Java.use('okhttp3.CertificatePinner');
    CertificatePinner.check.overload('java.lang.String', 'java.util.List').implementation = function(host, peerCertificates) {
        console.log("[OkHttp] CertificatePinner bypassed for " + host);
        return;
    };
});
```

```javascript
// Flutter (BoringSSL) native-level bypass
// Requires hooking ssl_verify_cert_chain in libflutter.so
var ssl_verify = Module.findExportByName("libflutter.so", "ssl_crypto_x509_session_verify_cert_chain");
if (ssl_verify) {
    Interceptor.replace(ssl_verify, new NativeCallback(function(session, chain, context) {
        console.log("[Flutter] certificate verification bypassed");
        return 1;  // always valid
    }, 'int', ['pointer', 'pointer', 'pointer']));
}
```

## Root detection countermeasures

```javascript
// Common root-detection bypasses
Java.perform(function() {
    // 1. RootBeer
    try {
        var RootBeer = Java.use('com.scottyab.rootbeer.RootBeer');
        RootBeer.isRooted.implementation = function() { return false; };
        RootBeer.isRootedWithoutBusyBoxCheck.implementation = function() { return false; };
    } catch (e) {}

    // 2. File existence checks (/system/bin/su, /system/xbin/su, magisk paths)
    var File = Java.use('java.io.File');
    File.exists.implementation = function() {
        var path = this.getAbsolutePath();
        if (path.indexOf("su") !== -1 || path.indexOf("magisk") !== -1) {
            console.log("[Root] hiding " + path);
            return false;
        }
        return this.exists();
    };

    // 3. Runtime.exec checks (which su / busybox)
    var Runtime = Java.use('java.lang.Runtime');
    Runtime.exec.overload('java.lang.String').implementation = function(cmd) {
        if (cmd.indexOf("su") !== -1 || cmd.indexOf("busybox") !== -1) {
            console.log("[Root] blocking exec: " + cmd);
            throw Java.use('java.io.IOException').$new("not found");
        }
        return this.exec(cmd);
    };

    // 4. Build.TAGS check (test-keys)
    var Build = Java.use('android.os.Build');
    Build.TAGS.value = "release-keys";
});
```

## Unpacking hardened apps

### Identifying the packer

```bash
# Check for known packer signatures
unzip -l app.apk | grep -iE "libjiagu|libshell|libexec|libDexHelper|libmobisec"

# Inspect the entry Application class in the manifest
aapt dump badging app.apk | grep application
```

| Packer | Signature |
|--------|-----------|
| 360 Jiagu | `libjiagu.so`, `libjiagu_art.so` |
| Tencent Legu | `libshell.so`, `libtosprotection` |
| Bangcle | `libsecexe.so`, `libsecmain.so` |
| Ijiami | `libexec.so`, `libexecmain.so` |
| Alibaba | `libmobisec.so` |

### Unpacking approaches

```text
1. Frida-based dumping (recommended)
   - frida-dexdump: dump DEX files from memory
   frida-dexdump -U -f com.target.app

2. ART method dumping
   - Hook DexFile::Open / OpenMemory to capture decrypted DEX
   - Use the FRIDA-DEXDump scripts

3. Native unpacking
   - If the DEX is decrypted in native code, hook the decryption routine
   - Find the decryption point, dump from memory

4. Static analysis of the packer
   - Analyze the packer's .so with IDA
   - Find the real Application class and the decryption routine
```

```bash
# frida-dexdump usage
pip install frida-dexdump
frida-dexdump -U -f com.target.app -o dumped_dex/
# Then decompile the dumped DEX
jadx -d out dumped_dex/*.dex
```

## Flutter reverse engineering

### Identifying a Flutter app

```bash
# Flutter apps contain libflutter.so and libapp.so
unzip -l app.apk | grep -E "libflutter|libapp"

# Check for the Flutter engine signature
strings lib/arm64-v8a/libflutter.so | grep -i "flutter"
```

### Analysis approach

```text
1. libapp.so contains the Dart AOT snapshot (compiled Dart code)
2. Standard IDA analysis of Dart AOT is very hard (no symbols, custom calling convention)
3. Options:
   a. Blutter: Dart AOT snapshot parser (https://github.com/worawit/blutter)
   b. reFlutter: patch the engine to dump Dart snapshot info
   c. Frida hooking at the Dart level (limited)
4. For network/crypto, hooking BoringSSL in libflutter.so is usually enough
```

```bash
# blutter usage
git clone https://github.com/worawit/blutter
cd blutter && python3 blutter.py path/to/libapp.so out_dir
```

## React Native reverse engineering

### Identifying a React Native app

```bash
# React Native apps contain index.android.bundle
unzip -l app.apk | grep "index.android.bundle"
```

### Extracting the JS bundle

```bash
# The bundle is usually plain JS (or Hermes bytecode)
unzip -p app.apk assets/index.android.bundle > bundle.js

# If Hermes bytecode (starts with the Hermes magic):
xxd bundle.js | head -1
# Hermes magic: c6 1f bc 03
```

```bash
# Decompile Hermes bytecode
# hbctool: https://github.com/bongtrop/hbctool
hbctool disasm index.android.bundle out_dir

# Or use Frida to hook the Hermes runtime
# Hook HermesRuntime::evaluateJavaScript
```

## Anti-debugging countermeasures

```javascript
// Bypass ptrace-based anti-debugging
var ptrace = Module.findExportByName("libc.so", "ptrace");
Interceptor.replace(ptrace, new NativeCallback(function(request, pid, addr, data) {
    console.log("[Anti-debug] ptrace called, request=" + request);
    return 0;  // pretend success
}, 'long', ['int', 'int', 'pointer', 'pointer']));
```

```javascript
// Bypass Debug.isDebuggerConnected
Java.perform(function() {
    var Debug = Java.use('android.os.Debug');
    Debug.isDebuggerConnected.implementation = function() { return false; };
    Debug.waitingForDebugger.implementation = function() { return false; };
});
```

```javascript
// Bypass /proc/self/status TracerPid checks
var openPtr = Module.findExportByName("libc.so", "open");
Interceptor.attach(openPtr, {
    onEnter: function(args) {
        this.path = Memory.readUtf8String(args[0]);
    },
    onLeave: function(retval) {
        if (this.path && this.path.indexOf("/proc/self/status") !== -1) {
            // Patch TracerPid: 0 in the returned buffer
            console.log("[Anti-debug] /proc/self/status opened");
        }
    }
});
```
