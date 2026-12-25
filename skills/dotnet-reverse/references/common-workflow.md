# .NET Reverse Engineering Common Workflow

Full workflow details, IL patch reliability, string decryptor extraction, state machine identification, dnlib scripting.

## Full Workflow (End to End)

```text
1. Identify  → 确认是 .NET 托管程序（不是 native）
2. Detect    → DIE / de4dot --detect 识别混淆器
3. Deobf     → de4dot 脱混淆（保留原样本）
4. Static    → dnSpyEx 浏览 C# 视图定位，IL 视图看关键逻辑
5. Dynamic   → dnSpyEx 调试器在关键方法下断，看运行时明文
6. Patch     → IL 编辑器修改，Save Module
```

Persist the artifact of every step: original sample `target.exe` → unpacked `target-clean.exe` → patched `target-patched.exe`.

## IL Patch vs C# Patch Reliability

**Core conclusion: use the IL editor for critical modifications, not the C# editor.**

| Dimension | C# editor (Edit Method C#) | IL editor (Edit IL) |
|------|---------------------------|---------------------|
| Compile failure risk | High (missing references, syntax, lambda rewrite failures) | Nearly zero |
| Information fidelity | Compiler regenerates IL, possibly different from the original | Replaced as-is, instruction by instruction |
| Suitable for | Changing a string, a constant, simple logic | Changing branches, deleting checks, altering control flow |
| async/await/state machines | Frequently fails to compile or distorts | Edit state machine fields directly, reliable |

dnSpyEx's C# decompiler is built on read-only decompilation plus an attempted recompile; recompiling compiler-generated code (state machines, closures, `yield`) fails very easily. The IL editor edits instruction by instruction, WYSIWYG.

### Typical IL Patch Patterns

```text
改判断（if (check) → 永远 true）：
  原: call bool Foo::Check()
      brfalse.s SKIP
  改: ldc.i4.1            ; push true
      brfalse.s SKIP      ; 现在永远不跳，SKIP 不执行
  或更直接：
      ldc.i4.1
      ret                 ; 方法直接返回 true

改判断（if (check) → 永远 false）：
  ldc.i4.0
  ret

删整段校验：
  全部 nop，或改成 ret + 正确返回值

改字符串常量：
  C# 编辑器改字符串通常 OK（ldstr 直接换 token），但若字符串在资源/加密里则要改解密逻辑

改数字常量：
  ldarg / ldc 指令直接改操作数
```

## State Machine Identification (async/await / yield)

C#'s `async/await` and `IEnumerator` yield compile into a **state machine**: the compiler generates a nested class whose `MoveNext()` dispatches on a `state` field via switch. The dnSpyEx C# view restores it to async, but the decompilation may be distorted; the IL view of `MoveNext` is the most accurate.

```text
async/await 的 MoveNext 结构：
  switch(this.<>1__state) {
    case 0: ... await 前的逻辑; this.<>1__state = 1; await MoveNext;
    case 1: ... await 后的逻辑;
  }

要 patch async 逻辑：改 MoveNext 里的 state 转移或具体 case 里的判断。
C# 编辑器改 async 几乎必失败 → 必须用 IL。
```

## String Decryptor Extraction

See `obfuscators.md`. Here we add dnlib scripting for batch string decryption:

```csharp
// dnlib 脚本：扫描所有字符串解密器调用，运行时还原后写回
// 用法：dotnet script decrypt.csproj target.exe 0x06000012
using System;
using System.Reflection;
using dnlib.DotNet;
using dnlib.DotNet.Writer;
using dnlib.DotNet.Emit;

var module = ModuleDefMD.Load(args[0]);
var decryptorToken = uint.Parse(args[1], System.Globalization.NumberStyles.HexNumber);

// 找到解密方法，用反射调用它（需把 assembly 加载进 AppDomain）
// 遍历所有方法，把 call Decryptor(token) 替换成 ldstr "解密结果"
foreach (var type in module.GetTypes())
    foreach (var method in type.Methods)
    {
        if (!method.HasBody) continue;
        var instrs = method.Body.Instructions;
        for (int i = 0; i < instrs.Count; i++)
        {
            // 识别 call 解密器模式，调用解密器拿明文，替换为 ldstr
            // （此处省略反射调用解密器的样板，思路：加载原 assembly →
            //   MethodInfo.Invoke 拿明文 → instrs[i] = OpCodes.Ldstr + operand=明文）
        }
    }

var opts = new ModuleWriterOptions(module);
module.Write("target-decrypted.exe", opts);
```

dnlib is the de facto standard for .NET metadata programming; de4dot uses it internally. Prefer it when writing custom deobfuscation scripts.

## Dynamic Debugging Essentials

The dnSpyEx debugger is far friendlier to .NET programs than to native ones:

- **Breakpoint at method entry**: right-click method → Add Breakpoint
- **Inspect object values**: once broken, the Locals / Watch windows show object fields and string contents directly
- **Memory writes**: runtime variable values can be changed directly (Edit Value)
- **Exception breakpoints**: Debug → Exceptions, tick the exception types to break on — obfuscators often drive control flow with exceptions, and breaking on them reveals the real path

### Exception-Driven Control Flow

Some obfuscators stuff normal logic into `try` and use `throw` + `catch` as jumps. Statically the IL looks like exception handling, but it is actually control flow:

```text
try { throw new CustomException(0x42); }
catch (CustomException e) {
    switch(e.Code) {
        case 0x42: 真实逻辑A; break;
        case 0x43: 真实逻辑B; break;
    }
}
```

Set an exception breakpoint (on `CustomException`) and track the flow of `Code` values; faster than grinding through the IL.

## Module Initializer (Module .cctor)

A `.NET` module's static constructor (the `<module>` `.cctor`) runs first when the assembly loads, and obfuscators often put anti-tamper / decryption init there. Analysis order:

```text
1. 先看 <module>.cctor（Module .cctor）—— 解密/反调试初始化
2. 再看 Program.Main / Startup
3. anti-tamper 在 .cctor 里 → 先 patch .cctor 再脱壳
```

## Common Patterns for Extracting Config / C2 / Keys

Red team tools and loaders often embed an encrypted config in resources or fields and decrypt it at runtime:

```text
定位流程：
1. strings 看有无明文 URL/IP（混淆后通常没有）
2. 找 byte[] 字段 + 解密方法（AES/XOR）
3. 动态断在解密方法的返回点，dump 解密后的明文
4. 常见：AES-256-CBC with Key==IV（Codegate 2013 模式，见 reverse-engineering/tools.md .NET 段）
```

See the concrete config structures of red team tools in `references/sharp-tools.md`.

## Boundary with reverse-engineering

- **IL2CPP / NativeAOT** → compiled to native, no CLR metadata → go to `reverse-engineering/` (IDA/r2); this skill only identifies it
- **Managed .NET** (standard C# exe/dll, Mono/Unity managed layer, Xamarin) → this skill
- **Hybrid (native loader + .NET payload)** → the loader part goes to `reverse-engineering/`; once the .NET payload is dumped, switch to this skill

## Artifact Checklist

Every .NET reverse engineering task should produce:
- `target-original.exe` (original sample, untouched)
- `target-clean.exe` (after de4dot unpacking)
- `notes.md` (identified obfuscator, decryptor token, key method addresses, config/C2/key)
- `target-patched.exe` (after patching, if needed)
- `il-diff.txt` (IL before/after comparison, if patched)
