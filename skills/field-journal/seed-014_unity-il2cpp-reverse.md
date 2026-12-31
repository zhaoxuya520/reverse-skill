# [seed] Unity IL2CPP game reverse → recover metadata + modify logic

## Scenario category
Game security / mobile reverse

## Target overview
A Unity-built Android game (IL2CPP mode) where in-app purchases or core algorithms are written in C# but compiled to native. Recover method names, locate the key logic, and modify behavior via patching / hooking.

## Full execution chain

1. Unpack the APK and confirm IL2CPP
   ```bash
   unzip target.apk -d apk
   ls apk/lib/arm64-v8a/        # seeing libil2cpp.so means IL2CPP
   ls apk/assets/bin/Data/Managed/Metadata/
   # key file: global-metadata.dat
   ```
2. Recover metadata with **Il2CppDumper**
   ```bash
   Il2CppDumper libil2cpp.so global-metadata.dat output/
   # output: DummyDll/ + script.json + il2cpp.h + dump.cs
   ```
3. Run the IDA IL2CPP script (`ida_with_struct.py`)
   - Load libil2cpp.so → File → Script File → select ida_with_struct.py → select script.json
   - IDA now shows C# method names, signatures, and strings
4. Search dump.cs for business keywords (`AddCoin` / `OnPurchase` / `Verify` / `IsVip` / `CheckSign`)
5. Get the offset of the key method → jump there in IDA to inspect disassembly / decompilation
6. Choose a modification method:
   - **Static patch**: change the check directly in IDA to `mov w0, #1; ret`
   - **Dynamic hook**: attach Frida to the il2cpp method (use Frida-Il2CppBridge)
7. Verify by repackaging / injection

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| Il2CppDumper reports unsupported metadata version | Newer Unity changed the metadata format | Upgrade Il2CppDumper to latest / substitute Il2CppInspectorRedux | 30min |
| global-metadata.dat is encrypted | Uses AntiCheatToolkit / custom encryption | Find the game's init-time decrypt function (usually around il2cpp_init) → dump with Frida after mmap | 2h |
| dump.cs has method names but IDA does not match | script.json inconsistent with the so | Must use artifacts from the same dump; clear the cache when switching IDA | 20min |
| Frida hook on IL2CPP method errors | IL2CPP methods are not standard Java/ObjC; method offsets must be computed | Use the frida-il2cpp-bridge library; do not hand-write Interceptor.attach | 1h |
| Game crashes after patch | File hash validation or anti-tamper | Find and patch the hash-check logic too, or hook instead of modifying files | 2h |
| Launch crash after repackaging | apksigner v2 signatures cannot be applied after modifying bytes | Delete META-INF + apktool b + apksigner sign in one pass | 30min |

## Toolchain findings

- **Il2CppDumper** is old but still the default choice
- **Il2CppInspectorRedux** is more modern, supports new Unity, and can emit plugin scripts for IDA / Ghidra / Binary Ninja
- **frida-il2cpp-bridge** is the de facto standard for hooking IL2CPP, N times stronger than raw Frida
- **DnSpy** / **dnSpyEx** are for viewing DummyDll (the pseudo .NET assemblies produced by the dump)
- **UnityCheat** family helper tools (GameGuardian line not covered here)

## Key code/commands

frida-il2cpp-bridge hook example:

```typescript
// hook.ts
import "frida-il2cpp-bridge";

Il2Cpp.perform(() => {
    const Assembly = Il2Cpp.domain.assembly("Assembly-CSharp").image;

    // hook static method
    const PlayerData = Assembly.class("PlayerData");
    PlayerData.method("AddCoin").implementation = function (n: number) {
        console.log("[+] AddCoin called with:", n);
        return this.method("AddCoin").invoke(99999); // change to 99999
    };

    // hook instance method
    const Purchase = Assembly.class("Purchase");
    Purchase.method("VerifyReceipt").implementation = function () {
        console.log("[+] VerifyReceipt → always true");
        return true;
    };
});
```

```bash
# Compile + inject
npm install frida-il2cpp-bridge
frida-compile hook.ts -o hook.js
frida -U -f com.target.game -l hook.js --no-pause
```

IDA static patch:

```text
1. Open libil2cpp.so and run il2cpp_load_metadata.py
2. Jump to the offset for IsPurchaseValid in dump.cs
3. Change the function prologue to MOV W0, #1; RET (ARM64)
4. Apply Patches → Save → replace back into the APK → re-sign
```

## Improvement suggestions for this package

- `reverse-engineering/SKILL.md` covers Unity but lacks a **complete IL2CPP workflow** case
- `reverse-engineering/references/il2cpp-cheatsheet.md` as its own doc: dump tool comparison, frida-bridge templates, encrypted metadata handling
- Add frida-il2cpp-bridge to bootstrap manifest

## Reusable patterns/script snippets

**Standard IL2CPP flow**:

```text
1. Confirm IL2CPP (check for libil2cpp.so under lib/abi)
2. Find metadata (assets/bin/Data/Managed/Metadata/global-metadata.dat, or encrypted)
3. Recover with Il2CppDumper / Inspector
4. Bring metadata info back into IDA with the script
5. Search dump.cs for business keywords
6. Choose patch or hook
7. Verify (launch + real scenario)
```

**Handling encrypted metadata**:

```text
1. Hook the fopen/open family with Frida and see who reads global-metadata.dat
2. Dump the already-decrypted metadata from memory after mmap/read
3. Feed the dumped memory to Il2CppDumper as metadata
```

## Evolution actions
- [ ] Add a complete il2cpp chapter to reverse-engineering/references
- [ ] Add frida-il2cpp-bridge / Il2CppInspectorRedux to bootstrap-manifest
- [x] Routing matrix already includes Unity / IL2CPP

## Environment info
- Windows / macOS (to run Il2CppDumper), target device Android arm64
- IDA Pro 7.7+ or Ghidra 11+
- frida-tools 16.x, frida-il2cpp-bridge 0.9+
- Unity versions: 2019.x - 2022.x (metadata format differs slightly across versions)

## Sanitization requirements
This entry is seed data written from public technique patterns and involves no real game. The package name `com.target.game` is a placeholder.
