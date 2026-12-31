# [seed] IoT router firmware extraction + UART serial root

## Scenario category
Firmware / IoT security

## Target overview
A mid/low-end home router: get the firmware bin from the vendor site, extract squashfs with binwalk, then attach a serial adapter to the device UART to get a root shell, and analyze its web admin UI and boot scripts.

## Full execution chain

### Part 1: firmware analysis

1. Download the firmware file (vendor site / OpenWRT / dump the flash yourself)
2. Basic identification
   ```bash
   file firmware.bin
   binwalk firmware.bin                    # see LZMA / SquashFS / U-Boot
   binwalk -E firmware.bin                 # entropy plot to judge encryption
   ```
3. Extract
   ```bash
   binwalk -e firmware.bin
   cd _firmware.bin.extracted/squashfs-root
   ```
4. Key static-analysis points
   ```bash
   find . -name 'shadow' -exec cat {} \;          # default password hashes
   find . -name '*.cgi' -o -name 'lighttpd*'      # web service
   find . -name 'rcS' -o -name 'init.d'           # boot scripts
   grep -r 'telnetd\|busybox' .                   # suspicious backdoors
   strings $(find . -name 'httpd') | grep -i 'admin\|debug\|backdoor'
   ```
5. Got `/etc/shadow`, crack offline:
   ```bash
   john --wordlist=rockyou.txt shadow
   ```

### Part 2: hardware UART

1. Open the case and inspect the PCB → find unpopulated 4-pin / 6-pin headers (usually unpopulated or with pins soldered)
2. Identify with a multimeter
   - GND (connected to the ground plane)
   - VCC (3.3V, stable at boot)
   - TX (level toggles a lot at boot; outputs toward UART → PC)
   - RX (basically unchanged at boot)
3. Connect a USB-TTL adapter (CP2102 / FT232)
   - router TX → USB-TTL RX
   - router RX → USB-TTL TX
   - router GND → USB-TTL GND
   - **do not connect VCC** (the device is self-powered)
4. Open a serial listener on the host
   ```bash
   sudo screen /dev/ttyUSB0 115200
   # or: minicom / picocom
   ```
5. Power on → watch U-Boot output → Linux boots → usually reaches a login prompt
6. Try default credentials / the cracked shadow password → get a root shell

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| binwalk extraction yields an empty directory | Some firmware uses a non-standard format (vendor-private header) | Manually extract with `dd` slices matched to offsets, or use `unblob` instead of binwalk | 1h |
| binwalk -E shows entropy near 1 | Fully encrypted | Find the decryption key used during firmware upgrade (usually hardcoded in the OEM tool) | hours |
| UART shows no characters at all | Wrong baud rate | Try 9600 / 38400 / 57600 / 115200 / 460800 / 921600 | 30min |
| UART shows characters but they are garbled | TX/RX swapped / level mismatch | 1) Swap TX and RX  2) Confirm the USB-TTL is 3.3V, not 5V | 30min |
| Login prompt but no usable password | Not cracked + vendor default changed | Interrupt during U-Boot with a keypress → `setenv bootargs ${bootargs} init=/bin/sh` → single-user | 1.5h |
| U-Boot does not respond to keypress interruption | Vendor disabled the console / changed the prompt | Find `bootdelay` in the firmware; physically short the SPI flash to induce a boot failure so U-Boot enters interactive mode | hours |
| Got root but telnetd does not work | Image lacks dropbear/telnetd | Mount USB and copy a busybox-static into it | 1h |

## Toolchain findings

- **unblob** is stronger than binwalk (recognizes more formats, does not get stuck on private headers)
- **firmware-mod-kit** is old but still usable for unpacking/repacking
- **firmwalker** automatically scans extracted squashfs for "sensitive leads" (credentials/private keys/URLs/binary backdoors)
- **EMBA** is a comprehensive firmware audit platform (automated firmwalker + binary CVE scanning + emulated boot)
- **FirmAE** boots IoT firmware under QEMU emulation, allowing dynamic web UI analysis without real hardware
- **ChirpStack USB-TTL** / **Bus Pirate** / **Tigard** all work; a cheap CP2102 is enough

## Key code/commands

Firmware audit one-shot:

```bash
# 1. Extract
unblob -k firmware.bin -o extracted/

# 2. Run firmwalker
git clone https://github.com/craigz28/firmwalker
./firmwalker.sh extracted/squashfs-root

# 3. Emulated boot (if supported)
docker run -it --rm -v $(pwd):/firmware firmae:latest \
  /work/run.sh -d 1 /firmware/firmware.bin

# 4. Web emulated → scan directly with nuclei / nikto / curl
```

Auto-try common UART baud rates:

```bash
for baud in 9600 19200 38400 57600 115200 460800 921600; do
    echo "--- $baud ---"
    timeout 3 sudo cat /dev/ttyUSB0 < <(stty -F /dev/ttyUSB0 $baud cs8 -cstopb -parenb)
done
```

Classic U-Boot single-user bypass:

```text
# Interrupt during U-Boot with a keypress (usually hold space or Ctrl+C)
=> setenv bootargs "console=ttyS0,115200 root=/dev/mtdblock2 rootfstype=squashfs init=/bin/sh"
=> saveenv
=> boot
# Lands directly in sh after boot, no password
```

## Improvement suggestions for this package

- `reverse-engineering/platforms.md` already has a firmware chapter; suggest splitting out `references/iot-firmware-cheatsheet.md`
- Add `reverse-engineering/references/uart-debug.md` covering UART/JTAG/SWD basics
- Add unblob / firmwalker to bootstrap manifest

## Reusable patterns/script snippets

**IoT security testing in 4 phases**:

```text
Phase 1 — Software
  · Vendor firmware download + binwalk/unblob extraction
  · Run firmwalker once
  · grep for default credentials / private keys / backdoor strings
  · QEMU-emulated boot to run a web vuln scan

Phase 2 — Hardware
  · Open the case, find UART/JTAG pads
  · Identify GND/VCC/TX/RX with a multimeter
  · Wire up USB-TTL, confirm 3.3V level

Phase 3 — Debugging
  · screen/minicom monitoring
  · Interrupt at U-Boot to enter interactive mode
  · init=/bin/sh single-user to bypass the password

Phase 4 — Exploitation
  · Root obtained → crack /etc/shadow offline
  · Inspect the web admin CGI binaries → find command injection / SSRF
  · Inspect UPnP / mDNS / Bluetooth broadcast logic
```

**Default credential cheat sheet** (common vendors):

```text
admin / admin
admin / password
root / root
root / 1234
support / support
ubnt / ubnt          # Ubiquiti
admin / 1234         # ZyXEL
```

## Evolution actions
- [ ] Split out iot-firmware-cheatsheet.md
- [ ] Create uart-debug.md
- [ ] Add unblob / firmwalker to bootstrap-manifest

## Environment info
- Kali 2026.x (binwalk / unblob / squashfs-tools / firmwalker)
- USB-TTL adapter: CP2102 / FT232 (3.3V level)
- Target: ARMv7 / MIPS router (commonly OpenWRT-derived firmware)

## Sanitization requirements
This entry is seed data written from public IoT security testing methods and involves no real vendor or model.
