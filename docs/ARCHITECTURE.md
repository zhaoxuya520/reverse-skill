# System Architecture

## Full Behavior-Chain Flowchart

```mermaid
flowchart TD
    Start([User submits a security/RE task]) --> Detect{Trigger keyword match?}
    Detect -->|Yes| ReadRouting[Read SKILL.md + routing.md]
    Detect -->|No| Normal([Normal conversation])

    ReadRouting --> RouteMatch{Routing matrix match?}
    RouteMatch -->|No hit| ProposeNew[Propose new skill<br/>per CONTRIBUTING.md]
    RouteMatch -->|Hit| CheckJournal[Check field-journal<br/>for prior experience of this kind]

    CheckJournal --> CheckTools[Read tool-index.md<br/>confirm tool status]
    CheckTools --> ToolOK{Tool available?}

    ToolOK -->|Missing| Bootstrap[Invoke bootstrap-reverse.ps1<br/>auto-install]
    ToolOK -->|Available| Execute[Enter skill workflow]

    Bootstrap --> BootOK{Install succeeded?}
    BootOK -->|Yes| Execute
    BootOK -->|No| Guide[Emit structured guidance<br/>await manual handling]
    Guide --> UserConfirm([User confirms installed])
    UserConfirm --> Execute

    Execute --> TaskDone{Task complete?}
    TaskDone -->|No| Execute
    TaskDone -->|Yes| ReviewCase[Invoke case-review<br/>validate evidence graph]
    ReviewCase --> GenReport[Invoke docs-generator<br/>generate report + diagrams]

    GenReport --> WriteJournal[Write back to field-journal<br/>accumulate experience]
    WriteJournal --> UpdateIndex[Update index/routing/manifest]
    UpdateIndex --> Output([Emit final result])
```

## Skills Module Relationship Diagram

```mermaid
flowchart LR
    subgraph Routing layer
        SKILL[SKILL.md<br/>master entry]
        Routing[routing.md<br/>routing matrix]
    end

    subgraph Reverse analysis
        APK[apk-reverse<br/>APK reverse]
        IDA[ida-reverse<br/>IDA Pro]
        R2[radare2<br/>CLI analysis]
        RE[reverse-engineering<br/>general methodology]
        BinDiff[binary-diff<br/>symbol migration]
        PatchDiff[patch-diff-exploit<br/>N-day weaponization]
    end

    subgraph Exploitation
        Pwn[pwn-chain<br/>RE→exploit]
        Firmware[firmware-pentest<br/>full firmware chain]
    end

    subgraph Penetration["Penetration testing"]
        Pentest[pentest-tools<br/>toolchain + loop framework]
        SrcHunter[src-hunter<br/>19 playbooks]
        EDR[edr-bypass-re<br/>EDR bypass]
    end

    subgraph Web/browser
        JS[js-reverse<br/>JS signature reverse]
        Browser[browser-automation<br/>Playwright+OpenReverse]
    end

    subgraph Infrastructure
        Bootstrap[bootstrap-reverse.ps1<br/>on-demand bootstrap]
        Discovery[ToolDiscovery.ps1<br/>tool discovery]
        ToolIndex[tool-index<br/>status index]
    end

    subgraph Output layer
        Docs[docs-generator<br/>report generation]
        Diagram[diagram-generator<br/>diagram generation]
        Review[case-review<br/>Evidence graph audit]
        Journal[field-journal<br/>auto-evolution]
    end

    subgraph External
        CTF[CTF-Sandbox-Orchestrator<br/>40+ sub-skills]
    end

    SKILL --> Routing
    Routing --> APK & IDA & R2 & RE & BinDiff & PatchDiff
    Routing --> Pentest & JS & Browser & Pwn & Firmware & EDR
    Routing --> CTF

    Pentest --> SrcHunter
    APK -->|.so split| IDA
    APK -->|.so split| R2
    PatchDiff -->|write PoC| Pwn
    Firmware -->|find crash| Pwn
    Pwn -->|integrate| Pentest
    EDR -->|delivery phase| Pentest
    JS -->|browser operation| Browser

    Bootstrap --> Discovery --> ToolIndex

    APK & IDA & R2 & Pentest & JS -->|task complete| Review
    Review --> Docs
    Docs --> Diagram
    Docs --> Journal
```

## Bootstrap Flow

```mermaid
flowchart TD
    Need[Missing tool detected] --> ReadManifest[Read bootstrap-manifest.json]
    ReadManifest --> Kind{Install type?}

    Kind -->|github-release-zip| GH[Download ZIP from GitHub Release<br/>and extract]
    Kind -->|pip-package| Pip[pip install]
    Kind -->|npm-mcp| NPM[npx start + register MCP]
    Kind -->|npm-global| Global[npm install -g<br/>+ postInstall]
    Kind -->|winget-package| Winget[winget install]
    Kind -->|local-http-mcp| HTTP[Register URL + start service]

    GH & Pip & NPM & Global & Winget & HTTP --> Verify{Verified usable?}
    Verify -->|Yes| AddPath[Add to PATH<br/>refresh tool-index]
    Verify -->|No| Manual[Emit manual install guidance]

    AddPath --> Continue([Continue the task])
    Manual --> Wait([Await user confirmation])
```

