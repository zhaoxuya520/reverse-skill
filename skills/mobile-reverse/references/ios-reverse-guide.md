# iOS Reverse Engineering Guide

## Obtaining and Decrypting IPAs

```bash
# 从 App Store 下载
ipatool search "Target App"
ipatool purchase -b com.target.app
ipatool download -b com.target.app -o app.ipa

# 从设备提取已安装应用
# 越狱设备
scp root@device:/private/var/containers/Bundle/Application/*/Target.app .

# 解密（App Store 二进制为加密 FAT 格式）
# frida-ios-dump（推荐）
python3 dump.py com.target.app -o decrypted.ipa

# Clutch
Clutch -i  # 列出已安装
Clutch -d 1  # 解密第 1 个

# dumpdecrypted
DYLD_INSERT_LIBRARIES=dumpdecrypted.dylib /path/to/App
```

### Offline decryption: fairplay-decrypt (16-byte account credential)

Source <https://github.com/EthanArbuckle/fairplay-decrypt>, installed at `~/Developer/fairplay-decrypt` (built and self-checked on both Tom-MacM5 and M4-32G-001).

Difference from frida-ios-dump / Clutch: those two **must run on a jailbroken device and must load the target app on the device**; fairplay-decrypt performs **offline unpacking** — given the 16-byte FairPlay credential for that App Store account, it can decrypt an encrypted IPA directly on macOS/Linux, with no device present and no need to load the target app.

```bash
cd ~/Developer/fairplay-decrypt

# 一次性准备（已做，换机才需要）
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
make transform                     # 只编 C 变换器；make all 在只有 CommandLineTools 的机上会失败（见下）

# 解密
.venv/bin/python decrypt.py /path/to/encrypted.ipa /path/to/decrypted.ipa \
  --credential /path/to/credential.bin
```

Key points:

- `credential.bin` is exactly 16 bytes, corresponding to **the account that owns the app** — one per account, reusable across apps.
- The output path must not exist; the tool refuses to overwrite. Input and output must not be the same file.
- Supports SUPF v3/v5, SINF `priv` of 448 bytes and 440 bytes (440 must have its last 8 bytes all zero), and encrypted arm64 slices.
- `decrypt.py` runs page key derivation via `transform` (the C transformer) and `transform_const_data.bin` in the same directory; **both must be in the project root** — if missing it errors with `build transform executable and keep constant-data file`.
- It decrypts arm64 pages in encrypted segments (`cryptid` non-zero); binaries already at cryptid=0 are skipped, and if all are skipped it errors with `no encrypted arm64 binaries`.

Credential retrieval (`credential-retrieval/`) requires **a paired jailbroken device with root SSH access**, plus `idevice_id` and `iproxy`:

```bash
python3 credential-retrieval/retrieve.py --output-dir /path/to/new-dir   # 产出 credential.bin
```

This submodule must build its iOS target with `xcrun --sdk iphoneos`, so **a full Xcode + `ldid` installation is required** (with only CommandLineTools you get `CommonCrypto/CommonCryptor.h not found`; both Tom-MacM5 and M4-32G-001 are currently in that state, so `make all` fails on both while `make transform` works). In short: **decryption is always available; credential retrieval needs a full Xcode + jailbroken device**. If you obtained the credential elsewhere, just pass it via `--credential`.

## Mach-O Analysis

```bash
# 基本信息
otool -l TargetBinary | grep crypt    # 加密状态
otool -L TargetBinary                 # 动态库依赖
otool -hv TargetBinary                # 头部信息
jtool2 --pages TargetBinary           # 内存页信息

# Fat Binary 瘦身
lipo -info TargetBinary
lipo TargetBinary -thin arm64 -output TargetBinary_arm64

# 符号分析
nm -g TargetBinary                    # 导出符号
nm -a TargetBinary                    # 全部符号
swift-demangle <mangled_name>         # Swift 符号还原

# class-dump
class-dump -H TargetBinary -o headers/
# 导出 ObjC 类及方法声明到 headers/ 目录
```

## Objective-C Runtime Analysis

