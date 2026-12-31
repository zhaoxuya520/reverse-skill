# 2026-08-06 Self-keyed rotate/XOR wrapping of a Cortex-M virtual-disk upgrade firmware

## Scenario category

Binary / firmware reverse

## Target overview

Analyze a Cortex-M debug tool upgrade package, identify its custom wrapping algorithm, and distinguish the application image in the upgrade package from the USB Mass Storage bootloader resident on the device.

## Scope summary (sanitized)

- auth_basis: own_system
- network_profile: authorized_target_only (actually a local offline sample)
- asset_types: [firmware_container, cortex_m_application, usb_msc_updater]

## Roles

- lead_role: lead
- specialists: [cre, cce, doc]

## Full execution chain

1. Run length, entropy, tail-period, and block statistics on the original package; find the file size is a multiple of 1 KiB and the tail has a 7-byte period.
2. Starting from Cortex-M vector-table constraints, enumerate single-byte rotate/XOR relations and recover the first block first.
3. Find that each 1 KiB block resets the rotation phase, and that the block's first ciphertext byte can serve directly as that block's XOR mask.
4. Decode each block with `P[i] = ROR8(C[i], (3*i) mod 7) XOR C[0]`, and rebuild the original package byte by byte with the inverse transform.
5. Cross-validate against a second official firmware from the same series: the same format recovers a valid vector table, version strings, and readable code; all block-first plaintext bytes are zero.
6. Derive the application base from vector target addresses and file offsets, confirming the upgrade package does not contain a preceding bootloader.
7. Combined with the official "enter bootloader / emulate a USB drive" instructions, reconstruct the external flow of copying MSC files to Flash writes, and mark bootloader internals as inference.
8. Test the trailing 32-bit field against common CRCs, STM32 hardware CRC, Adler, and checksums; no match, kept as an unresolved integrity field.

## Evidence chain summary (sanitized)

| E-id | source_type | Reusable command pattern | Linked Finding |
|---|---|---|---|
| E-001 | local_binary | block entropy, periodic tail, vector constraints | F-001 |
| E-002 | derived_algorithm | block-first mask + ROR/XOR + round-trip | F-001 |
| E-003 | static_analysis | vectors, strings, Thumb disassembly | F-002 |

## Finding / Path summary

- top_finding: some high-entropy firmware packages are merely self-keyed ROR/XOR obfuscation that resets every 1 KiB; do not classify them prematurely as standard encryption.
- path_type: solve/callflow
- path_one_liner: periodicity and block structure → vector-table crib → first-block recovery → block-boundary reset → second-firmware cross-validation → application/bootloader boundary → MSC upgrade external flow.

## Pitfall log

| Problem | Cause | Fix | Time spent |
|---|---|---|---|
| First used each block's "most common byte after de-rotation" as the mask; a few blocks still garbled | The most common plaintext byte in text-dense blocks is not necessarily zero | Compare the block-first-byte model; garbling disappeared and reproduced on the second firmware | medium |
| A single whole-file XOR/rotate only works at the beginning | Rotation phase and mask reset every 1 KiB | Explicitly split into `0x400` blocks | low |
| IDA and radare2 fail to start | No IDA path on this host; the r2 bootstrap installer is broken | Use Python + Capstone to validate the Cortex-M entry | medium |
| Saw `firmware_crc32` and assumed the tail was a standard CRC32 | The string is a metadata key; it cannot prove the tail parameter or coverage | Systematically rule out common families, then keep it unknown; do not force a name | low |

## Toolchain findings

- Python suits bit-transform enumeration, round-trips, and cross-sample invariant validation.
- Capstone suffices to validate the Cortex-M vector entry and local control flow when IDA/Ghidra/radare2 are unavailable.
- String-recovery quality is a strong signal for comparing candidate mask models, but must be combined with absolute pointers and disassembly; do not rely on "looks readable" alone.

## Key algorithm

```text
block_size = 0x400
mask = packed_block[0]
rotation(i) = (3 * i) mod 7
plain[i] = ROR8(packed[i], rotation(i)) XOR mask
```

The inverse transform uses `ROL8`; the acceptance criterion is that re-encoding is byte-identical to the original package.

## Improvement suggestions for this package

- Add a "does the block boundary reset the period" check to the firmware-pentest container identification stage.
- When a heuristic zero-byte crib fails on a few blocks, test block-start/block-end self-describing masks first.
- For "upgrade package contains only the application" cases, the report must clearly separate bootloader internal behavior from protocol-layer inevitable behavior.

## Reusable patterns

1. First check whether the period resets at common Flash/transport block sizes (256, 512, 1024, 2048, 4096).
2. Use the Cortex-M SRAM stack pointer and Thumb Reset Vector as strong cribs.
3. For each candidate model run three validations: whole-file round-trip, reproduction on a second sample, absolute-address reference consistency.
4. When the tail field matches no common checksum, do not treat variable names or strings as algorithm evidence.

## Evolution actions

- [x] Added a field-journal record
- [x] Updated the field-journal index
- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs

## Environment info

- OS: Windows
- Tool versions: Python 3.12, Capstone 5.0.6
- Target platform/version: Cortex-M3 / F1-compatible MCU, application-area firmware

## Sanitization check

- [x] No real domains, IPs, credentials, tokens, PII
- [x] No local absolute paths
- [x] No sample file body or sample hash
- [x] Vendor, product, and version info generalized
