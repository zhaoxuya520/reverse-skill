# Encryption / Encoding Tool Cheat Sheet

> Reverse engineering and CTF work frequently runs into encrypted/encoded/hashed data. This document lists the most practical tools by scenario.

---

## Automatic Identification + Decryption (when the cipher is unknown)

| Tool | Stars | Purpose | Link |
|------|-------|------|------|
| **Ciphey** | 18k+ | AI automatic identification and decryption (supports 50+ encodings/encryptions/hashes) | https://github.com/Ciphey/Ciphey |
| **CyberChef** | 29k+ | Online/offline encoding Swiss army knife (drag-and-drop operations) | https://github.com/gchq/CyberChef |
| **dcode.fr** | — | 900+ online cipher/encoding/math tools | https://www.dcode.fr/ |

### Using Ciphey

```bash
pip install ciphey
# Automatically detect and decrypt
ciphey -t "ciphertext"
# Read from a file
ciphey -f encrypted.txt
```

Ciphey supports: Base64/32/16, Caesar, Vigenere, XOR, AES (weak keys), Morse, Binary, Hex, URL encoding, HTML entities, hash identification, etc.

### Using CyberChef

```text
Online: https://gchq.github.io/CyberChef/
Offline: download the HTML file from the GitHub Release and open it directly

Common recipes:
- From Base64 → decode Base64
- XOR → XOR decryption (can brute-force the key)
- AES Decrypt → AES decryption
- Magic → automatically detect the encoding type
```

---

## Hash Identification and Cracking

| Tool | Purpose | Link |
|------|------|------|
| **hashID** | Identify hash types (MD5/SHA/bcrypt etc.) | https://github.com/psypanda/hashID |
| **hash-identifier** | Same, Python version | https://github.com/blackploit/hash-identifier |
| **haiti** | Modern hash identification tool (more accurate) | `gem install haiti` |
| **Hashcat** | GPU hash cracking | https://hashcat.net/ |
| **John the Ripper** | CPU hash cracking | https://www.openwall.com/john/ |
| **hashes.com** | Online hash lookup (rainbow tables) | https://hashes.com/ |

```bash
# Identify the hash type
hashid '5f4dcc3b5aa765d61d8327deb882cf99'
# Output: [+] MD5

# haiti (more accurate)
haiti '5f4dcc3b5aa765d61d8327deb882cf99'

# Hashcat cracking
hashcat -m 0 hash.txt rockyou.txt  # MD5
hashcat -m 1000 hash.txt rockyou.txt  # NTLM
```

---

## RSA Attacks

| Tool | Purpose | Link |
|------|------|------|
| **RsaCtfTool** | Automated RSA attacks (20+ attack types) | https://github.com/Ganapati/RsaCtfTool |
| **SageMath** | Math computation (large-number factoring/elliptic curves) | https://www.sagemath.org/ |
| **factordb.com** | Online large-number factorization lookup | http://factordb.com/ |
| **yafu** | Local large-number factorization | https://github.com/bbuhrow/yafu |

```bash
# RsaCtfTool automated attacks
python RsaCtfTool.py --publickey pub.pem --private
python RsaCtfTool.py --publickey pub.pem --uncipherfile cipher.txt

# Supported attacks:
# Wiener, Boneh-Durfee, Fermat, Pollard p-1, Williams p+1
# Common modulus, Small q, Hastads, Noveltyprimes, etc.
```

---

## XOR Analysis

| Tool | Purpose | Link |
|------|------|------|
| **xortool** | XOR key-length guessing + known-plaintext attack | https://github.com/hellman/xortool |
| **CyberChef XOR** | Visual XOR operations | Built into CyberChef |

```bash
# Guess the XOR key length
xortool encrypted_file
# Decrypt with the guessed key length
xortool -l 4 -c 00 encrypted_file

# Known-plaintext attack (when part of the plaintext is known)
xortool-xor -f encrypted -s "known_plaintext"
```

---

## Classical Ciphers

| Cipher type | Tool | Description |
|---------|------|------|
| Caesar | CyberChef / dcode.fr | Brute-force all 25 shifts |
| Vigenere | dcode.fr / Ciphey | Needs the key length guessed |
| Substitution | quipqiup.com | Frequency analysis, automatic solving |
| Enigma | dcode.fr | Online simulator |
| Rail Fence | dcode.fr / CyberChef | Rail fence cipher |
| Playfair | dcode.fr | Needs the key |
| Morse | CyberChef | Dots and dashes to text |
| Bacon | dcode.fr | Binary steganography |
| ROT13/47 | CyberChef / `tr` | Simple substitution |

