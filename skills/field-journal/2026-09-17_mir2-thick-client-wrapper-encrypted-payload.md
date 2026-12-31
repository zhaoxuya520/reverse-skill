# 2026-09-17 Two-segment structure analysis of a Mir2-family thick client "wrapper + encrypted payload"

## Scenario category

Binary analysis / Windows thick client / Mir2 (Legend of Mir)-family game client / packed payload / proxy tunnel / anti-cheat integrity check

## Target overview

Complete an offline static reverse of a Windows x86 C/S game client (`{game_root}`, path contains non-ASCII characters): confirm the division of labor between the "user-facing launcher" and the "real main program", the nesting of the encrypted payload, the game engine lineage, the resource container format, and the launcher's network/privilege/self-update capability surface. Throughout, `network_profile=offline`; no remote connection was made.

## Full execution chain

1. Follow the reverse-skill ladder: `RULES.md` → `MASTER-ROUTING.md` → `master-route.ps1` → PRIMARY=`thick-client` (R32) → `case-init.ps1 -Preset offline-sample` → only then start.
2. **Fix the tool-path pitfall first**: `rabin2` cannot open a path containing non-ASCII (this project's directory name contains a CJK character), reporting `Cannot open file` with a garbled path. Copy the sample to a pure-ASCII temp directory before analysis, keeping the original read-only.
3. Do a "triangle" on both PEs: sections + entropy + imports + resources + overlay. This step directly decides the subsequent route.
4. The main program is judged a **packed stub**: `.text` entropy 8.000, 24 MB overlay entropy 7.998, **only 4 imports for the whole program** (`LoadLibraryA`/`GetProcAddress`/`VirtualAlloc`/`VirtualFree`), entry at the start of `.text` and that section is writable+executable.
5. The launcher is judged a **normal MSVC/MFC wrapper**: 685 imports (including `WS2_32` 21 / `CRYPT32` 8), a 22.8 MB `.rsrc`, no overlay, PDB leaks the internal project name and developer path.
6. Parse the resource tree; find that `MYDATA#136`'s size (34,273,734 B) is **byte-for-byte identical to the main program file size** → confirm "the wrapper embeds an encrypted main program". Also fish out three small payloads `MYDATA#131/132/138`.
7. **Keystream recovery (crib drag)**: exploit "PE must start with `4D5A9000 03000000 04000000 FFFF0000`" to XOR the ciphertext and recover the keystream directly. After recovering 16 bytes and validating — **only the first 16 bytes hold**; full decryption with this key still yields entropy 7.9999 and no `PE\0\0` at `e_lfanew` → judged **position-dependent (multi-table/rolling) XOR**, static decryption blocked; record the blocking point and turn elsewhere.
8. Turn to **behavior-surface forensics**: GBK-aware string mining + string VA cross-reference mapping, recovering the capability surface from `.rdata/.data`: AES config layer (`secretkey`/`ipconfigSecretKey`/`ipconfigSecretVI`), `configServerIP`, `clientFileMD5`/`cDataTopMD5`, proxy tunnel logs, `SeDebugPrivilege`, `\pro.nlp`/`\update.temp`/`\dunupdate.`.
9. Extract VERSIONINFO and the manifest: internal name, version, and **`requireAdministrator`**; the VERSIONINFO company/product fields are still `TODO:` templates, and it is **not digitally signed**.
10. Determine the engine via the resource container triangle: map file header `90 01 90 01` + plaintext `"Legend of mir"` → **Mir2**; `.Pak` carries the `GAMEOFMIR` signature → GOM engine family; `WZL`/`puk` fully encrypted.
11. **Found real runtime residue** (not produced by this run): `%APPDATA%\awsip\cloudx<id>.ip`, `%APPDATA%\clinkm2.data`, `pro.nlp`. Restore each structure: `pro.nlp` = BOM + GBK full install directory path (**anti-move criterion**); `clinkm2.data` = `u32 len` + 32-char hex (16-byte machine ID) + zero padding to 4096 B; `cloudx*.ip` = `u32 len` (= total file length) + ciphertext.
12. Find the only solvable layer: the file disguised as `.zip` has header `78 9C` (zlib, not `PK`); `zlib.decompress()` succeeds on the first try (1.30 MB → 3.09 MB).
13. Decompressed body semantic recovery: Delphi object/RTTI tables containing config dialog classes, auto-play, auto-supply, monster filters, item/skill lists, and `Config\%s.%s.{Friends,Target,HeiMingDan}.txt` three list-file types → judged a **third-party game-assist module config table distributed with the package** (static recovery only, not run).
14. Output report + trust boundary diagram + evidence ledger (each evidence with its repro command) + timeline, and list the 4 method failures separately, forbidding them from entering conclusions.

## Pitfall log

| Problem | Cause | Fix | Time spent |
|---|---|---|---|
| `rabin2` reports `Cannot open file` with a garbled path | The tool cannot handle non-ASCII paths | Copy to a pure-ASCII temp directory before analysis | low |
| `IP`/`Nt`/`MZ` appearing in high-entropy "strings" | Entropy≈8 random bytes inevitably produce many short false hits | Only take strings from `.rdata/.data`; hits in high-entropy regions are never evidence | low |
| GBK byte-pair scanning produced **820k** "Chinese" strings | GBK-decoding binary byte pairs inevitably produces many false hits | **Abandon the method**; switch to ASCII strings + semantic keywords | medium |
| UTF-16LE scanning produced **56k** false Chinese strings | Same as above; occasional `0x4E-0x9F` high bytes in binary | **Abandon the method**; discard results wholesale | medium |
| PAK 2-byte periodic XOR brute force produced 8557 "workable" keys | Constraint too weak (printable only), no discriminative power | Judge degenerate, **discard**; switch to dynamic stack reads or the server port password table | medium |
| crib-drag recovered key holds only in the first 16 bytes | Mistook "multi-table XOR" for "fixed-period XOR" | Use full-decryption entropy + the signature at `e_lfanew` as **disproof**, confirm blocked, and switch routes | medium |
| `.zip` cannot be opened with zipfile | The extension lies; the entity is a zlib stream | Check the file header magic first, then pick a decoder | low |
| Embedded payload has **the same size but a different hash** than the main program | Mistook "size matches" for "content identical" | Size match is only a lead; must confirm by hash/byte comparison | low |

## Toolchain findings

- The trio of **entropy + import count + section layout** can identify a "packed stub" in seconds and is the most time-saving triage: `.text` entropy 8.000 with ≤ 5 imports is almost certainly a runtime-decrypting loader.
- **Anomalous resource section size** is the first lead to an embedded payload; compare each `MYDATA`/custom-type size in the resources against known file sizes in the directory to lock the nesting relationship directly.
- **crib drag must include disproof**: after recovering a key, always validate with "full-decryption entropy" and "structural fields (e.g. `e_lfanew`, `PE\0\0`)", otherwise a fixed-period XOR coincidence is taken as success.
- **Runtime residue is often easier to read than the binary**: config/cache files under `%APPDATA%` are often simple "length prefix + encrypted body" structures, far more efficient than cracking the packed main program.
- **Extensions are untrustworthy**: `.zip` is really zlib, `.puk` really encrypted data, `.dat` really GBK text; always check the magic first.
- For Windows projects with non-ASCII paths, **copy the sample to an ASCII path first** should be a standard prerequisite step.

## Key code/commands

```powershell
# 0) Routing and authorization gate
powershell -NoProfile -ExecutionPolicy Bypass -File "<ROOT>\skills\scripts\master-route.ps1" `
  -Hint "Windows thick-client C/S game client reverse analysis" -ProjectRoot "<PROJECT_ROOT>"
powershell -NoProfile -ExecutionPolicy Bypass -File "<ROOT>\skills\scripts\case-init.ps1" `
  -Hint "<task>" -CaseName "<case>" -Preset offline-sample -Sample "<sample.exe>" -ProjectRoot "<PROJECT_ROOT>"

# 1) ASCII path to avoid the non-ASCII path pitfall
Copy-Item -LiteralPath "<PROJECT_ROOT>\{game}.exe" -Destination "C:\Temp\<ascii>\game.exe" -Force

# 2) Packed-stub determination (entropy / sections / imports / overlay)
& "<r2>\rabin2.exe" -I "C:\Temp\<ascii>\game.exe"
& "<r2>\rabin2.exe" -S "C:\Temp\<ascii>\game.exe"
& "<r2>\rabin2.exe" -i "C:\Temp\<ascii>\game.exe"
# If available, use r2.bat for symbolic cross-references (the main program on Windows is r2.bat, not r2.exe)
& "<r2>\r2.bat" -2 -q -e scr.color=0 -c "izz" "<sample>"
```

```python
# 3) crib drag + disproof (the PE header is known plaintext)
MZ = bytes([0x4D,0x5A,0x90,0x00,0x03,0x00,0x00,0x00,0x04,0x00,0x00,0x00,0xFF,0xFF,0x00,0x00])
ks = bytes(a ^ b for a, b in zip(cipher[:16], MZ))
# period detection: if there is a smaller period within 16 bytes -> the fixed-period XOR assumption is suspect
per = next((p for p in range(1, 17) if all(ks[i] == ks[i % p] for i in range(16))), None)
# disproof: after full decryption entropy is still ~8 or e_lfanew is not 'PE\0\0' -> multi-table XOR, statically blocked
```

```python
# 4) The extension lies: check magic before picking a decoder
import zlib
d = open(path, 'rb').read()
if d[:2] in (b'\x78\x9c', b'\x78\xda', b'\x78\x01'):
    out = zlib.decompress(d)          # the case where .zip is really a zlib stream
```

## Improvement suggestions for this package

1. Fix a **"entropy 8 + imports ≤5 ⇒ packed stub"** fast criterion into the triage checklists of `thick-client` and `reverse-engineering`, with the step "compare resource size ↔ directory file size" to find nested payloads.
2. Add a mandatory **crib-drag disproof** item: after recovering a key, must validate "full-decryption entropy" and "structural fields"; asserting decryption success from only the first N bytes is forbidden — this run nearly misjudged exactly here.
3. Add an explicit warning for "strings in high-entropy regions": keyword hits in entropy≈8 regions are noise and must not be written into the report as capability evidence.
4. Add **"path contains non-ASCII → copy to an ASCII path first"** to the prerequisites of the Windows reverse route, so tools (rabin2/IDA plugins etc.) do not repeatedly trip.
5. Add a **"runtime residue first"** hint: when the main program is packed, prefer `%APPDATA%`/`%LOCALAPPDATA%`/registry for configs and caches; better value than grinding the decryption algorithm.

## Reusable patterns/script snippets

1. **Two-segment wrapper identification pattern**: wrapper (normal MSVC/MFC + large resource section + network and check capabilities) → embedded main program in resources (size matches a same-named file in the directory) → main program is a packed stub. After identifying this pattern, prioritize analyzing the **wrapper** (unpacked, fully readable strings) over the main program.
2. **Length-prefixed config record pattern**: `u32 length + payload`, where `length` often equals the total file length; use it to slice the ciphertext body and judge whether the file is truncated.
3. **Install-path anchor pattern**: write the install directory into a self-marked file (BOM + GBK/local encoding) and compare the actual path at startup ⇒ achieving "moving it breaks/kills it". During forensics, pin that file together with the directory's actual path.
4. **Integrity-check field naming heuristic**: camelCase keys like `clientFileMD5` / `cDataTopMD5` are high-value landmarks for locating anti-cheat logic, often adjacent to `configServerIP` and update logic.
5. **Method-invalidation discipline**: degenerate/indiscriminate brute forces (e.g. weakly constrained short-period XOR) and noise-exploding heuristics (broad binary CJK scans) should be **explicitly invalidated and written into the ledger**, so their conclusions do not pollute the report.

## Evolution actions

- [x] Added pitfalls entries
- [x] Updated the experience index
- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs

## Environment info

- OS: Windows 11 x64
- Tool versions: radare2 6.1.4 (rabin2/rahash2/r2.bat), Python 3 (msys64 ucrt64), zlib
- Target platform/version: Windows x86 PE32 / 32-bit Mir2-family game client

## Sanitization requirements

This file retains only generic structure, byte-level format characteristics, capability categories, and analysis methods. Sample names, game names, install directories, machine IDs, internal project names, developer paths, PDB paths, real domains, file hashes, and specific offsets have been replaced with placeholders or omitted; no sample files or extraction artifacts attached.
