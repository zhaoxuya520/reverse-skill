# OT security assessment safety checklist

1. Authorization scope and emergency contacts
2. Whether active probing / write operations are allowed (default no)
3. Maintenance window and rollback plan
4. Traffic mirroring before port scanning
5. On a critical finding, stop expanding and report immediately
6. Report distinction: remotely exploitable vs requires physical access

Common protocol ports (for identification, not an exploitation manual): Modbus/TCP 502, S7comm 102, EtherNet/IP 44818, DNP3 20000.
