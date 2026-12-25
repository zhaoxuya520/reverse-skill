# Non-PE / Multi-Format Agent Response Recipe U–AV + AW–DN

> Parallel to the PE anti-debug recipe A–T (`../anti-analysis.md`): gives "trigger → one-line action → Evidence" by **file type**.  
> It is **not** a second master workflow. After Triage identifies the type, jump to the corresponding skill + this table.  
> Default is **authorized isolated lab / authorized samples and devices**. Wiper, BYOVD, reflective injection etc. are written as **detection and forensics**, not as unauthorized damage/exploitation tutorials.  
> Failed bypass or recovery MUST still be recorded as Evidence; silently treating it as "harmless" is forbidden.
>
> §1–§8 / U–AV = original rules (Issue #65). §9–§23 / AW–DN = extended rules (Issue #87, after dedup + semantic enhancement + edge-case patches).

## 0. Routing Quick Reference

| Type clue | Main skill | Section in this table |
|----------|----------|----------|
| .bat / .cmd / batch | malware-analysis | §1, §19 |
| .ps1 / PowerShell | malware-analysis | §2, §20 |
| Office macros / VBA / XLM / .docm/.xlsm | malware-analysis | §3 (includes DD OLE extraction, DJ XLM macros) |
| .docx/.xlsx/.pptx OOXML external links / DDE / .rtf OLE | malware-analysis | §10 (includes DK RTF) |
| Web/frontend JS obfuscation, JSVMP | js-reverse | §4, §21 (includes DE/DF) |
| .sys / kernel driver | reverse-engineering/kernel-driver-reverse.md + cre | §5 |
| .dll focus | malware-analysis / re-agent-workflow | §6 (deduplicated with A–T) |
| APK / Magisk / hidden icon | apk-reverse | §7–§8, §23 |
| .pdf / PDF documents | malware-analysis | §9 |
| .wasm / WebAssembly | reverse-engineering | §11 |
| .jar/.class / Java bytecode | reverse-engineering | §12 |
| .exe (AutoIt) / .au3 | malware-analysis | §13 |
| .hta / HTML Application | malware-analysis | §14 |
| .wsf/.jse/.vbe | malware-analysis | §15 |
| .msi / Windows Installer | malware-analysis | §16 |
| .reg / registry scripts | malware-analysis | §17 |
| .vbs / VBScript | malware-analysis | §18 |
| Xposed/LSPosed modules | apk-reverse | §22 |
| ELF / Linux binaries | reverse-engineering | → elf-analysis.md, anti-analysis.md |
| Mach-O / macOS/iOS | reverse-engineering | → platforms.md |
| Python bytecode | reverse-engineering | → languages.md |

## 1. BAT/CMD (U V W)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **U** | Many SET single-character variables + %a%%b% concatenation, or ^ line-continuation splitting commands | Expand SET line by line; produce the command list after restoration; batch deobfuscation tools may be used; **forbidden** to treat unrecovered code as "no action" | E-batch-deobf | P0 |
| **V** | Garbled when opened as text, HEX header FF FE (UTF-16 LE BOM) | Confirm the BOM → convert to UTF-8 and parse; or chcp 65001 + type | E-batch-encoding | P2 |
| **W** | Large amounts of REM/::, redundant GOTO/labels drowning the real logic | Strip comments; trace the real GOTO path; execute in isolation and capture the actual cmd command log | E-batch-deadcode | P1 |

## 2. PowerShell (X Z)

> Numbering keeps the proposer's convention: **there is no patch Y**.

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **X** | Multi-layer FromBase64String / Gzip / Compress / nested -replace | Decode **layer by layer**; record each layer's result separately; tools optional (PowerDecode etc.), or manual/scripted when unavailable | E-ps-decode-layer-N | P0 |
| **Z** | Reversed strings, fragments + concatenation followed by Invoke-Expression/IEX | Restore the full string; breakpoint IEX or enable script block logging; put the cleartext command into Evidence | E-ps-string-restore | P1 |

## 3. VBA Macros / XLM (AA AB AC DD DJ)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **AA** | olevba/OLEDump shows only P-Code, source stream empty (VBA Stomping) | P-Code decompilation tools; if incomplete, observe via Word/Excel macro debugging; state the limitation | E-vba-pcode | P0 |
| **AB** | Large Chr() concatenations or Base64 strings, suspected shellcode/nested script | Restore the string in the immediate window/script; classify after decoding; watch CreateObject/Shell dynamically | E-vba-str-decode | P1 |
| **AC** | Meaningless If 1=2, or InsertLines/DeleteLines self-modification | Statically follow the real branch; dynamically bp the self-modification API and dump the modified macro | E-vba-selfmod | P2 |
| **DD** | olevba/oledump detects a VBA macro project (vbaProject.bin); extension .docm/.xlsm/.pptm | oledump.py to inspect the OLE stream structure; olevba to extract VBA source and detect suspicious APIs; check AutoOpen/Workbook_Open auto-exec macros | E-office-vba | P0 |
| **DJ** | .xls/.xlsm contains Excel 4.0/XLM macros (hidden in cell formulas, not the VBA stream); olevba detects XLM macro markers | olevba --xlm to extract XLM macro formulas; check EXEC/CALL/REGISTER functions in hidden sheets; XLMMacroDeobfuscator dynamic emulation for recovery | E-office-xlm | P0 |

## 4. JavaScript (AD AE AF) → main path js-reverse

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **AD** | Custom bytecode array + while/switch interpreter (JSVMP) | Find the VM entry and opcode dispatch; dynamic log traces; AST + dynamic dual track; see js-reverse DeepDive | E-js-vmp | P0 |
| **AE** | while(1){switch} + large string array indexing | AST/Babel reconstruction; restore strings from array indices; wakaru etc. optional; **do not** paste the whole PE ollvm-deobfuscation long text | E-js-deobf | P0 |
| **AF** | debugger statements, hijacked console, performance.now deltas, DevTools detection | Disable breakpoints/fix the time source/use a headless browser; patch the detection points; authorized page | E-js-anti-debug | P1 |

## 5. SYS Kernel Drivers (AG AH AI)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **AG** | DriverEntry is very short; the logic is not at the entry | Scan MajorFunction[] for non-empty slots; prioritize IRP_MJ_DEVICE_CONTROL/CREATE; put the address list into evidence | E-driver-irp-handlers | P0 |
| **AH** | DeviceIoControl / IOCTL dispatch exists | Build a control code → handler table; label METHOD_* and buffer direction; user-mode communication surface | E-driver-ioctl | P0 |
| **AI** | The sample loads/drops a well-known vulnerable driver or an abnormally signed driver (BYOVD pattern) | Compare against **public** lists such as LOLDrivers; record driver name/hash/signature; analyze **invocation intent**; do **not** expand exploit steps | E-driver-byovd | P1 |

See kernel-driver-reverse.md for the flow; this table only adds agent action anchors.

## 6. DLL (AJ–AQ) — deduplicated with A–T / #72

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **AJ** | DLL analysis only looked at exports/EP, ignoring TLS or DllMain | **Both TLS callbacks and DllMain must be examined**; dynamic breakpoint order still follows the four-stage rocket (TLS→EP/DllMain→API→ExitProcess) | E-dll-tls-dllmain | P0 |
| **AK** | Export names benign then malicious, wrong names, or exports inconsistent with behavior | Cross-check the export table against actual calls; anomalous export list | E-exports-anomaly | P0 |
| **AL** | No exports or very few exports, yet it is still loaded | Locate from the entry, strings, xrefs, and callers; do not give up because "there are no exports" | E-dll-noexport | P0 |
| **AM** | Static IAT lacks a DLL used only at runtime | **See A–T patch R** (Delay-Load / E-delay-import); the long text is not duplicated here | E-delay-import | P0 pointer |
| **AN** | Export function parameters and calling convention need recovery | Cross-references + dynamic inspection of registers/stack; annotate stdcall/fastcall etc. | E-dll-export-abi | P1 |
| **AO** | Suspected DLL hijacking/side-loading | Check same-name DLLs in the application directory, search paths, KnownDLLs; legitimate program + anomalous DLL combination | E-dll-sideload | P1 |
| **AP** | Traces of fileless mapping/reflective loading | Memory characteristics, loader behavior, pathless modules; forensics in an authorized environment | E-dll-reflective | P1 |
| **AQ** | Lowering risk solely because export names "do not look malicious" | **Forbidden** to judge safety from export names alone; combine section permissions, entry, strings, and dynamic behavior | E-dll-export-priority | P1 |

The DLL/SYS hard gate still applies: E-imports + E-exports (see re-agent-workflow).

## 7. Android Wiper / Persistence (AR AS AT) → apk-reverse

> **Authorized samples, images, or test devices only.** The actions are detection and extraction of IOCs and persistence paths, not carrying out damage.

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **AR** | Magisk module/script contains **wiper-characteristic commands** such as database deletion, flashing, or bulk rm on system partitions | Signature command table + module paths; mark high-risk destructive capability; do not execute wiper commands | E-android-wiper-cmd | P0 |
| **AS** | Looped curl|sh / remote script fetch, unusual C2 URLs | Extract URLs; analyze whether the downloaded body contains wiper commands; record temporary paths | E-android-wiper-backdoor | P0 |
| **AT** | /data/adb/service.d, post-fs-data.d, suspicious /system/priv-app etc. | List persistence scripts/APKs; put content summaries into evidence | E-android-persistence | P1 |

## 8. Android Transparent/Hidden Icons (AU AV) → apk-reverse

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **AU** | LAUNCHER icon fully transparent/empty label, Theme.NoDisplay, no LAUNCHER category, component disabled | aapt dump badging + manifest; decompile and inspect icon pixels; put anomalies into evidence | E-android-hidden-icon-manifest | P0 |
| **AV** | Installed but no desktop icon, background traffic/autostart/high-risk permissions/dynamically restored icon | pm list vs the desktop; dumpsys package; broadcasts and device_admin; put behavior into evidence | E-android-hidden-icon-behavior | P1 |

---

> **§9–§23 below are Issue #87 extended rules (AW–DC).**
> ELF (→ elf-analysis.md), Mach-O (→ platforms.md), and Python (→ languages.md) sections duplicated in existing files have been removed.

## 9. Malicious PDF Documents (AW AX AY AZ)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **AW** | pdfid detects /JS, /JavaScript, /OpenAction, /AA, /Launch counts > 0 (including obfuscated counts with hex-encoded names like /4A#61#76#61...) | pdfid -e statistics (compare plain vs obfuscated counts); pdf-parser to extract suspicious objects; peepdf interactive analysis + JS emulation | E-pdf-autoaction | P0 |
| **AX** | pdfid detects /EmbeddedFile > 0; object streams contain FlateDecode/ASCIIHexDecode cascaded filter chains; or an encoded payload is hidden in /Annot objects | pdf-parser to extract stream data; peepdf to decode multi-level cascaded filters (including AES-encrypted streams with security handler r5/r6); inspect Annotation objects; file to identify the decoded result type | E-pdf-embedded | P0 |
| **AY** | The extracted PDF JS contains heavy eval, unescape, String.fromCharCode, atob | peepdf JS emulation environment execution tracing; decode Base64/Hex/ROT13 layer by layer; CyberChef as an aid | E-pdf-js-deobf | P1 |
| **AZ** | Anomalous PDF structure: /JBIG2Decode, manipulated XREF tables, jumping object numbers | pdfid -d to rename suspicious keywords; check known CVE exploitation patterns; extract exploit trigger conditions | E-pdf-exploit | P1 |

## 10. Office OOXML / DDE / RTF (BA BB DK) → complementary to §3 VBA

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **BA** | After unzipping docx/xlsx/pptx, word/_rels/ or xl/_rels/ contains suspicious external relationships (including remote template injection) | Check *.rels external links; check vbaData.xml; extract embedded OLE objects; check protocol handler abuse (ms-msdt: / search-ms: / ms-officecmd:) | E-office-ooxml | P0 |
| **BB** | The document contains DDEAUTO or DDEEXEC field codes that execute external commands via fields | olevba --dde scan; extract DDE command arguments; check whether they point at PowerShell/external exe | E-office-dde | P0 |
| **DK** | .rtf file contains embedded OLE objects (not OOXML, not classic OLE compound document) | rtfobj to extract embedded OLE objects; oleobj to analyze object types; check Equation Editor exploitation (CVE-2017-11882 etc.); file to identify the extracted type | E-rtf-ole | P0 |

## 11. WebAssembly (BC BD BE)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **BC** | The file starts with the \x00asm magic bytes; or JS code contains WebAssembly instantiation logic | wasm2wat to text; inspect the import section to identify host-environment imports; wasm-decompile for pseudocode; check Emscripten glue signatures (__wasm_call_ctors) to determine whether it was compiled from JS | E-wasm-struct | P0 |
| **BD** | Many WASM functions with simple logic, bodies split into tiny functions; or meaningless block/loop nesting | diswasm to assess the function minimization level; JEB Pro / IDA WASM plugin for deep analysis; dynamic execution log tracing | E-wasm-obfuscation | P1 |
| **BE** | The WASM module interacts with the browser through JS imports/exports, with WebSocket, fetch, WebGL calls | Analyze the JS glue code and the WASM module together; browser DevTools to trace data exchange; extract network communication URLs/domains | E-wasm-c2 | P1 |

## 12. Java JAR/Class (BF BG BH BI)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **BF** | Opening the JAR in JD-GUI/jadx shows meaningless short class/method names (a.a.a / _0x prefixes / numeric class names); or heavy while/switch control-flow obfuscation | Identify the obfuscator type (ProGuard / Allatori / ZKM); Java Deobfuscator static deobfuscation; dynamic debugging to trace key logic when heavily obfuscated | E-java-obfuscation | P0 |
| **BG** | Heavy Class.forName(), Method.invoke(), Constructor.newInstance(); or a custom ClassLoader + defineClass() loading classes from byte arrays in memory; benign import table but malicious classes loaded at runtime | javap -c -v to inspect reflection call details; trace Class.forName argument strings; check the source of defineClass() byte arrays; dynamically breakpoint Method.invoke | E-java-reflection | P0 |
| **BH** | The JAR contains .so (Linux/Android) or .dll (Windows); or System.loadLibrary() calls | Extract the native library files; file to identify the format; move to the standalone ELF/PE analysis flow | E-java-native | P1 |
| **BI** | After unzipping the JAR/ZIP there are nested JAR/WAR/EAR files; high-entropy .dat/.bin/.img files under /resources, /assets | Recursively unpack all nested archives; entropy analysis to judge encryption/compression; inspect META-INF/MANIFEST.MF and pom.xml | E-java-nested | P1 |

## 13. AutoIt (BJ BK BL DM)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **BJ** | PE strings contain AutoIt / AU3 / EA05 / EA06 signatures; or the resource section contains AutoIt script resources (note the distinction from AutoHotKey; both share MITRE T1059.010) | autoit-ripper to extract the compiled script; identify the encoding family (EA05 = AutoIt3.00 / EA06 = AutoIt3.26); for EA06 extract the 8-byte decryption key after the header to decrypt the payload; recover the source | E-autoit-extract | P0 |
| **BK** | The extracted script contains heavy StringEncrypt/_StringEncrypt; or Execute dynamic execution + meaningless variable names | myAutToExe static decompilation; identify anti-debugging techniques; analyze the obfuscated control flow | E-autoit-deobf | P1 |
| **BL** | The script contains RegWrite (registry persistence), FileInstall (file drop), InetGet (network download), Run/RunWait | Flag sensitive API call sequences; analyze InetGet URLs; trace FileInstall drop paths | E-autoit-malicious | P0 |
| **DM** | AutoIt acts as a loader performing process hollowing: CallWindowProc/EnumWindows callbacks + shellcode + injection into a legitimate process (regsvcs.exe etc.), dropping a .NET payload (DarkGate / Snake Keylogger / ArechClient2 patterns) | Check the DllCall/DllCallbackRegister call chain against kernel32 injection APIs; extract shellcode data; identify the injected target process; extract the .NET payload for separate analysis | E-autoit-hollowing | P0 |

## 14. HTA / HTML Application (BM BN BO)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **BM** | HTML contains an HTA:APPLICATION tag, window.execScript, or CreateObject calls | Inspect HTA:APPLICATION attributes (Application, WindowState); extract VBS/JS from script tags | E-hta-bypass | P0 |
| **BN** | After being launched by mshta.exe, the HTA pulls a payload remotely via XMLHttpRequest / ActiveXObject and executes it | Extract network request URLs; trace ActiveXObject creation (ADODB.Stream etc.); reconstruct the complete download-and-execute chain | E-hta-download-chain | P0 |
| **BO** | The HTA contains only a single extremely long obfuscated string executed via eval / execScript | Extract and decode the Base64/Hex payload; CyberChef recursive encoding-type detection; recover the payload | E-hta-oneline | P1 |

## 15. WSF / JSE / VBE (BP BQ BR BS)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **BP** | .wsf contains \<job\> + \<script language="..."\> tags mixing JScript/VBScript/Python | Split code blocks by \<script language\>; analyze each with the corresponding language's rules | E-wsf-multi | P0 |
| **BQ** | .jse/.vbe starts with the #@~^ signature, Microsoft Script Encoder encoding | screnc-decoder to decode; without the tool, execute dynamically and dump the decoded script | E-jse-decode | P0 |
| **BR** | WSF with multiple \<script\> blocks + \<package\> references to external resources + \<component\> references to COM components | Build a cross-block call graph; trace function calls between \<script\> blocks; reconstruct the full execution flow | E-wsf-call-chain | P1 |
| **BS** | WSF contains WshShell.SendKeys to bypass UAC, WshShell.Run with window 0 for hiding, WScript.Sleep delays for evasion | Check whether user-simulation actions are used to bypass security prompts; record covert execution parameters | E-wsf-anti-detect | P1 |

## 16. MSI Installers (BT BU BV)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **BT** | The MSI contains a CustomAction table (Binary / Script / DLL custom actions) | msiexec /a or lessmsi to extract the contents; inspect the CustomAction table; extract custom action binaries | E-msi-custom-action | P0 |
| **BU** | The MSI Binary table contains VBScript/JScript custom action scripts | Extract the script binary from the Binary table and decode it to readable script; analyze per VBS/JS rules | E-msi-script | P1 |
| **BV** | The MSI installs silently via /quiet /passive /qn; ALLUSERS=1 privilege escalation | Record the install command-line arguments; analyze Property table permission settings; flag the silent + escalation combination | E-msi-privilege | P1 |

## 17. REG Registry Scripts (BW BX BY)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **BW** | .reg writes to autostart paths such as HKCU\...\Run or HKLM\...\Run | Extract all paths; flag Run path entries as persistence; record full paths and values | E-reg-persistence | P0 |
| **BX** | .reg modifies HKCR\...\shell\open\command (file association) or HKCR\CLSID\{...}\InprocServer32 (DLL injection) | Check whether shell\open\command points to an unusual exe; check the InprocServer32 DLL path | E-reg-hijack | P0 |
| **BY** | .reg modifies HKLM\...\Policies\System (UAC level), EnableLUA, ConsentPromptBehaviorAdmin | Check the default secure configuration before modification; analyze the impact on UAC; flag downgrade behavior | E-reg-uac-bypass | P1 |

## 18. VBScript (BZ CA CB CC DN)

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **BZ** | .vbs/.js parsed by both VBScript and JScript; conditional compilation (@_win32) or cross-language execution | Separate the VBScript/JScript code blocks; parse each syntactically; identify the mixed execution logic | E-vbs-mixed | P1 |
| **CA** | The script contains CreateObject("WScript.Shell") / CreateObject("Shell.Application") / Scripting.FileSystemObject | Flag high-risk COM object calls; trace Run/Exec arguments; trace files created by FSO | E-vbs-com-abuse | P0 |
| **CB** | The script starts with the #@~^ signature, Microsoft Script Encoder encoding (VBS-specific) | screnc-decoder to decode; without the tool, execute dynamically and dump the decoded script | E-vbs-encoded | P0 |
| **CC** | VBA/VBScript contains WScript.Shell.Run + cmd /c + PowerShell, followed by process injection | Trace the CreateObject COM object chain; analyze injection characteristics in the Run arguments; record the full process creation chain | E-vbs-inject-chain | P0 |
| **DN** | VBScript/JScript achieves fileless persistence via the WMI ActiveScriptEventConsumer (no startup folder/registry Run keys) | Check WMI event subscriptions (__EventFilter + __FilterToConsumerBinding + ActiveScriptEventConsumer); extract the bound script content; flag fileless persistence | E-vbs-wmi-persist | P0 |

## 19. Advanced BAT/CMD Obfuscation (CD–CI) → complementary to §1 U–W

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **CD** | setlocal enabledelayedexpansion + !var! + dynamic variable names (!var_%i%!) | Expand statement by statement after enabling delayed expansion; Batch-Dump --expand for automatic expansion | E-bat-delayed-expand | P0 |
| **CE** | Execution via type/more/findstr reading itself or the file's :stream ADS alternate data streams | Check : suffix references (file.bat:payload); dir /r to list ADS; type file:stream to extract | E-bat-ads-hidden | P0 |
| **CF** | Heavy echo writing line by line into .tmp/.cmd temp files that are then call-executed | Extract all echo redirections and reconstruct the temp file content; monitor scripts generated in the temp directory | E-bat-temp-gen | P1 |
| **CG** | for %%i in (...) do set var=%%i accumulating variables; for /f parsing command output line by line | Expand the for loop statement by statement and record each iteration's assignment; serialize the for /f results | E-bat-for-expand | P1 |
| **CH** | The main batch receives arguments via %1 %*, with obfuscated instructions passed by a parent process/downloader | Check the call context and record the passed arguments; decode Base64 arguments; reconstruct the full call chain | E-bat-param-call | P1 |
| **CI** | certutil -decode / powershell -Command / echo \| findstr combinations decoding and executing | Extract Base64/Hex strings and decode; check whether the decoded result is an executable script/PE | E-bat-encoded-exec | P0 |

## 20. Advanced PowerShell Bypasses (CJ–CO, DL) → complementary to §2 X–Z

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **CJ** | AMSI bypasses such as [Ref].Assembly.GetType('...AmsiUtils') / amsiInitFailed / GetTypes() (including hardware-breakpoint bypasses: CPU debug registers, no memory write/VirtualProtect) | Identify the bypass pattern (Patch / registry / environment variable / hardware breakpoint); confirm dynamically that it takes effect; flag the bypass technique type | E-ps-amsi | P0 |
| **CK** | [PSConstraintLanguage] type manipulation, or modifying session state via DefaultRunspace to bypass CLM | Identify the CLM bypass pattern; flag bypass-clm; analyze the execution context after the bypass | E-ps-clm-bypass | P0 |
| **CL** | [ScriptBlock]::Create / $ExecutionContext.InvokeCommand constructors; or overriding ScriptBlock logging settings | Check whether the script disables logging; dynamically verify whether logging is bypassed | E-ps-sb-log-bypass | P1 |
| **CM** | IEX (New-Object Net.WebClient).DownloadString(...) or [Reflection.Assembly]::Load(FromBase64...) fileless execution | Extract download URLs and check domain/IP reputation; PS logs to capture in-memory loading code; isolated network emulation to extract the payload | E-ps-reflect-load | P0 |
| **CN** | Three or more nested encoding layers: outer Base64 → Gzip → XOR → plaintext (beyond §2 X's two-layer scope) | Recursively decode until plaintext or no further progress; record the intermediate state of each layer; PowerDecode automation; put each layer's result into evidence | E-ps-multi-decode | P0 |
| **CO** | Set-Alias mapping IEX to single-character aliases; Get-ChildItem variable: dynamically retrieving variable values | Expand all alias mappings back to the original command names; AST analysis to restore variables | E-ps-alias-decode | P1 |
| **DL** | The script patches ntdll.dll EtwEventWrite (stomping) to silence telemetry; often combined with AMSI bypasses | Check for EtwEventWrite address resolution + memory patching (ret 0xC3); check together with the CJ AMSI bypass; flag the dual-bypass combination | E-ps-etw-bypass | P0 |

## 21. Advanced JavaScript Obfuscation (CP CQ DE DF) → complementary to §4 AD–AF

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **CP** | JS uses Proxy objects to intercept property access + Reflect API dynamic method invocation to defeat static analysis | Identify Proxy get/set/apply trap functions; trace the actual Reflect.get targets; flag dynamic interception behavior | E-js-proxy | P1 |
| **CQ** | JS contains _0x... hex string arrays + while(!![]) infinite loops + for+switch control flow (obfuscator.io signatures) | Identify obfuscator.io signatures (string array + infinite loop); de4js / jsnice automatic deobfuscation; put the restored code into evidence | E-js-obfuscator | P0 |
| **DE** | The JS body is a large bytecode array + VM interpreter loop (multiple while/switch), entry points at eval/Function constructors; business logic completely unreadable (deepening of §4 AD) | Identify the VM entry function and trace the opcode→handler mapping; browser dynamic execution hooking eval output; JSimplifier AST reconstruction; record the opcode mapping table | E-jsvmp-deep | P0 |
| **DF** | JS contains eval dynamically generating new code and executing it immediately, document.write rewriting the page, or Function constructors dynamically building function bodies | Hook eval and the Function constructor to record generated code; browser dynamic execution to capture self-modified content | E-js-selfmod | P1 |

## 22. Xposed/LSPosed Module Analysis (CR–CX) → apk-reverse

> Analyzing the Xposed/LSPosed **module itself** as a reverse engineering target (not tool usage scenarios).

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **CR** | AndroidManifest.xml has no android:name entry Activity; meta-data sets xposedmodule=true | Check assets/xposed_init to determine the entry class; search for IXposedHookLoadPackage/ZygoteInit/CmdInit interface implementations | E-xp-entry | P0 |
| **CS** | Code contains XposedHelpers.findAndHookMethod / XposedBridge.hookMethod / findClass | Extract findAndHookMethod's first argument (target class) + second argument (target method); build the target application list | E-xp-hook-targets | P0 |
| **CT** | The module contains DexClassLoader/PathClassLoader dynamic loading; or Runtime.exec / ProcessBuilder command execution | Trace DexClassLoader constructor arguments; extract dynamically loaded DEX for separate analysis; check exec command arguments | E-xp-dynamic-load | P0 |
| **CU** | Hook targets involve sensitive APIs such as payment/biometrics/SMS/contacts/location/crypto keys | Classify hook target classes/methods by sensitivity; flag payment/biometric/SMS-contacts classes; summarize the threat level | E-xp-sensitive-hooks | P0 |
| **CV** | Code contains XposedBridge detection evasion / Zygote injection trace cleanup / custom network communication | Check stacktrace modification / XposedBridge class reference cleanup; check independent network requests (OkHttp/Socket); identify C2 targets | E-xp-anti-detection | P1 |
| **CW** | Code contains dynamic Resources replacement / View drawing interception / AccessibilityService declarations | Check AssetManager replacement / Resources.updateConfiguration; check AccessibilityService configuration; identify UI hijacking | E-xp-ui-hijack | P1 |
| **CX** | AndroidManifest.xml declares lsposed xposedscope meta-data; or code contains package-name allowlist checks | Parse the xposedscope target application scope; check dynamic allowlist bypass (reflective scope modification); identify global Hook overreach | E-xp-scope-bypass | P1 |

## 23. Magisk Module Deep Analysis (CY–DC, DG–DI) → complementary to §7 AR–AT

> §7 focuses on wiper/destructive behavior. This section covers non-destructive but suspicious module behavior: install script analysis, file dropping, Zygisk injection, anti-detection, persistence, privilege escalation, cross-infection.

| ID | Trigger | Action (summary) | Evidence | Priority |
|----|------|--------------|----------|------|
| **DG** | The Magisk module ZIP root contains config.sh / install.sh; META-INF/com/google/android/update-binary is a non-standard installer | Extract on_install/print_modname/set_permissions functions from config.sh/install.sh; check whether update-binary contains extra payloads; flag pm install / dd block device / mount -o remount,rw operations | E-mg-install-script | P0 |
| **DH** | The ZIP contains system/ / vendor/ / data/ directory structures; or boot scripts such as post-fs-data.sh / service.sh | Extract dropped file paths to identify whether an APK is dropped to /system/priv-app/; inspect service.sh + post-fs-data.sh for boot autostart/background keepalive/C2 communication; flag all system partition writes | E-mg-file-drop | P0 |
| **CY** | The module contains a zygisk/ directory (arm64-v8a.so etc. native libraries); or config.sh declares IS_ZYGISK=true | Extract the zygisk/ native libraries and analyze ZygiskModule callbacks (onLoad / preAppSpecialize / postAppSpecialize); check JNI hooks | E-mg-zygisk | P0 |
| **DI** | Module scripts write to /data/adb/service.d/ or /data/adb/post-fs-data.d/; or modify crontab/init.rc (deepening of §7 AT) | Extract the content of scripts written to service.d + post-fs-data.d; check logic that auto-infects other modules on uninstall (post-uninstall.sh / module directory monitoring); check magisk --remove-modules trigger protection | E-mg-persistence | P0 |
| **CZ** | Module scripts contain resetprop system property changes / magiskhide / DenyList; or integrate Shamiko (hides Zygisk itself) / TrickyStore (tampered certificate chain) / PlayIntegrityFork (forged Play Integrity API) | Extract all resetprop calls and identify modified properties (ro.debuggable / ro.build.tags etc.); check DenyList self-hiding; identify Shamiko/TrickyStore/PlayIntegrityFork module-level anti-detection | E-mg-anti-detect | P0 |
| **DA** | Module scripts contain setenforce 0 / mount -o rw,remount /system / chmod 777 on sensitive directories | Check SELinux operations (setenforce/chcon/restorecon); check system partition mounting + dm-verity disabling; flag high-risk privilege escalation | E-mg-privilege | P0 |
| **DB** | Dropped APKs/scripts contain curl/wget/HTTP clients; or the dropped APK requests INTERNET + READ_CONTACTS/SMS and other sensitive permissions | Extract network request target URLs/IPs; analyze the dropped APK's permission declarations; identify data exfiltration logic | E-mg-c2 | P0 |
| **DC** | Scripts walk /data/adb/modules/, modify other modules' files, or write copies of themselves into other modules | Check module.prop for injected malicious instructions; check other modules' service.sh for appended malicious code; identify "parasitic" logic | E-mg-cross-infect | P0 |

---

## 24. Constraints (global)

1. **Not a parallel master flow**: phase gates still follow re-agent-workflow / each skill.  
2. **Evidence is mandatory**: including failures, partial recovery, and quality= labels.  
3. **Deduplicated with A–T**: PE anti-debug is not repeated; AM→R; AJ adds the DLL perspective without overturning the TLS rocket.  
4. **Missing tools**: record n/a + manual equivalent; do not pretend a commercial suite was used.  
5. **Authorization**: destructive/injection/driver-vulnerability classes are described only as defensive analysis and forensics.
6. **Extended rules deduplicated**: ELF → elf-analysis.md; Mach-O → platforms.md; Python → languages.md. This table does not repeat rules for those formats.

## 25. P0 Minimum Checklist (when a type matches)

```text
□ bat/cmd → U (+ V/W when needed; advanced CD–CI)
□ ps1 → X (+ Z; advanced CJ–CO + DL ETW)
□ vba/xlm → AA + DD + DJ (+ AB/AC)
□ office ooxml/rtf → BA + DK (+ BB if DDE is suspected)
□ heavily obfuscated js → AD or AE (+ AF; advanced CP/CQ/DE/DF)
□ sys → AG + AH (+ AI if BYOVD is suspected)
□ dll → AJ + AK/AL; Delay-Load goes to R
□ apk destruction/hiding → AR/AS or AU (+ AT/AV)
□ pdf → AW + AX (+ AY/AZ)
□ wasm → BC (+ BD/BE)
□ jar/class → BF + BG (+ BH/BI)
□ autoit → BJ + BL + DM (+ BK)
□ hta → BM + BN (+ BO)
□ wsf/jse/vbe → BP + BQ (+ BR/BS)
□ msi → BT (+ BU/BV)
□ reg → BW + BX (+ BY)
□ vbs → CA + CB + CC + DN (+ BZ)
□ xposed module → CR + CS + CT + CU (+ CV–CX)
□ magisk deep → DG + DH + CY + DI + CZ + DA (+ DB/DC)
```
