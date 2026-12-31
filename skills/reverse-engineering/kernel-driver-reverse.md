# Kernel Driver Reverse Engineering Reference

> Covers Windows/Linux kernel driver reverse engineering, Rootkit analysis, and C/C++ binary pattern recognition.

---

## Windows Driver Reverse Engineering

### Driver Types

| Type | Characteristics | Analysis focus |
|------|------|---------|
| WDM (Windows Driver Model) | Legacy drivers, manual IRP management | DriverEntry → device creation → dispatch routines |
| KMDF (Kernel Mode Driver Framework) | Modern framework, event-driven | EvtDriverDeviceAdd → queue → I/O callbacks |
| WDF (Windows Driver Foundation) | Collective term for KMDF + UMDF | Look for the WdfDriverCreate call |
| Minifilter | File system filter driver | FltRegisterFilter → pre/post callbacks |

### WDM Driver Analysis Flow

```text
1. Find DriverEntry (entry point)
   - IDA identifies it automatically, or search for IoCreateDevice / IoCreateSymbolicLink

2. Find the device name and symbolic link
   - IoCreateDevice → DeviceName (e.g. \Device\MyDriver)
   - IoCreateSymbolicLink → SymLink (e.g. \DosDevices\MyDriver)

3. Find the dispatch routines
   - DriverObject->MajorFunction[IRP_MJ_DEVICE_CONTROL] = DispatchIoctl
   - This is the entry point called from user mode via DeviceIoControl

4. Analyze IOCTL handling
   - switch(IoControlCode) dispatches different functions
   - IOCTL encoding: CTL_CODE(DeviceType, Function, Method, Access)
   - Method: METHOD_BUFFERED / METHOD_IN_DIRECT / METHOD_OUT_DIRECT / METHOD_NEITHER

5. Find vulnerabilities
   - User-controlled buffer length not validated → overflow
   - METHOD_NEITHER using a user pointer directly → arbitrary read/write
   - IOCTL permission not checked → callable by unprivileged users
```

### IOCTL Code Parsing

```python
# Parse an IOCTL code
def decode_ioctl(code):
    device_type = (code >> 16) & 0xFFFF
    access = (code >> 14) & 0x3
    function = (code >> 2) & 0xFFF
    method = code & 0x3
    
    methods = {0: "BUFFERED", 1: "IN_DIRECT", 2: "OUT_DIRECT", 3: "NEITHER"}
    access_types = {0: "ANY", 1: "READ", 2: "WRITE", 3: "READ|WRITE"}
    
    return f"DevType=0x{device_type:X} Func=0x{function:X} Method={methods[method]} Access={access_types[access]}"

# Example
decode_ioctl(0x80002034)
# DevType=0x8000 Func=0x80D Method=BUFFERED Access=ANY
```

### IDA Plugins

| Plugin | Purpose | Link |
|------|------|------|
| **Driver Buddy Reloaded** | Automatic IOCTL, dispatch, and device name identification | https://github.com/VoidSec/DriverBuddyReloaded |
| **WinDbg + IDA** | Kernel debugging + static analysis together | Built in |
| **FLIRT/Lumina** | Identify WDK library functions | Built into IDA |

### Reference Articles

