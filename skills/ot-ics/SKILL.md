---
name: ot-ics
description: Use for authorized OT/ICS security assessment covering Purdue model zoning, PLC/SCADA exposure, industrial protocol discovery, and safe passive-first evaluation.
---

# OT / ICS Security

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-pentest.md` — **a misstep in an industrial control environment can cause physical harm**
2. `NOW`: written authorization must state: site, network segments, whether active scanning / register writes are permitted
3. `NOW`: case-init; default **passive-first**; no PLC write operations before `ready_for_act`
4. `NEXT`: tool-index; most industrial tools require manual setup and an isolated lab network
5. `ACT`: asset and zone identification → exposure surface → read-only validation

## When to Use

- Industrial control / SCADA / DCS security assessment (authorized)
- Purdue model zoning and cross-zone channels
- Protocol exposure such as Modbus/DNP3/S7/EtherNet/IP
- Engineering workstations, HMIs, historians, jump hosts
- IT/OT convergence boundaries (firewall rules, data diodes)

## Safety Iron Rules (MUST)

```text
MUST NOT, without explicit permission:
- Write coils/registers to a PLC
- High-rate scan production OT across the network
- Interrupt paths related to safety instrumented systems (SIS)
Prefer: read-only identification, traffic mirroring, offline firmware/configuration analysis
```

## Workflow

### Phase 1 — Zones and Assets

```text
□ Purdue L0–L5 sketch: field devices → control → supervisory → site DMZ → enterprise
□ Asset inventory: PLC/RTU/HMI/engineering workstation/historian/jump host
□ Protocol and port baseline (authorized segments only)
```

### Phase 2 — Passive and Read-Only

```text
□ SPAN/mirror PCAP → protocol-reverse / Wireshark industrial dissectors
□ Offline audit of configuration and project files (TIA/RSLogix exports etc.)
□ Default credentials and cleartext protocols (Modbus has no authentication) recorded as Findings, no writes to disk or values
```

### Phase 3 — Restricted Active Work (authorized only)

```text
□ Low-rate identification, during a maintenance window
□ Prefer read-only function codes
□ Evidence for every step; stop immediately and report on any anomaly
```

### Phase 4 — Firmware/Patch Surface

```text
□ Controller firmware versions → CVE mapping (do not blindly flash firmware)
□ Combine with firmware-pentest for offline image analysis
```

## Toolchain

| Tool | Purpose | Notes |
|------|------|------|
| Wireshark industrial dissectors | Passive parsing | Mirror traffic |
| Nmap NSE (restricted) | Identification | Rate and time window |
| Claroty/Nozomi etc. | Asset discovery | Commercial/on-site |
| PLC vendor engineering software | Configuration audit | Offline first |
| binwalk / Ghidra | Firmware | Offline |

## References

- `references/ot-safe-assessment.md`
- `../firmware-pentest/` `../protocol-reverse/` `../network` via pentest-tools

## Routing Context

**Upstream**: MASTER R28  
**Downstream**: firmware deep dive `firmware-pentest`; protocols `protocol-reverse`; IT lateral movement `windows-ad`/`attack-chain`  
**Siblings**: never hit OT with default web-scan parameters

## Task Completion Self-Check

- [ ] Was passive/read-only the default, with authorization boundaries recorded?
- [ ] Were writes to control loops avoided (unless explicitly permitted)?
- [ ] Do Findings include physical/process impact statements?
- [ ] Checklist / journal?