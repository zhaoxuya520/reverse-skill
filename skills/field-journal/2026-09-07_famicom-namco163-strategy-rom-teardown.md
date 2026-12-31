# 2026-09-07 Famicom / Namco-163 strategy RPG ROM static teardown

## Scenario category
Binary analysis (game reverse / retro console / 6502 / iNES mapper)

## Target overview
The user provided a `.nes` file inside a zip (Sangokushi 2 - Hanou no Tairiku (J), Namcot 1992),
and asked for a static analysis of the game: mapper, memory map, 6502 kernel (boot/frame/raster), expansion audio, and startup-time hardware verification.

## Scope summary (sanitized)
- auth_basis: own_system (offline-sample preset, the user's own ROM file on this host)
- network_profile: offline
- asset_types: [local NES ROM file]

## Roles
- lead_role: lead
- specialists: []

## Full execution chain

1. `master-route.ps1` → initial verdict ida-reverse (medium); `case-init.ps1 -Preset offline-sample` → PRIMARY lands on R0 `reverse-engineering/` (more appropriate; 6502 needs no IDA).
2. Unzip: contains the `.nes` plus a download-site ad readme (no technical value).
3. iNES header parse: mapper 19 (Namco 163), PRG 256KB, CHR 256KB, battery SRAM, H-mirror bit.
4. **Found a dump anomaly**: the file is 1,048,608 bytes = exactly 2x the size declared in the header. The trailing 524,304 bytes are 6395 lines of pure spaces + CRLF (the packer concatenated an empty text buffer into the .nes). Take the first 524,304 bytes as the clean image.
5. `pip install capstone` → confirm `CS_ARCH_MOS65XX / CS_MODE_MOS65XX_6502` available (capstone 6 ships 6502).
6. Linear disassembly desyncs at data tables → wrote a ~80-line recursive-descent tracer (follows JSR/JMP/branches, basic-block dedup), covering ~720 instructions in the fixed bank starting from 3 vectors.
7. Manual annotation segment by segment: RESET / NMI($F800) / IRQ($FB2D) / bankswitch trampoline($F237) / raster dispatch($FB3F) / scroll update($EAF7) / CHR load($F206).
8. `$F3BD` (RESET's only subroutine call) identified as a hardware check: reads a bitstream of its own machine code vs `$4017` sampling; mismatch→RTS normal boot; full match→LCG(5x+1) wipes 8KB save RAM + fills the palette with solid color + `JMP $F41E` infinite loop.
9. CHR: render a 32-bank contact sheet → classify font (0-2, including kanji officer/city names) / map / title logo ("©1992 NAMCOT")+character art / battle sprites.
10. Produce 6 evidence items + HTML report (Artifact) + mermaid raster flow diagram.

## Evidence chain summary (sanitized)
| E-id | severity | status | source_type | Reusable command pattern | Linked Finding |
|------|----------|--------|-------------|----------------|--------------|
| E-001 | info | observed | command | `python analyze.py` (header parse + 2x blank-padding proof) | F-dump |
| E-002 | info | observed | command | `python trace.py` (recursive 6502 tracer + N163 register write points) | F-arch |
| E-005 | info | observed | command | `python check.py` (`$F3BD` hardware check disassembly) | F-hwcheck |

> Offline case: evidence `repro_command` already contains local script paths, notes state offline, exempting the remote-reproducibility requirement.

## Finding / Path summary
- top_finding: startup-time `$F3BD` hardware authenticity check — `$4016/$4017` bitstream comparison; mismatch means RTS normal boot (real hardware / faithful emulators take this path); full match means LCG wipes the save + hangs. Mechanism high / intent (anti-piracy vs peripheral probing) medium.
- path_type: callflow
- path_one_liner: RESET→JSR $F3BD→(70 rounds of 4016/4017 bit comparison)→BNE $F421 RTS boot ‖ full match→SRAM 5x+1 wipe→solid palette→JMP self infinite loop

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| .nes file is twice the header-declared size; hash does not match databases | Packer appended 6395 lines of blank text to the ROM tail | `head -c 524304` to slice the real image | small |
| Linear disassembly desyncs immediately near $E000; register-write scan empty | Code and data tables are interleaved in the fixed bank; linear sweep is already misaligned by $F800 | Write a recursive-descent tracer starting from the vectors | medium |
| capstone not installed; suspected no 6502 support | —— | capstone>=5 ships `CS_ARCH_MOS65XX`; `CS_MODE_MOS65XX_6502` works directly | small |

## Toolchain findings
- capstone's MOS65XX architecture is sufficient for 6502 disassembly (works for NES/Famicom, C64, Apple II). Just `pip install capstone`; python is already yes in tool-index.
- Retro console ROM reverse needs no IDA/Ghidra; a recursive tracer + capstone + a self-written CHR/PNG renderer (pure stdlib zlib+struct, ~30 lines) covers triage→static→synthesis.
- master-route initially judged "NES/Famicom/6502/game" as ida-reverse; case-init corrected it to R0. R0 is the right landing spot.

## Key code/commands

```bash
# de-pad the contaminated .nes
head -c 524304 game.nes > game_clean.nes

# Disassemble the Namco163 fixed kernel bank (last 8KB → $E000)
python -c "from capstone import *; d=open('game_clean.nes','rb').read();
md=Cs(CS_ARCH_MOS65XX,CS_MODE_MOS65XX_6502);
[print(hex(i.address),i.mnemonic,i.op_str) for i in md.disasm(d[16+0x3E000:16+0x40000],0xE000)]"
```

```
Namco 163 (mapper 19) CPU mapping:
  $8000 <- reg $E000 (ZP shadow $E1)
  $A000 <- reg $E800 (ZP shadow $E2, write with ORA #$C0 to keep expansion audio always on)
  $C000 <- reg $F000 (ZP shadow $E3)
  $E000 fixed = last 8KB
  CHR 8×1KB <- reg $8000..$B800 (ZP shadow $AE-$B5)
  N163 cycle IRQ: counter $5000(lo) / $5800(hi+arm), NMI reloads from ZP $68/$69 every frame
  Expansion audio ports: address $F800 / data $4800, driver = PRG bank $2E entry $A003
  raster engine: ZP $60=remaining split bands, $62=busy flag, $63=split table row; $FB3F dispatches by $60 to ~10 band handlers
```

## Reusable patterns/script snippets
- **Recursive-descent 6502 tracer** (`trace()` in `work/sangokushi2-nes/trace.py`): ~40 lines, dedups with a basic-block set, follows bcc/bcs/.../jsr/jmp, stops at rts/rti/indirect jmp. Far more reliable than linear sweep for "code/data interleaved banks".
- **Pure stdlib CHR→PNG** (`chrmap.py`): 2bpp planar tile decoding + hand-written PNG (zlib.compress + struct + crc32), no PIL needed. Directly reusable for any NES/GB/GBA tile dump.
- **"File size is an integer multiple of the header-declared size" → suspect dump contamination/duplication first**: slice, then recompute the hash against databases.

## Improvement suggestions for this package
- Consider adding a `retro-console-reverse/` sub-skill (NES/SNES/GB/GBA/MD), or add a "6502 / iNES / retro console" section to `reverse-engineering/languages*.md`: capstone MOS65XX, recursive tracer template, mapper cheat sheet (1/4/19/...), CHR/tile render snippets. R0 currently catches it but has no targeted material.
- routing.json could add weak keywords for "famicom|nes|snes|game boy|6502|iNES|mapper" to avoid the initial verdict landing on ida-reverse.

## Evolution actions
- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs
- [x] Added pitfalls entries (this file)
- [x] Suggested adding retro-console material (see above; awaiting user confirmation on whether to PR)

## Environment info
- OS: Windows 11
- Tool versions: Python 3.13, capstone (pip latest, MOS65XX)
- Target platform/version: Nintendo Famicom, iNES mapper 19 (Namco 163), 1992 Namcot

## Sanitization requirements
This case's target is a 1992 commercial Famicom cartridge, not a private asset, with no domains/IPs/credentials. ROM data was not sent outside with the log; only format and architecture conclusions are recorded.

## Index sync
- Added a row to the "binary / firmware / CTF" subsection of `_index.md`, stats +1.

---
<!-- [evolution stats] Projects completed in this package: 22 | New patterns this time: recursive 6502 tracer + stdlib CHR→PNG | Toolchain issues fixed this time: 0 -->
<!-- [community contribution] Awaiting user confirmation on whether to PR the retro-console material to the main repo -->
