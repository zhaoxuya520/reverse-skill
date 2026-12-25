# [seed] PCAP custom binary protocol reverse

## Scenario category
Packet capture analysis / protocol reverse

## Target overview
An IoT device / desktop client speaks a custom TCP binary protocol (not HTTP). A PCAP segment has been captured; you need to recover the frame structure, field meanings, and encryption layer (if any), and write a local client/server reproduction.

## Full execution chain

1. Open the PCAP in Wireshark and start with basic statistics
   - `Statistics → Conversations` to see IP/port pairs
   - `Statistics → I/O Graphs` to see data pacing
2. Identify the real application-layer stream (strip standard layers like TLS)
3. On a given TCP stream → `Follow → TCP Stream` → switch to RAW mode → export
4. Inspect at the byte level: are the first bytes of each frame a fixed magic / length field?
   ```bash
   xxd dump.bin | head -20
   ```
5. Look for patterns in hex mode: fixed header, length, TLV, CRC
6. Write a Python parser (struct + scapy) and decode frame by frame
7. In parallel, cross-check protocol fields from the binary decompilation (IDA / Ghidra around send/recv structs)
8. Verify: start your own client, send one frame → server response matches

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| Wireshark does not recognize the protocol, only shows "Data" | Private protocol with no dissector | Write a Wireshark Lua dissector, or analyze offline directly in Python | 30min |
| Looks random, every frame differs | There is a compression or encryption layer | Use entropy analysis (`ent dump.bin`) to determine encryption; look for nonce/IV fields | 1h |
| Length field does not add up | Length may be little-endian / big-endian / inclusive or exclusive of itself | Take several frames of different lengths and solve the equations | 40min |
| TLS captured but not decryptable | Client does not emit SSLKEYLOGFILE | Hook at the client process level (Frida on ssl_read/ssl_write) to capture plaintext | 1.5h |
| Data correct but server does not respond | Protocol carries an incrementing seq / nonce; replays are rejected | Work out how seq is computed (usually the previous frame's hash or an incrementing counter) | 50min |

## Toolchain findings

- A **Wireshark Lua Dissector** can turn a private protocol into a Wireshark visualization in under 100 lines
- With **scapy**, defining a `Packet` subclass is enough to write a Python parser
- **Kaitai Struct** describes protocol structure in YAML and generates parsers for multiple languages (Python/Java/C++/JS), good for long-term reuse
- **NetworkMiner** is better than Wireshark for post-hoc forensics (automatic file reassembly, credential identification)
- **ent / binwalk -E** for entropy; above 7.5 is almost certainly encrypted

## Key code/commands

scapy custom protocol example (TLV):

```python
from scapy.all import *

class MyMsg(Packet):
    name = "MyProto"
    fields_desc = [
        StrFixedLenField("magic", b"\xab\xcd", 2),
        ByteField("version", 1),
        ByteField("type", 0),
        LenField("length", None, fmt="H"),     # H = uint16 BE
        XIntField("seq", 0),
        StrLenField("payload", "", length_from=lambda p: p.length - 8),
        XShortField("crc", 0),
    ]

# Parse the PCAP
pkts = rdpcap('dump.pcap')
for p in pkts:
    if TCP in p and p[TCP].dport == 9527 and p.payload:
        msg = MyMsg(bytes(p[TCP].payload))
        msg.show()
```

Kaitai Struct YAML (preferred for long-term projects):

```yaml
# myproto.ksy
meta:
  id: myproto
  endian: be
seq:
  - id: magic
    contents: [0xab, 0xcd]
  - id: version
    type: u1
  - id: type
    type: u1
  - id: length
    type: u2
  - id: seq_no
    type: u4
  - id: payload
    size: length - 8
  - id: crc
    type: u2
```

Entropy analysis:

```bash
binwalk -E dump.bin             # entropy plot
ent dump.bin                    # numeric values
```

## Improvement suggestions for this package

- Add a "custom protocol reverse 4-step method" chapter to `reverse-engineering/platforms.md`
- Add `reverse-engineering/references/kaitai-cheatsheet.md` as a cheat sheet
- Add scapy (pip) and binwalk to bootstrap manifest

## Reusable patterns/script snippets

**Custom protocol reverse 4-step method**:

```text
1. Look at pacing (I/O graph + Conversations to find session boundaries)
2. Find frame boundaries (magic / length / terminator)
3. Decompose fields (fixed header, length, payload, checksum)
4. Verify encryption (entropy + find nonce + binary cross-check of the send function)
```

**Trick for finding frame length**:

Export all PSH packets on the same stream → look at each TCP segment's total length, and test whether the length field (try positions i, i+1, i+2) can derive the segment length.

## Evolution actions
- [ ] Add a protocol reverse chapter to reverse-engineering/platforms.md
- [ ] Add scapy / binwalk to bootstrap-manifest
- [ ] Add a Kaitai Struct cheat sheet

## Environment info
- Kali / Ubuntu, Wireshark 4.x, Python 3.10+, scapy 2.5
- Target protocol: custom TCP binary (with TLV / length prefix)
- Encryption layer: depends (commonly AES-CTR / ChaCha20)

## Sanitization requirements
This entry is seed data written from public protocol reverse methods and involves no real product.
