# .NET Obfuscator Deobfuscation in Depth

Identification, unpacking, and anti-tamper bypass for mainstream .NET obfuscators. Core tools: **de4dot** (auto-detects most packers) + **dnSpyEx** (manual patching) + **dnlib** (scripting).

## Master Decision Table

| Obfuscator | de4dot type | Typical traits | Auto-unpack | Manual notes |
|--------|-------------|---------|---------|---------|
| ConfuserEx 1.x/2.x | `cfze` | anti-tamper, control flow mangling, string encryption, anti-debug | ✅ Mostly automatic | Newer versions need anti-tamper patched first |
| ConfuserEx 3.x / private forks | `cfze` | Same as above + custom protector | ⚠️ Partial | Runtime dump / dnlib |
| SmartAssembly | `sa` | String encoding, resource compression, hidden method calls | ✅ Automatic | Resource decompression |
| Babel.NET | `babel` | Method body encryption, control flow, strings | ✅ Automatic | — |
| Eazfuscator.NET | `eaz` | String/resource encryption, expression obfuscation | ⚠️ Partial | String decryptor |
| .NET Reactor | `reactor` | necrobit (code section encryption) + anti-tamper | ⚠️ Hard on new versions | Dump + rebuild metadata |
| Themida .NET | — | Shell + virtualization | ❌ de4dot fails | Dump memory, use native approach |
| Agile.NET / CliSecure | `agile` | Method body encryption | ✅ Automatic | — |

## Standard de4dot Usage

```powershell
# Automatic detection (sufficient in most cases)
de4dot target.exe -o target-clean.exe

# Specify the type explicitly (when auto-detection fails)
de4dot --type cfze target.exe -o target-clean.exe

# Probe the packer type first
de4dot --detect target.exe

# Batch
de4dot *.exe

# Decrypt strings only, leave control flow alone (minimal intervention)
de4dot --strtyp delegate --strtok METHOD_TOKEN target.exe
```

de4dot's `--strtyp` / `strtok` mode decrypts only the string decryptor (given its method token) and preserves the original control flow. Suited to "just want to read plaintext strings without touching anti-tamper".

---

## ConfuserEx (Most Common)

### Trait Identification

- The entry module's `<module>` class carries a `[MethodImpl(NoInlining)]` anti-tamper check
- Numerous `Dictionary<string, T>` string decryptor calls
- Control flow flattening (switch dispatch + state variable)
- Compressed `.cmp` resources embedded in the resource section
- dnSpyEx C# view: class/method names are garbage (`\uXXXX` or meaningless characters), and method bodies are full of `int num = ...; switch(num)`

### Unpacking Flow

```powershell
# 1. Standard unpacking
de4dot target.exe -o target-clean.exe

# 2. If de4dot reports "unknown" or the unpacked file will not open -> newer/privately modified ConfuserEx
#    Check anti-tamper first:
Open in dnSpyEx -> look for the integrity check in Module .cctor or Main
```

### Anti-Tamper Bypass (Common with Newer ConfuserEx)

ConfuserEx's `anti tamper` verifies method body hashes at runtime and crashes when they change. de4dot usually handles older versions; newer ones need manual work:

```text
Option A — patch the check function directly in dnSpyEx:
  1. Find the anti-tamper check method (usually called from the <module> static constructor)
  2. IL edit: replace the check body with ret (return immediately)
  3. Save -> feed it to de4dot again

Option B — runtime dump:
  1. Run the program under MegaDumper / ExtremeDumper and dump the assembly from memory
  2. The dump is already decrypted; use de4dot to clean up what remains
```

### After Control Flow Restoration

de4dot restores flattened switch dispatch into normal if/while. If the restoration is incomplete (residual state machine visible), run de4dot again or follow the IL manually.

---

## SmartAssembly

```powershell
de4dot --type sa target.exe -o target-clean.exe
```

Traits:
- Strings encoded via the `SmartAssembly.Runtime.Strong` family
- Compressed resources (`{assembly}.Resources`)
- Hidden method calls (`ProcessCaller` / indirect call)

de4dot has the best SmartAssembly compatibility; usually a one-shot job.

---

## .NET Reactor (necrobit)

`.NET Reactor`'s **necrobit** encrypts real method bodies into resources and injects them after runtime decryption, leaving the original method bodies as empty shells. de4dot works on old versions; new versions (4.x+) often fail.

```text
When de4dot fails:
1. Get the program running (dotnet target.exe, or just double-click it)
2. Dump the process memory with MegaDumper / ExtremeDumper -> export the decrypted assembly
3. Use de4dot to clean up the residual obfuscation in the dump
4. If the metadata is damaged, rebuild it with dnlib (see common-workflow.md)
```

---

## Manual String Decryptor Extraction

Obfuscators encrypt strings and call a decryptor method at runtime to restore them. de4dot detects most decryptors automatically; when it fails, do it manually:

```text
1. Find the decryptor in dnSpyEx (the signature is usually fixed: static string Decrypt(int) or Decrypt(string, int))
   - Traits: called from many places, takes numeric constants, returns string
2. Note the method token (e.g. 0x06000012)
3. Point de4dot at that decryptor:
   de4dot --strtyp delegate --strtok 0x06000012 target.exe -o target-clean.exe
```

If the decryptor method itself is obfuscated (control flow flattening), remove the control flow obfuscation first, then locate the decryptor.

## Common Anti-Debug Techniques

| Technique | Location | Bypass |
|------|------|------|
| `Debugger.IsAttached` check | Any method | IL change to `ldc.i4.0; ret` or patch the getter |
| `Debugger.IsLogging` | — | Same as above |
| Timing check (`DateTime.Now` deltas) | Method entry | Patch out the delta comparison |
| `CheckRemoteDebuggerPresent` P/Invoke | — | Nop out the call |
| Exception-driven control flow (try/catch path selection) | Main logic | Cannot simply nop; analyze the real path in the catch block |

> .NET anti-debug is simpler than native — mostly managed API calls; a one-line IL change in dnSpyEx suffices.

## Fallbacks When de4dot Fails

1. **de4dot --detect** to see the detection result, compare against the table above
2. **Runtime dump** (MegaDumper / ExtremeDumper / Process Hacker module export)
3. **dnlib script** to decrypt manually (see the dnlib section in common-workflow.md)
4. **Dynamic first**: run it, break at the decryption point, read the plaintext directly — intel without unpacking

Community references: Washi's blog post "misconceptions-about-dotnet" (common pitfalls in IL analysis), the Kanxue .NET reverse engineering board, Guided Hacking's "Top 5 .NET RE Tools".
