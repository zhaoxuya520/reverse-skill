# EDR Hook Survey Quick Reference

> Authorized red team / adversary emulation / testing of your own products only; prohibited against unauthorized targets.

This document summarizes the monitoring points of mainstream EDR / AV products in user mode and kernel mode, to help red teams quickly pinpoint "what needs to be handled" during reconnaissance.

## 1. Mainstream EDR Fingerprints and Hook Pattern Quick Reference

| Vendor / Product | User-mode component | Kernel driver | Primary monitoring surface |
|------------|-----------|---------|-----------|
| CrowdStrike Falcon | `CSFalconService.exe`, `CSAgent.sys` injected into target processes | `CSAgent.sys`, `CSBoot.sys` | Heavy kernel callbacks + ETW-TI; relatively few user-mode hooks (cloud lookup) |
| Microsoft Defender for Endpoint (MDE) | `MsMpEng.exe`, `MpClient.dll` | `WdFilter.sys`, `WdBoot.sys`, `WdNisDrv.sys` | Comprehensive: AMSI + ETW-TI + ntdll inline hooks + kernel callbacks |
| SentinelOne | `SentinelAgent.exe`, `SentinelHelperService.exe` | `SentinelMonitor.sys`, `SentinelDeviceControl.sys` | Heavy ntdll user-mode hooks + kernel callbacks + proprietary ETW provider |
| Elastic Defend (formerly Endpoint Security) | `elastic-endpoint.exe` | `elastic-endpoint-driver.sys` | Primarily ETW + a small number of ntdll hooks, combined with uploads via Elastic Agent |
| ESET | `ekrn.exe`, `eamsi.dll` | `eamonm.sys`, `epfwwfp.sys` | Very many user-mode hooks (NtCreateFile / NtOpenProcess, etc.) |
| Sophos Intercept X | `SophosFileScanner.exe`, `SophosNtpService.exe` | `SophosED.sys`, `hmpalert.sys` | ntdll hooks + HMPA memory protection + kernel callbacks |
| Kaspersky | `avp.exe`, `klif.sys` | `klif.sys`, `klhk.sys` | Heavy user-mode hooks + KLIF proprietary minifilter + network filtering driver |
| Trend Micro Apex One | `TmListen.exe`, `TmCCSF.dll` | `tmcomm.sys`, `tmactmon.sys` | User-mode hooks + behavior monitoring driver |
| Carbon Black | `RepMgr.exe`, `RepWAV.exe` | `ParityDriver.sys` | Leans on kernel callbacks + ETW |

### Quick Fingerprint Script

```powershell
$edrSigs = @{
    'CSAgent'           = 'CrowdStrike Falcon'
    'SentinelAgent'     = 'SentinelOne'
    'elastic-endpoint'  = 'Elastic Defend'
    'ekrn'              = 'ESET'
    'MsMpEng'           = 'Microsoft Defender'
    'SophosFileScanner' = 'Sophos Intercept X'
    'avp'               = 'Kaspersky'
    'TmListen'          = 'Trend Micro Apex One'
    'cb'                = 'Carbon Black'
}

Get-Process | ForEach-Object {
    foreach ($k in $edrSigs.Keys) {
        if ($_.ProcessName -match $k) {
            "[+] $($edrSigs[$k]) detected: $($_.ProcessName) (PID $($_.Id))"
        }
    }
}

Get-ChildItem 'C:\Windows\System32\drivers\*.sys' |
    Where-Object { $_.Name -match 'CSAgent|Sentinel|elastic|eam|WdFilter|Sophos|klif|tmcomm|Parity' } |
    Select-Object Name, VersionInfo
```

## 2. Key User-Mode ntdll Hook Functions

Exports of `ntdll.dll` that an EDR almost certainly hooks (grouped by ATT&CK behavior):