```text
消息传递机制：
objc_msgSend(id self, SEL op, ...)  →  动态方法派发
  ↓
运行时查找：
1. 类方法列表 cache
2. 类方法列表
3. 逐级父类查找
4. +resolveInstanceMethod / +resolveClassMethod
5. forwardingTargetForSelector
6. methodSignatureForSelector + forwardInvocation
```

### Frida ObjC Hook

```javascript
// Hook 实例方法
var hook = ObjC.classes.ClassName["- instanceMethod:"];
Interceptor.attach(hook.implementation, {
    onEnter: function(args) {
        // args[0] = self, args[1] = selector, args[2+] = method args
        console.log("self: " + new ObjC.Object(args[0]));
        console.log("arg: " + args[2].toInt32());
    }
});

// Hook 类方法
var hook = ObjC.classes.ClassName["+ classMethod:"];
Interceptor.attach(hook.implementation, { ... });

// 调用 ObjC 方法
var NSString = ObjC.classes.NSString;
var str = NSString.stringWithString_("test");
console.log(str.UTF8String());
```

## Swift Reverse Engineering

```text
Swift 名称修饰（Name Mangling）：
$s10ModuleName5ClassC6method3argSi_tF
  │ │         │     │ │      │  │   └─ 参数类型
  │ │         │     │ │      │  └───── 返回类型  
  │ │         │     │ │      └──────── 参数名
  │ │         │     │ └─────────────── 方法名
  │ │         │     └──────────────── 类名(长度+名称)
  │ │         └────────────────────── 模块名
  │ └──────────────────────────────── 标识符标识
  └────────────────────────────────── 全局标识

工具: swift-demangle, Hopper (自动还原)
```

## Jailbreak Detection Bypass

```text
检测方法分类：

1. 文件系统检查：
   □ /Applications/Cydia.app
   □ /var/lib/apt/
   □ /bin/bash
   □ /usr/sbin/sshd
   → Hook NSFileManager.fileExistsAtPath:

2. 沙箱逃逸检测：
   □ fork() 是否成功（沙箱内禁止）
   □ system() 调用
   → Hook fork → 返回 -1

3. Dyld 注入检测：
   □ _dyld_get_image_count > 限制值
   → 限制返回值在合理范围

4. Scheme 检测：
   □ cydia:// URL Scheme
   → Hook UIApplication.canOpenURL:

5. sysctl 检测：
   □ CTL_KERN/KERN_PROC/KERN_PROC_PID → kinfo_proc
   → Hook sysctl → 清空 p_flag P_TRACED 位
```

### Unified Frida Bypass Script

```javascript
// 文件检测绕过
var NSFileManager = ObjC.classes.NSFileManager;
var defaultManager = NSFileManager.defaultManager();
Interceptor.attach(defaultManager["- fileExistsAtPath:"].implementation, {
    onLeave: function(retval) {
        var path = ObjC.Object(args[2]).toString();
        if (path.includes("Cydia") || path.includes("apt") || 
            path.includes("sshd") || path.includes("bash")) {
            retval.replace(0); // false
        }
    }
});

// fork 绕过
Interceptor.replace(Module.findExportByName(null, "fork"), 
    new NativeCallback(function() { return -1; }, 'int', []));

// dyld 绕过
var _dyld_get_image_count = Module.findExportByName(null, "_dyld_get_image_count");
Interceptor.attach(_dyld_get_image_count, {
    onLeave: function(retval) {
        if (retval.toInt32() > 200) retval.replace(200);
    }
});
```

## Key Protection Bypass Checklist

| Protection | iOS bypass method |
|------|-------------|
| App Store encryption | frida-ios-dump / Clutch (device online) / fairplay-decrypt (offline, requires account credential) |
| SSL Pinning | Objection `ios sslpinning disable` / SSL Kill Switch 2 |
| Jailbreak detection | Objection `ios jailbreak disable` / custom Frida hook |
| Anti-debugging (PT_DENY_ATTACH) | Inject after Frida starts / debugserver |
| Integrity checks | Hook MAC check / code signature verification |
| Anti-injection | Modify the Mach-O to remove the __RESTRICT segment |
| Swift obfuscation | swift-demangle + LLM-assisted semantic recovery |
| Screenshot protection | Hook UIScreen.mainScreen.snapshotViewAfterScreenUpdates |

Source: OWASP MSTG, frida-ios-dump, The iPhone Wiki
