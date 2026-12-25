---
name: hardware-security
description: Use for authorized hardware and embedded interface security research including UART/JTAG discovery, debug pad triage, secure boot overview, and offline firmware extraction support.
---

# Hardware / Embedded Interface Security

## ACTION REQUIRED (run immediately after reading)

1. `NOW`: confirm **physical access authorization** and device ownership
2. `NOW`: ESD/power safety; read-only probing by default
3. `NEXT`: combine with firmware-pentest for image analysis
4. `ACT`: enclosure and debug interface identification → consoles → extraction

## When to use

- UART / JTAG / SWD debug port discovery
- Boot logs, root shell, boot interruption
- Flash extraction alongside teardown
- Feasibility assessment of secure boot/encrypted Flash (non-destructive first)

## Workflow

```text
□ Disassemble the authorized device; photograph and label test points
□ Find GND/VCC/TX/RX with a multimeter; logic level 1.8/3.3/5V
□ USB-TTL read-only logs; record baud rate
□ JTAG: enumerate IDCODE; assess whether it is locked
□ Extract image → hand off to firmware-pentest / ghidra
```

## Toolchain

| Tool | Purpose |
|------|------|
| USB-TTL / logic analyzer | UART |
| J-Link / CMSIS-DAP | Debug |
| bus pirate / flipper (lab) | Multi-protocol |
| binwalk / flashrom | Extraction |

## References

- `references/debug-interface-triage.md`
- `../firmware-pentest/` `../ot-ics/`

## Routing context

**Upstream**: MASTER R34  
**MUST NOT**: unauthorized teardown/damage of others' devices

## Completion checklist

- [ ] Are interface levels and pinout recorded?
- [ ] Is the image preserved with hashes?
- [ ] Checklist?