- [Windows Drivers RE Methodology (VoidSec)](https://voidsec.com/windows-drivers-reverse-engineering-methodology/) — the most complete WDM driver reverse engineering methodology
- [Driver Reversing 101](https://eversinc33.com/posts/driver-reversing.html) — WDM vs KMDF comparison
- [Methodology of Reversing Vulnerable Killer Drivers](https://whiteknightlabs.com/2025/10/28/methodology-of-reversing-vulnerable-killer-drivers/) — vulnerable driver analysis

---

## Linux Kernel Module Reverse Engineering

### LKM (Loadable Kernel Module) Structure

```text
Key functions:
- init_module / module_init → executed when the module loads
- cleanup_module / module_exit → executed when the module unloads

Key structures:
- struct file_operations → character device open/read/write/ioctl
- struct net_device_ops → network device operations
- struct block_device_operations → block device operations
```

### Analysis Flow

```text
1. Confirm it is a kernel module
   file module.ko → "ELF 64-bit ... relocatable" (note: relocatable, not executable)

2. Find the init/exit functions
   readelf -s module.ko | grep -E "init_module|cleanup_module"
   Or look for module info in the .modinfo section

3. Find the file_operations structure
   Search for register_chrdev / cdev_add / misc_register
   → find the fops struct → locate the ioctl/read/write handlers

4. Analyze ioctl handling
   unlocked_ioctl / compat_ioctl functions
   → switch(cmd) dispatch

5. Look for Rootkit behavior
   - Modify sys_call_table → syscall hook
   - Modify the /proc filesystem → hide processes/files
   - Register netfilter hooks → hide network connections
   - Modify the VFS layer → hide files
```

### Common Rootkit Techniques

| Technique | Signature | Detection method |
|------|------|---------|
| syscall table hook | Modifies `sys_call_table` entries | Compare the in-memory table with vmlinux on disk |
| VFS hook | Modifies `file_operations` function pointers | Check whether fops pointers point outside the kernel code segment |
| Netfilter hook | `nf_register_net_hook` | Walk the netfilter hook list |
| kprobe/ftrace hook | Registers kprobe or ftrace callbacks | Inspect the ftrace registration list |
| eBPF rootkit | Loads a malicious BPF program | `bpftool prog list` |
| DKOM | Directly modifies kernel objects (process lists) | Walk the task_struct list and compare with /proc |

### Tools

| Tool | Purpose |
|------|------|
| `crash` | Kernel dump analysis |
| `volatility3` | Memory forensics (Linux profile) |
| `dmesg` / `journalctl` | Kernel logs |
| `lsmod` / `/proc/modules` | Loaded module list |
| `modinfo` | Module metadata |
| `strace` | System call tracing (user-mode view) |

---

## C/C++ Reverse Engineering Pattern Recognition

### Common C Patterns

| Source pattern | Disassembly signature |
|---------|-----------|
| `if-else` | `cmp` + `jcc` (conditional jump) |
| `switch-case` | Jump table (`jmp [rax*8 + table]`) or a chain of `cmp` |
| `for` loop | `cmp` + `jl/jle` + loop body + `inc/add` + `jmp` back |
| `while` loop | Condition test at the top of the loop |
| `do-while` | Condition test at the bottom of the loop |
| Function pointer call | `call rax` or `call [reg+offset]` |
| `struct` access | `[reg+fixed offset]` (e.g. `[rdi+0x10]`) |
| `malloc` + use | `call malloc` → return value stored in a register → later accesses use that register+offset |
| String comparison | `call strcmp` or `repe cmpsb` |

### C++-Specific Patterns

| Source pattern | Disassembly signature |
|---------|-----------|
| **Virtual function call** | `mov rax, [rcx]` (fetch vtable) → `call [rax+offset]` (call the virtual function) |
| **Constructor** | Allocate memory → write the vtable pointer → initialize members |
| **Destructor** | Clean up members → may call `operator delete` |
| **this pointer** | The first argument (rcx/rdi) is the object pointer |
| **Inheritance** | The vtable contains parent virtual functions + subclass overrides |
| **Multiple inheritance** | The object holds multiple vtable pointers (at different offsets) |
| **RTTI** | A `type_info` pointer sits before the vtable |
| **Exception handling** | `__cxa_throw` / `_CxxThrowException` |
| **STL containers** | `std::vector`: `{begin, end, capacity}` three-pointer structure |
| **std::string** | Small string optimization (SSO): short strings inline, long strings heap-allocated |

### vtable Reverse Engineering Method

```text
1. Find the vtable
   - Search for a contiguous array of function pointers (in .rodata or .rdata)
   - The constructor writes the vtable pointer with `mov [rcx], offset vtable`

2. Determine the class hierarchy
   - The -8 offset before the vtable is usually an RTTI pointer (if not stripped)
   - Multiple vtables sharing the first few entries → inheritance relationship

3. Annotate virtual functions
   - vtable[0] is usually the destructor (or deleting destructor)
   - Annotate by offset afterwards: vtable[1] = func1, vtable[2] = func2...

4. Operating in IDA
   - Create a struct at the vtable address (each field a function pointer)
   - Add comments on `call [rax+offset]` naming the virtual function called
```

### Struct Recovery

```text
Method 1: infer from access patterns
  mov eax, [rdi+0x00]  → field_0: int/ptr (4/8 bytes)
  mov ecx, [rdi+0x08]  → field_8: int/ptr
  movss xmm0, [rdi+0x10] → field_10: float

Method 2: infer from sizeof
  call malloc(0x30) → struct size 0x30 (48 bytes)
  
Method 3: infer from the constructor
  The constructor initializes every field → field types and offsets become obvious

Method 4: use IDA's "Create struct" feature
  Select the access pattern → Edit → Struct → Create struct from selection
```

---

## Common Compiler Signatures

| Compiler | Identification signature |
|--------|---------|
| MSVC | `_security_cookie` check, `__fastcall` calling convention, Rich Header |
| GCC | `__stack_chk_fail`, `-fstack-protector`, `.note.GNU-stack` |
| Clang/LLVM | Similar to GCC but different optimization patterns, `__asan_*` (if sanitizers are enabled) |
| MinGW | GCC signatures + Windows API calls |
| AOSP Clang | Android-specific `__android_log_print`, PGO markers |

### Optimization Level Identification

| Optimization level | Signature |
|---------|------|
| -O0 | Many redundant movs, every variable on the stack, no inlining |
| -O1 | Basic optimization, some variables in registers |
| -O2 | Loop unrolling, function inlining, tail-call optimization |
| -O3 / -Os | Aggressive inlining, vectorization (SIMD), hard-to-read code |
| PGO | Hot-path optimization, cold code split into `.text.cold` |
| LTO | Cross-module inlining, global dead code elimination |

---

## Kernel Debugging Environments

### Windows

```text
Debugger: WinDbg Preview
Connection: network debugging (recommended) or serial

Target machine setup:
bcdedit /debug on
bcdedit /dbgsettings net hostip:192.168.x.x port:50000

Debugger connection:
WinDbg → File → Attach to Kernel → Net → Port:50000 Key:xxx

Common commands:
!analyze -v          # automatic crash analysis
lm                   # list loaded modules
!drvobj \Driver\xxx  # inspect a driver object
dt nt!_DRIVER_OBJECT # display a struct
bp module!function   # set a breakpoint
```

### Linux

```text
Debugger: GDB + QEMU or kgdb

QEMU kernel debugging:
qemu-system-x86_64 -kernel bzImage -s -S ...
gdb vmlinux -ex "target remote :1234"

Common commands:
info threads         # kernel threads
lx-symbols           # load kernel symbols (requires scripts/gdb/)
p init_task          # inspect the init process
lx-dmesg             # kernel log
```

---

## Agent Action Anchors (Issue #65 U–AV)

Aligned with `references/nonpe-format-cookbook.md` §5 (short table; does not replace the flows above):

| ID | Action | Evidence |
|----|------|----------|
| AG | `DriverEntry` short → scan `MajorFunction` for non-empty slots, prioritize DEVICE_CONTROL/CREATE | `E-driver-irp-handlers` |
| AH | Build the IOCTL control code → handler table and METHOD_* | `E-driver-ioctl` |
| AI | Suspected BYOVD: compare against the public vulnerable driver list; record name/hash/signature and invocation intent; **do not write exploit steps** | `E-driver-byovd` |

## Reference Resources

| Resource | Description | Link |
|------|------|------|
| VoidSec driver RE methodology | Complete Windows WDM driver analysis flow | https://voidsec.com/windows-drivers-reverse-engineering-methodology/ |
| Elastic Rootkit series | Linux Rootkit taxonomy + detection | https://security-labs.elastic.co/security-labs/linux-rootkits-1-hooked-on-linux |
| Driver Buddy Reloaded | IDA driver analysis plugin | https://github.com/VoidSec/DriverBuddyReloaded |
| LOLDrivers | Known vulnerable driver list | https://www.loldrivers.io/ |
| Windows Driver Samples | Official Microsoft driver samples | https://github.com/microsoft/Windows-driver-samples |
| Linux Kernel Module Programming | Kernel module development tutorial | https://sysprog21.github.io/lkmpg/ |
| Trail of Bits - Devirtualizing C++ | vtable reverse engineering method | https://blog.trailofbits.com/2017/02/13/devirtualizing-c-with-binary-ninja/ |
