# Protocol reverse quick reference

> Applies to: the `protocol-reverse` skill · 2026-07-18

## Common layout patterns

| Pattern | Trait | Hint |
|---------|-------|------|
| Fixed header + body | Length in the first 2/4 bytes | Check whether the length includes the header |
| Magic number | Fixed value such as `0xDEAD` | Makes stream resynchronization easier |
| TLV | Repeating type-length-value | The type enum is the message dictionary |
| Protobuf | Varint field numbers | `protoc --decode_raw` |
| Encrypted frames | High entropy, no plaintext URLs | Look for the nonce/IV neighborhood first |

## Minimal Python skeleton

```python
import struct
def parse_frame(buf: bytes):
    magic, length, msg_type = struct.unpack_from(">IHI", buf, 0)
    body = buf[10:10+length]
    return {"magic": magic, "type": msg_type, "body": body}
```

## Extract TCP payload from a PCAP

```bash
tshark -r cap.pcap -Y "tcp.port==4433" -T fields -e tcp.payload | head
```
