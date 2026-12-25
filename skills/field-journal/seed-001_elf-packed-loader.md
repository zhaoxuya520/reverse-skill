# [seed] ELF self-extracting loader reverse

## Scenario category
Binary analysis

## Target overview
Analyze an ARM64 ELF self-extracting loader disguised as a .sh script, and recover its decompression algorithm and payload injection flow.

## Full execution chain

1. `file` confirms the real type (ELF, not a shell script)
2. `readelf -l` inspects program headers → the 3rd PHDR is deliberately corrupted (0x0a padding)
3. `rabin2 -I` obtains architecture (AArch64), entry point, and compiler info
4. Load in IDA/Ghidra → analyze from the entry point
5. Identify the LZSS decompression loop (bitstream operations + sliding-window back-copy)
6. Identify the mmap → decompress → mprotect → jump injection flow
7. Rewrite the decompressor in Python and dump the payload
8. Analyze the payload contents (it references /proc/self/exe, indicating a process injector)

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| readelf errors out and cannot parse | The 3rd PHDR is deliberately filled with 0x0a | Ignore the corrupt PHDR; only look at the first 2 LOAD segments | 10min |
| IDA decompilation unreadable | ARM64 is bit-operation heavy; Hex-Rays optimizes poorly | Switch to the disassembly view and analyze by hand | 30min |
| Python decompressor outputs wrong data | Wrong return value on the pop_bit refill path (adcs vs adds) | Compare against the assembly carefully; refill returns bit31 of the newly loaded word | 2h |
| Unsure of the payload entry offset | The entry_offset field in the data table is unclear | Trace the loader function's `br mmap_base + 0x14`; entry is at +0x14 | 20min |

## Toolchain findings

- `file` is step one; never trust the file extension
- `rabin2 -I` is more fault-tolerant than `readelf` (it handles corrupt PHDRs)
- For bit-operation-heavy ARM64 code, a decompiler is worse than reading the assembly
- Python's struct module + a hand-written decompressor is the standard way to analyze custom compression

## Key code/commands

```bash
# Confirm the file type
file LinYuDriverLoader4.9.sh
# ELF 64-bit LSB executable, ARM aarch64

# Inspect program headers
readelf -l binary 2>/dev/null | head -20

# Extract the compressed data
dd if=binary bs=1 skip=$((0xa6a24)) count=1981 of=compressed.bin

# Compute the file offset
# vaddr 0x3d66bc → file_offset = 0x3d66bc - 0x330000 = 0xa66bc
```

```python
# LZSS decompressor core (simplified)
def decompress(data):
    shift_reg = 0x80000000
    # ... bitstream reads + literal/match branches
```

## Improvement suggestions for this package

- `elf-analysis.md` should add more characteristics for "custom compression algorithm identification"
- The ARM64 syscall table should include notes on cache maintenance instructions (dc cvau / ic ivau)
- Suggest adding a general methodology for "how to rewrite assembly algorithms in Python"

## Reusable patterns/script snippets

**Standard pattern for recognizing a self-extracting ELF**:
```text
entry point → small amount of init → call decompress function → mmap(RW) → decompress into the mmap region → mprotect(RX) → jump
```

**Generic ARM64 bitstream-read pattern**:
```text
lsl w4, w4, #1    # shift left (extract the top bit into carry)
cbz w4, refill    # if shifted empty, load a new 32-bit word from input
```

## Evolution actions
- [x] Updated sub-skill docs (elf-analysis.md added)
- [ ] No routing matrix update needed
- [ ] No bootstrap-manifest update needed

## Environment info
- OS: Linux/Android ARM64 target
- Tool versions: IDA Pro / Ghidra + radare2
- Target platform: Android ARM64 (AArch64)

## Sanitization requirements
This entry is seed data written from public technique patterns and involves no real target.

---
<!-- [community contribution] Seed data, no PR needed -->
