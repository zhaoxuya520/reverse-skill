---
name: radio-sdr
description: Use for authorized RF/SDR security research including signal identification, replay feasibility study in shielded labs, and wireless protocol analysis outside classic Wi-Fi.
---

# RF / SDR Security Research

## ACTION REQUIRED (run immediately after reading)

1. `NOW`: **spectrum use and transmission are strictly regulated by law**; authorized bands/shielded rooms/lab targets only
2. `NOW`: scope must state the device, band, and whether transmission is allowed (receive-only by default)
3. `ACT`: receive-only identification → demodulation analysis → lab reproduction assessment

## When to use

- Non-Wi-Fi RF such as wireless remotes/sensors (authorized)
- Protocol research such as ADS-B/remote control (lawful reception)
- Division of labor with wifi-wireless: this skill focuses on **generic SDR RF**; Wi-Fi offense/defense goes to R29

## Workflow

```text
□ Regulatory and licensing confirmation
□ Receive only: identify center frequency and modulation
□ GNU Radio / URH analysis
□ Replay only in a shielded room with written permission
□ Conclusion focuses on: whether unauthorized control is possible / hardening recommendations
```

## Toolchain

| Tool | Purpose |
|------|------|
| RTL-SDR / HackRF (compliant) | Transmit/receive hardware |
| URH / GNU Radio | Analysis |
| Inspectrum | Signals |

## References

- `references/sdr-lab-rules.md`
- `../wifi-wireless/` `../ot-ics/` `../hardware-security/`

## Routing context

**Upstream**: MASTER R38  
**MUST NOT**: interfere with public communications, transmit without authorization

## Completion checklist

- [ ] Is receive-only the default, with regulatory boundaries recorded?
- [ ] Checklist?