## Penetration Testing Loop

```mermaid
flowchart TD
    Init[Initialize: determine target/scope/tools] --> Loop

    subgraph Loop[Core loop]
        Align[1. Realign on the objective] --> Review[2. Review known findings]
        Review --> Decide[3. Decide the next action]
        Decide --> Risk{4. Risk gate}
        Risk -->|low/medium/high| Exec[5. Execute the action]
        Risk -->|critical| Ask[Request user approval]
        Ask -->|approved| Exec
        Exec --> Record[6. Record the result]
        Record --> Check{7. Self-check}
        Check -->|continue| Align
        Check -->|done| Done
    end

    Done[8. Completion check] --> Report([Generate final report])
```

## Auto-Evolution Mechanism

```mermaid
flowchart LR
    Task([Task complete]) --> WriteLog[Write to field-journal<br/>pitfalls + solutions + code]
    WriteLog --> UpdateIdx[Update _index.md<br/>classify by scenario]
    UpdateIdx --> CheckUpdate{System update needed?}

    CheckUpdate -->|routing gap| FixRoute[Update routing.md]
    CheckUpdate -->|tool change| FixTool[Refresh tool-index]
    CheckUpdate -->|new tool| FixManifest[Update bootstrap-manifest]
    CheckUpdate -->|no update| Done([Done])

    FixRoute & FixTool & FixManifest --> Done

    NewTask([Next task of the same kind]) --> ReadIdx[Read _index.md]
    ReadIdx --> Reuse[Reuse existing experience<br/>avoid repeating pitfalls]
```

## Multi-Platform Support Architecture

```mermaid
flowchart TD
    subgraph Shared["Shared layer (platform-agnostic)"]
        Skills[skills/<br/>SKILL.md + routing.md + references]
        CTF[CTF-Sandbox-Orchestrator/<br/>40+ sub-skills]
        Journal[field-journal/<br/>experience accumulation]
        Docs[docs-generator + diagram-generator]
    end

    subgraph Windows["Windows platform layer"]
        WinScripts[skills/scripts/*.ps1<br/>PowerShell scripts]
        WinManifest[bootstrap-manifest.json<br/>winget + GitHub ZIP]
        WinRules[RULES.md<br/>Windows rules]
    end

    subgraph Kali["Kali Linux platform layer"]
        KaliScripts[kali/scripts/*.sh<br/>Bash scripts]
        KaliManifest[kali/scripts/bootstrap-manifest.json<br/>apt + pip + GitHub tar]
        KaliRules[kali/RULES-kali.md<br/>Kali rules]
    end

    Skills --> WinScripts & KaliScripts
    CTF --> WinScripts & KaliScripts
    Journal --> WinScripts & KaliScripts

    WinScripts --> WinManifest
    KaliScripts --> KaliManifest

    WinRules --> Skills
    KaliRules --> Skills
```

### Platform Selection Logic

| Environment | Rule file used | Scripts used | Package management |
|------|--------------|-----------|--------|
| Windows | `RULES.md` | `skills/scripts/*.ps1` | winget / GitHub Release ZIP |
| Kali Linux | `kali/RULES-kali.md` | `kali/scripts/*.sh` | apt / pip / npm / GitHub tar.gz |

### Kali Edition Characteristics

- **Large tool set preinstalled**: nmap, sqlmap, hashcat, hydra, metasploit, radare2, binwalk, burpsuite and others need no bootstrap
- **Unified apt management**: no winget, no manual ZIP extraction
- **Native bash**: simpler scripts, no PowerShell dependency
- **Path conventions**: `/usr/bin/`, `/opt/`, `~/tools/`, no drive letters or spaces to worry about

## File Read Sequence Diagram

```mermaid
sequenceDiagram
    participant U as User
    participant AI as AI client
    participant R as RULES.md / RULES-kali.md
    participant SK as SKILL.md
    participant RT as routing.md
    participant TI as tool-index.md
    participant FJ as field-journal
    participant SUB as sub-skill
    participant BS as bootstrap
    participant DOC as docs-generator

    U->>AI: Submit a security task
    AI->>R: Read routing rules
    AI->>SK: Read master entry
    AI->>RT: Route match
    AI->>FJ: Look up similar experience
    AI->>TI: Confirm tool status
    alt tool missing
        AI->>BS: Auto-install (.ps1 or .sh)
        BS-->>AI: Result
    end
    AI->>SUB: Enter workflow
    AI-->>U: Task result
    AI->>DOC: Generate report
    AI->>FJ: Write back experience
    AI-->>U: Done
```