---

## Encoding Identification and Conversion

| Encoding | Identification signature | Decoding method |
|------|---------|---------|
| Base64 | Trailing `=` or `==`, charset A-Za-z0-9+/ | `base64 -d` / CyberChef |
| Base32 | Uppercase letters + 2-7, trailing `=` | CyberChef |
| Base58 | No 0/O/I/l, common for short identifier encoding | CyberChef |
| Hex | Only 0-9a-f, even length | `xxd -r -p` / CyberChef |
| URL encoding | `%XX` format | `urldecode` / CyberChef |
| HTML entities | `&#XX;` or `&amp;` format | CyberChef |
| Unicode escape | `\uXXXX` format | Python `decode('unicode_escape')` |
| JWT | `xxxxx.yyyyy.zzzzz` (three Base64URL segments) | jwt.io / CyberChef |
| Brainfuck | Only the eight characters `><+-.,[]` | Online interpreter |
| Ook! | Only `Ook.` `Ook!` `Ook?` | Online interpreter |

---

## Identifying Encryption in Reverse Engineering

### Identifying algorithms by constants

| Constant/signature | Algorithm |
|-----------|------|
| `0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476` | MD5 |
| `0x6A09E667, 0xBB67AE85, 0x3C6EF372` | SHA-256 |
| `0x63, 0x7C, 0x77, 0x7B` (start of the S-Box) | AES |
| `0x243F6A88` (hex digits of π) | Blowfish |
| `0xB7E15163, 0x9E3779B9` | RC5/RC6/TEA |
| `0x61707865` ("expa") | ChaCha20/Salsa20 |
| `0xC6EF3720` | XTEA |

### Identifying by behavior

| Behavioral signature | Likely algorithm |
|---------|-----------|
| 256-byte lookup table + swap operations | RC4 |
| 16-byte blocks + multiple permutation rounds | AES |
| Feistel structure (left/right swap) | DES/Blowfish/TEA |
| Large-number multiplication/modular exponentiation | RSA |
| Elliptic curve point operations | ECDSA/ECDH |
| Fixed 64-round loop | TEA/XTEA |
| 32 rounds + delta constant | XTEA |

---

## Automated Cryptanalysis

| Tool | Purpose | Link |
|------|------|------|
| **FeatherDuster** | Automated cryptanalysis framework | https://github.com/nccgroup/featherduster |
| **PkCrack** | ZIP known-plaintext attack | https://www.unix-ag.uni-kl.de/~conrad/krypto/pkcrack.html |
| **bkcrack** | ZIP known-plaintext attack (modern) | https://github.com/kimci86/bkcrack |
| **z3** | SMT solver (constraint solving) | https://github.com/Z3Prover/z3 |
| **angr** | Symbolic execution (automatic input solving) | https://angr.io/ |

---

## Quick Decision Tree

```text
Given a piece of unknown data:

1. Look at the length and character set
   - Only hex characters → possibly hex encoding or a hash
   - Trailing = → Base64
   - Three dot-separated segments → JWT
   - 32/40/64 hex characters → hash (MD5/SHA1/SHA256)

2. Let Ciphey try automatically
   ciphey -t "data"

3. If Ciphey fails → use CyberChef Magic mode

4. If it is a hash → hashID to identify the type → Hashcat/John to crack

5. If it is RSA → RsaCtfTool automated attacks

6. If it is XOR → xortool to analyze the key

7. If it is legacy ZIP encryption → prefer the `bkcrack` known-plaintext attack; do not start with unevidenced password brute force

8. If it is custom encryption → reverse the algorithm in IDA/Ghidra → hand-write a decryption script
```

---

## Online Resources

| Resource | Link | Purpose |
|------|------|------|
| CyberChef | https://gchq.github.io/CyberChef/ | Universal encoding/decoding |
| dcode.fr | https://www.dcode.fr/ | 900+ cipher tools |
| quipqiup | https://quipqiup.com/ | Automatic substitution cipher solving |
| factordb | http://factordb.com/ | RSA large-number factorization |
| jwt.io | https://jwt.io/ | JWT decode/verify |
| hashes.com | https://hashes.com/ | Hash reverse lookup |
| crackstation | https://crackstation.net/ | Online hash cracking |
