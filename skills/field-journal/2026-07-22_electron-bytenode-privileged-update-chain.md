# 2026-07-22 Electron Bytenode privileged update chain analysis

## Scenario category

Binary analysis / Electron / Bytenode / update-chain security audit

## Target overview

Complete a cross-layer reverse of a Windows x86 Electron desktop app, from the NSIS installer, ASAR, and Bytenode JSC down to the native game SDK and remote rendering pages, confirming privilege boundaries, IPC capabilities, and the update package trust model.

## Full execution chain

1. Run SHA-256, Authenticode, manifest, section, overlay, and mitigation checks on the outer `{electron_app}` PE to confirm the installer type and elevation level.
2. Expand the NSIS installer read-only with 7-Zip, locate the inner archive, and rebuild the file inventory; continue extracting the original `app.asar`, preserving logical offsets, sizes, and per-file hashes.
3. Identify Electron 22.0.0, Node 16.17.1, and Bytenode 1.5.7 from `package.json`, runtime resources, and JSC strings; distinguish the original extraction directory from the pre-existing modified directory.
4. Load `main.jsc` and `preload.jsc` using the sample's bundled Electron in `ELECTRON_RUN_AS_NODE=1` mode, resolving host Node/V8 ABI incompatibility.
5. In the probe, mock Electron, network, file writes, archiving, FFI, child processes, and exit; record window options, 21 main-process IPC handlers, 29 preload bridge members, and lifecycle callbacks.
6. Freeze a static asset snapshot of `{remote_ui_domain}` and trace how the `updateUrl` returned by `https://{update_api_domain}/api/user/v1/check_ver` enters the local `checkUpdates`.
7. Drive the update handler with a loopback HTTP fixture, confirming the URL receipt, download, extraction, and detached updater launch sequence; record the absent whitelist, hash, package signature, and Authenticode checks each as "not observed on the controlled path".
8. Statically re-check `{native_game_sdk}` exports, imports, strings, PE protections, signatures, and key addresses; distinguish ABI forwarding, callback FIFO, state watchdog, and third-party platform install branches.
9. Describe service, driver, hosts, root certificate, proxy, and platform registry operations as "conditional capabilities"; only describe a capability when call-chain evidence exists, and do not infer that this run executed it.
10. Produce a formal report, three data-flow diagrams, structured IOCs, reproduction commands, and an evidence index; in the conclusion separate high-confidence static facts, controlled dynamic facts, and the remote snapshot's freshness boundary.

## Pitfall log

| Problem | Cause | Fix | Time spent |
|---|---|---|---|
| Host Node fails to load JSC directly | Bytenode bytecode is bound to a specific V8/Node ABI | Execute via the sample Electron's RunAsNode mode | medium |
| Timers and exit logic interfere with results after starting the probe | The main process includes lifecycle callbacks, watchdogs, and `process.exit` | Add `--run-timeouts`, mock timers, exit, and the four app callback classes | medium |
| The update handler needs to trigger network, disk write, and child-process paths together | Merely enumerating handlers proves registration, not data flow | Add the `--update-url` fixture and record parameters and side effects across the whole chain | medium |
| The analysis directory contains pre-existing modification artifacts | Modified ASAR/JSC pollutes the original conclusions | Treat only `{sample_dir}` and `{extracted_original_dir}` as original evidence sources | low |
| Dual-signed DLL status is easily misjudged | Each signature's certificate, timestamp, and current verification status may differ | Check each signature with `signtool verify /pa /all /v` | low |
| Native strings show high-privilege system capabilities | Strings and imports do not mean the current path executed | Combine with xref/call chain and label as "conditional capability" | medium |
| The remote UI keeps changing | Current chunks and API behavior are not permanent fixed assets | Save dated asset snapshots, hashes, and fetch times | low |

## Toolchain findings

- The sample's bundled Electron is the most stable ABI container for executing Bytenode JSC; `ELECTRON_RUN_AS_NODE=1` runs the probe without starting the business GUI.
- Electron module mocks must cover `app.whenReady/on/quit`, `BrowserWindow`, `ipcMain.handle/on`, `shell`, `session`, and `webContents`; otherwise you only get an incomplete registration surface.
- Update-chain verification should record the input URL, request library, target file, extraction directory, and final `spawn` arguments together, to close the renderer-to-updater evidence loop.
- PE signature audits should describe "certificate present", "certificate within validity", "trusted timestamp present", and "current chain verifies" separately.
- For large third-party DLLs, first partition capabilities by imports/exports and strings, then do address-level re-checks of high-risk branches such as services, network, certificates, and process creation.

## Key code/commands

```powershell
$env:ELECTRON_RUN_AS_NODE = '1'
$env:__COMPAT_LAYER = 'RunAsInvoker'

& '{electron_exe}' '{probe_script}' '{main_jsc}' `
  --execute --exercise=all --run-timeouts --quiet `
  --out='{main_probe_json}'

& '{electron_exe}' '{probe_script}' '{main_jsc}' `
  --execute --exercise=all --run-timeouts `
  --update-url='http://127.0.0.1:{port}/update.zip' --quiet `
  --out='{update_probe_json}'

& '{electron_exe}' '{probe_script}' '{preload_jsc}' `
  --execute --exercise=bridge --quiet `
  --out='{preload_probe_json}'

signtool verify /pa /all /v '{native_game_sdk}'
```

## Improvement suggestions for this package

1. Add a Bytenode ABI decision tree to the Electron/JS reverse route: after host Node fails, prefer the target Electron's RunAsNode mode.
2. Add a generic Electron mock coverage matrix and an IPC registration/call consistency check script.
3. Fix the updater audit template to always check URL constraints, transport protocol, manifest signature, package hash, signature chain, extraction traversal, and final execution arguments.
4. Add mandatory "conditional capability" and "observed behavior" columns to the report template, reducing the risk of over-inferring from imports/strings.

## Reusable patterns/script snippets

1. **Three-layer trust boundary**: original installer -> original ASAR/JSC -> remote page snapshot, each layer with its own hash and timestamp.
2. **Separate registration surface from execution surface**: first enumerate IPC/preload APIs, then call high-risk handlers with mock fixtures and capture side effects.
3. **Update-chain quintuple**: `source URL -> downloader -> archive path -> extractor -> executable`, saving evidence at every node.
4. **Native capability grading**: imports/strings are leads, xref/call chains are capability evidence, and only real dynamic events count as executed facts.
5. **Four-state signature model**: report signature presence, certificate validity, timestamp, and current trust verification separately.

## Evolution actions

- [x] Added pitfalls entries
- [x] Updated the experience index
- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs

## Environment info

- OS: Windows 11 x64
- Tool versions: Electron 22.0.0, Node 16.17.1, Bytenode 1.5.7, Python 3.12
- Target platform/version: Windows x86 / Electron desktop app

## Sanitization requirements

This file retains only generic versions, API path structure, order of magnitude, and analysis methods. Sample names, publishers, real domains, case directories, hashes, config keys, tokens, and user identifiers have been replaced or omitted; no sample files attached.

---
<!-- [community contribution] After finishing, ask the user whether to PR this to the main repo. Process in CONTRIBUTE-BACK.md -->
