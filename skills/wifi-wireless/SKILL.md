---
name: wifi-wireless
description: Use for authorized wireless security assessment including Wi-Fi capture, WPA handshake analysis, rogue AP detection research, and lab-only deauth testing.
---

# Wi-Fi / Wireless Security

## ACTION REQUIRED (run immediately after reading)

1. `NOW`: read precedent-pentest; **wireless attacks carry high legal risk**, written authorization and physical scope are mandatory
2. `NOW`: scope must state target SSID/BSSID/site; scanning neighbor networks is forbidden
3. `NEXT`: confirm the adapter's monitor mode capability
4. `ACT`: reconnaissance → capture → analysis (lab first)

## When to use

- Authorized Wi-Fi security assessment
- WPA/WPA2 handshake capture and offline assessment
- Rogue AP / evil twin hotspot detection research
- Enterprise wireless segmentation and captive portal security

## Workflow

```text
□ iwconfig / airmon-ng into monitor mode (lawful environment)
□ airodump-ng locked onto the target BSSID channel
□ Handshake or PMKID capture (target only)
□ hashcat/aircrack offline passphrase policy assessment
□ Report: encryption type, isolation, portal bypass, recommendations
```

## Toolchain

| Tool | Purpose |
|------|------|
| aircrack-ng suite | Capture/assessment |
| hcxdumptool / hcxtools | PMKID |
| hashcat | Passphrase assessment |
| Wireshark | Management frame analysis |

## References

- `references/wireless-lab-rules.md`
- `../pentest-tools/` `../attack-chain/` (proximity chapter)

## Routing context

**Upstream**: MASTER R29  
**MUST NOT**: unauthorized deauth, operations against non-target customer networks

## Completion checklist

- [ ] Was the target BSSID strictly locked?
- [ ] Does the report include hardening recommendations?
- [ ] Checklist?
