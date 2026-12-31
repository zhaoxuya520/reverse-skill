---
name: protocol-reverse
description: Use for authorized reverse engineering of custom binary protocols, Protobuf/gRPC, WebSocket frames, and PCAP-driven protocol recovery.
---

# Protocol Reverse Engineering

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-reverse.md` — confirm authorization and routine-operation boundaries
2. `NOW`: confirm whether the task is **protocol/traffic/serialization-format** reversing (pure web parameter signing → go to `js-reverse/`)
3. `NOW`: if target network interaction is involved → `../scripts/case-init.ps1` to establish scope; if `auth` is not granted, ACT against the target is forbidden
4. `NEXT`: read `../tool-index.md`; bootstrap missing tools (tshark/wireshark etc. may need manual install)
5. `ACT`: enter workflow Phase 1 and produce a frame-layout or message-dictionary draft

## When to Use

- Custom TCP/UDP binary protocols
- Protobuf / gRPC / FlatBuffers / MessagePack
- WebSocket / MQTT / proprietary RPC
- Recovering fields and state machines from PCAP / PCAPNG
- Client-server validation, sequence numbers, encrypted frame headers

## Not This Skill

| Situation | Go to |
|------|------|
| HTTP parameter signing only / JS encryption | `js-reverse/` |
| TLS certificate issues only | `pentest-tools/` or a browser proxy |
| Deep protocol-stack work inside firmware + emulation | `firmware-pentest/`, then back to this skill |

## Workflow

### Phase 1 — Collection and Triage

```text
□ Obtain samples: PCAP / proxy export / client logs / binary
□ Mark direction: C→S / S→C; whether there is a handshake, heartbeat, reconnect
□ Fixed header? Magic? Length field? TLV? Fixed length?
□ Compressed (zlib/gzip/lz4) or encrypted (AES/ChaCha in-frame)?
□ tshark -r cap.pcap -T fields -e frame.number -e ip.src -e tcp.payload
```

### Phase 2 — Frame Layout Recovery

```text
□ Align several messages of the same kind; find invariant bytes / incrementing sequence numbers
□ Length field: big-endian/little-endian, header-inclusive/header-exclusive
□ Checksums: CRC16/32, checksum, HMAC positions
□ Draw the state machine: Connect → Auth → Ready → Request/Response → Close
□ Tools: Wireshark custom dissector draft / ImHex / 010 Editor template / Kaitai Struct
```

### Phase 3 — Serialization and Encryption

```text
□ Protobuf: recover .proto (blackboxprotobuf / pbtk / protoc --decode_raw)
□ gRPC: HTTP/2 headers + protobuf body
□ Encryption: locate key derivation (client so/dll/JS) → combine ida-reverse / js-reverse / apk-reverse
□ Replay: only inside the authorized scope; harmless fields first, then sensitive operations
```

### Phase 4 — Deliverables

```text
MUST produce:
- Message type table (name / opcode / fields)
- At least 1 reproducible decode command or script
- Evidence: raw hex excerpt + decode result (redacted)
```

## Toolchain

| Tool | Required | Purpose | Bootstrap |
|------|------|------|------|
| tshark / Wireshark | Strongly recommended | PCAP parsing | Manual / winget |
| Python3 | Yes | Decode scripts | System |
| blackboxprotobuf | Optional | Unknown protobuf | pip |
| ImHex / 010 | Optional | Structure templates | Manual |
| IDA / r2 / Ghidra | As needed | Client serialization functions | See the corresponding skill |

## References

- `references/protocol-workflow.md` — frame layout and Protobuf quick reference
- Related: `../ida-reverse/` `../js-reverse/` `../firmware-pentest/` `../pentest-tools/`

## Routing Context

**Upstream**: `MASTER-ROUTING` R21 · `routing.md`  
**Downstream**: need client algorithm → `ida-reverse`/`js-reverse`; need exploitation replay → `pentest-tools`/`api-security`  
**Siblings**: `malware-analysis` (C2 protocols), `digital-forensics` (traffic forensics)

## Task Completion Self-Check

- [ ] Was a message layout or state machine recovered (rather than just pasting hex)?
- [ ] Is there a reproducible decode command?
- [ ] Were scope / redaction rules followed?
- [ ] Was the field-journal / report Checklist written back?