| Function | Monitored behavior | ATT&CK |
|------|-----------|--------|
| `NtCreateThreadEx` | Remote thread injection, QueueUserAPC injection | T1055.002 / T1055.004 |
| `NtAllocateVirtualMemory` | Allocating RWX memory for shellcode | T1055 |
| `NtAllocateVirtualMemoryEx` | Cross-process memory allocation (new API in Win10+) | T1055 |
| `NtProtectVirtualMemory` | Changing page permissions RW->RX | T1055 |
| `NtWriteVirtualMemory` | Writing shellcode into another process | T1055.012 |
| `NtMapViewOfSection` | Section-based injection (Process Doppelganging / Ghosting) | T1055.013 |
| `NtCreateSection` | Used together with MapViewOfSection | T1055.013 |
| `NtOpenProcess` | Opening a target process to obtain a handle | T1057 |
| `NtQueueApcThread` / `NtQueueApcThreadEx` | APC injection | T1055.004 |
| `NtCreateProcess` / `NtCreateProcessEx` / `NtCreateUserProcess` | Creating child processes (including PPID spoofing) | T1106 |
| `NtSetContextThread` | Modifying thread context (thread hijacking injection) | T1055.003 |
| `NtResumeThread` | Resuming the thread after injection completes | T1055 |
| `NtQuerySystemInformation` | Enumerating processes / drivers / handles | T1057 / T1082 |
| `NtAdjustPrivilegesToken` | Privilege escalation to obtain SeDebugPrivilege, etc. | T1134 |
| `NtLoadDriver` | Loading kernel drivers (BYOVD) | T1543.003 |

### Verifying Whether a Hook Exists

```powershell
# 简单：把磁盘 ntdll 和当前进程的 ntdll 反汇编 diff
# 1. 拿磁盘 ntdll
copy C:\Windows\System32\ntdll.dll C:\temp\ntdll_clean.dll

# 2. 在 windbg 中 attach 任意进程，导出当前 ntdll 的 .text 段
# .writemem c:\temp\ntdll_live.bin ntdll!.text L?<size>

# 3. 用 IDA / radare2 反汇编 NtAllocateVirtualMemory，正常应该是：
#    mov r10, rcx
#    mov eax, <SSN>
#    test byte ptr [...]
#    jne ...
#    syscall
#    ret
# 如果第一条变成 jmp <某地址>，那就是 hook
```

## 3. Kernel Callback Monitoring Points

Common kernel callbacks registered by EDRs (all can be unregistered via the BYOVD route in `attack-chain`, but at high cost):

| API | Callback registration timing | Defender purpose |
|-----|--------------|-----------|
| `PsSetCreateProcessNotifyRoutineEx` | Process creation / exit | Intercepts suspicious child processes |
| `PsSetCreateThreadNotifyRoutine` | Thread creation / exit | Detects remote thread injection |
| `PsSetLoadImageNotifyRoutine` | Loading of a DLL / EXE into any process | Module integrity / unsigned-image blocking |
| `CmRegisterCallback` / `CmRegisterCallbackEx` | Registry operations | Persistence detection |
| `ObRegisterCallbacks` | Handle requests for `OpenProcess` / `OpenThread` | Prevents obtaining LSASS handles (T1003.001) |
| `MmRegisterPhysicalMemoryCallback` | Physical memory mapping | Defends against DMA / memory forensics |
| `IoRegisterFsRegistrationChange` | File system registration | Coordinates with minifilters |
| `KeRegisterNmiCallback` | NMI (rarely used by EDRs) | Anomaly monitoring |
| `EtwRegister` (kernel side) | Kernel ETW reporting | Coexists with ETW-TI |

### Enumerating Registered Callbacks with windbg

```text
0: kd> dx -r1 nt!PspCreateProcessNotifyRoutine
0: kd> dx -r1 nt!PspCreateThreadNotifyRoutine
0: kd> dx -r1 nt!PspLoadImageNotifyRoutine

0: kd> !object \Callback
0: kd> !object \Callback\ProcessObject
```

Or use tools such as PChunter / DRVHV to visually inspect the callback list as a regular user.

## 4. Statically Dumping the Hook Table (IDA + windbg Workflow)

### Workflow A: Single-Process Comparison

```text
1. 找一个已被 EDR 注入用户态组件的进程（任意已存活进程）
2. windbg attach (-pn target.exe)
3. lm m ntdll  → 拿到模块基址
4. .writemem c:\temp\ntdll_live.bin ntdll+0x0 L?<image size>
5. 把 C:\Windows\System32\ntdll.dll 复制为 c:\temp\ntdll_disk.dll
6. 在 IDA 里加载两个文件，跳到 NtAllocateVirtualMemory：
     - disk：标准 prologue
     - live：第一条 jmp <0x7FFE000000xx>
7. 跟着 jmp 目标地址 → 那就是 EDR 的 trampoline，dump 出来
8. 进 trampoline 看它最终落到哪个 DLL，确认 EDR 模块名
```

### Workflow B: Batch Hook Table Generation

Use `HookHunter` or a self-written script:

```powershell
# pseudo workflow，详见 references 提到的脚本
$disk = Get-Content C:\Windows\System32\ntdll.dll -Encoding Byte
$live = # 通过 OpenProcess + ReadProcessMemory 拿
# 对比 .text 段每个 export 的前 16 字节
```

## 5. Automatic Detection with pe-sieve

`pe-sieve` is the first choice for reconnaissance of EDR hooks and implant self-checks:

```powershell
# 基本扫描
pe-sieve64.exe /pid 1234

# 推荐组合（含 shellcode 与 hook 检测）
pe-sieve64.exe /pid 1234 /shellc 3 /modules 3 /imp 3 /data 3 /dir hooks_dump

# 关键参数：
#   /shellc N    shellcode 扫描等级 (0-3)
#   /modules N   模块完整性检查 (0-3)
#   /imp N       IAT hook 检查
#   /data N      数据段扫描
#   /dir <path>  dump 输出目录
```

Output produces `*.tag` files under `hooks_dump/<pid>.<name>/` listing hook addresses:

```text
modified_modules.tag 示例：
71f10000;ntdll.dll
71f1a3b0;hook;jmp_far
71f1c020;hook;jmp_near
```

These can be fed directly to IDA, jumping to the corresponding RVA for follow-up analysis.

### Embedding pe-sieve in the Implant (Self-Check)

In practice, `pe-sieve` is often compiled as a lib (`libpe-sieve`) so the implant first self-checks at startup: if ntdll has hooks, it triggers the unhook workflow; if it finds itself hooked, it should be extra cautious, as it may be in a sandbox.

## 6. Dynamic Observation with API Monitor v2

API Monitor v2 (Rohitab) is suitable for observing, in a lab, where and when an EDR inserts hooks:

```text
1. 启动 API Monitor v2（管理员）
2. API Filter 勾选：
     - NT Native API → Memory Management
     - NT Native API → Process and Thread
     - Windows Defender / AMSI（如果可见）
3. Monitor New Process → 选择 implant 测试样本
4. 观察：
     - NtAllocateVirtualMemory 调用顺序
     - 是否被 EDR DLL 中转
5. 在 Modules tab 看哪些 EDR DLL 被 LoadLibrary 注入
```

## 7. Common EDR DLLs (User Mode) Quick Reference

| DLL | Vendor | Notes |
|-----|------|------|
| `umppc*.dll` | Microsoft Defender | MpClient userland |
| `mpoav.dll` | Microsoft Defender | AMSI provider |
| `aswAMSI.dll` | Avast | AMSI provider |
| `eamsi.dll` | ESET | AMSI provider |
| `IDPMServiceClient.dll` | Sophos | HMPA injection |
| `klsihk64.dll` | Kaspersky | Injected into target processes |
| `CrowdStrike.Sensor.dll` | CrowdStrike | Old versions; new versions rely mainly on the kernel |
| `SentinelInjection64.dll` | SentinelOne | User-mode injection |
| `TmUmEvt64.dll` | Trend Micro | Behavior monitoring |

After confirming the target EDR, decide which DLL to reverse to obtain the hook table.

## Reference Links

- pe-sieve: <https://github.com/hasherezade/pe-sieve>
- HollowsHunter: <https://github.com/hasherezade/hollows_hunter>
- API Monitor v2: <http://www.rohitab.com/apimonitor>
- MITRE ATT&CK T1562: <https://attack.mitre.org/techniques/T1562/>
- MITRE ATT&CK T1055: <https://attack.mitre.org/techniques/T1055/>
- ired.team EDR notes: <https://www.ired.team/offensive-security/defense-evasion>

## Routing Callback

After completing the hook survey, return to Step 3 of `SKILL.md` to choose the bypass technique combination, then proceed following `references/unhook-techniques.md` and `references/telemetry-blinding.md`.
