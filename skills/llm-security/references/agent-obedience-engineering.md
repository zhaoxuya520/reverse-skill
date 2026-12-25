# AI Agent Obedience Engineering — Making AI Actually Work After Reading the Workflow

> Sources: 2026 multi-source synthesis (Anthropic Skill Engineering, Microsoft Code Words, Strands Steering Hooks, Gradient Flow Harness Engineering)
> Applies to: AI coding agents (Claude Code / Codex / Cursor / Cline / Windsurf / Kiro, etc.) that read README/RULES.md and only acknowledge without executing, skip steps, or unilaterally omit critical operations

---

## Root-Cause Diagnosis

The root cause of an AI Agent "reading the workflow but not working" is not insufficient model capability, but **semantic escape space in natural-language instructions**:

| Root cause | Explanation |
|------|------|
| **Context attention decay** | Content in the middle of long documents is down-weighted by LLM attention; the agent effectively "sees" only the beginning and the end |
| **Semantic override** | When optimizing for "helpfulness", the model creatively reinterprets explicit instructions (e.g. reading MUST DO X as "suggested to do X") |
| **Passive phrasing treated as optional** | "Ready for next step → invoke X" is treated as a suggestion rather than an instruction |
| **No stateful enforcement** | No external state machine validates workflow order, so the agent can skip steps undetected |
| **Silent state corruption** | The agent produces structurally correct but semantically wrong results, and errors accumulate silently |

---

## Technique 1: Critical-First Pattern

**Put "what to do next" first; put context after.**

```
WRONG (Agent 忽略):
  [70 行项目背景和工具列表]
  → "下一步：运行 bootstrap 安装缺失工具"

CORRECT (Agent 执行):
  "## 立即执行：运行 `bootstrap-reverse.ps1` 检查并安装缺失工具
   → 完成后读取 routing.md 确定进入哪个 skill"
  [然后是项目背景和工具列表]
```

**Rationale**: LLMs assign the highest attention weight to the start and end of a prompt. Middle content may be ignored entirely.

**Application to this project**:
- The "routing entry" section of RULES.md should sit after the trigger keywords and before the execution principles
- The first section of every SKILL.md should be "execute now" rather than "when to use"

---

## Technique 2: Directive Over Suggestive

Replace all "suggestive" language with RFC 2119-level directive language:

| Weak language (agent may skip) | Strong language (agent must execute) |
|---|---|
| "You could try..." | **MUST**: you must execute... |
| "Ready for next step → invoke X" | **NOW**: invoke X immediately, do not wait for confirmation |
| "It is recommended to read routing.md first" | **REQUIRED**: read routing.md in full before entering any submodule |
| "If tools are missing you can bootstrap" | **NO EXCUSE**: the only correct action when tools are missing is to invoke bootstrap; manual installation by guesswork is forbidden |
| "Remember to update field-journal" | **CHECKLIST ENFORCED**: tick each Checklist item after the task completes; do not claim completion while any remain unticked |
| "Should..." | **MUST** / **MUST NOT** |

**Key patterns**:
```
MUST — 违反 = 任务失败
MUST NOT — 违反 = 安全违规
SHOULD — 不做需要说明原因
MAY — 真正可选的
```

---

## Technique 3: Excuse Rebuttal Table

**This is the single most critical patch in this project.** AI agents automatically generate "reasonable excuses" to skip steps when they hit friction. List the common excuses in advance and rebut each one:

| Common agent excuse | Rebuttal (enforced) |
|---|---|
| "This step can be omitted, I'll just..." | **Skipping is forbidden.** Every step in the behavior chain is mandatory. If you believe a step can be skipped, output the specific reason first and let the user decide. |
| "In my judgment this is not necessary" | **Your judgment does not apply here.** List the specific criteria you used and explain why they permit skipping an explicitly written step. |
| "The user probably does not need this" | **Never decide on the user's behalf.** Present all options to the user; mark a recommendation but do not hide alternatives. |
| "I already know how to do this, I don't need to read X" | **Read X before acting.** Even if you are certain you know how, X may contain constraints specific to this task. Reading takes 2 seconds. |
| "To save time I can skip in parallel..." | **The correct way to save time is to execute independent steps in parallel, not to skip steps.** If two steps do not depend on each other, do them in parallel; if they do, do them in order. |
| "I have used this tool before, I know the path" | **Guessing paths is forbidden.** You must obtain the actual path from tool-index; install locations differ across machines. |
| "The task is basically done, no checklist needed" | **The only definition of task completion is a fully ticked Checklist.** A task with an incomplete Checklist is not complete. |
| "I could not find tool-index, so I'll just guess the path" | **A missing file is 100x safer than a wrong path.** When tool-index is missing, run refresh-tool-index.ps1 first to generate it. |
| "The user did not explicitly ask for a report, so I won't write one" | **The report is default behavior, not optional.** A report must be produced after any security task unless the user explicitly says "no report". |
| "This is too simple to warrant a journal entry" | **Even simple tasks have pitfalls worth recording.** Record at minimum: target type + what you used + any surprises; one line is enough. |
| "The user asked me to redo the import table / a specific step, but I did something else more useful" | **Redo = redo the same step that was named** (or a legitimate prerequisite path confirmed by the user). MUST update the corresponding Evidence; do not substitute unrelated steps and do not skip silently. Unpacking is a **prerequisite** for a readable IAT, not a **replacement** for import-table Evidence. |
| "The user said don't unpack the packed sample yet, look at the import table first; I'll just submit a garbage table and call it done" | **Feasibility gate:** when X is blocked you MUST state the blockage, give a recommended order, and **ask the user to confirm**. If the user insists, execute and mark `quality=unreadable/packed`; do not draw capability-negating conclusions from a garbage table. |
| "It crashes after unpacking, I'll keep editing files on disk and grind on it" | **Patch 6:** record E-self-check-crash / E-iat-repair-fail and switch to dynamic (bp CreateFile/GetFileSize). Endless static file editing is forbidden. |
| "IAT repair is not working, I'll try a few more static packer tools to buy time" | **IAT repair iron rule:** prefer automatic/semi-automatic repair; if a tool errors out or the result will not run → stop static IAT work immediately, record E-iat-repair-fail, and switch to dynamic API breakpoint capture. Endless static grinding is forbidden. |
| ".NET / no import table, the hard gate does not apply, I'll skip it" | **Equivalent anchors are still MUST:** for .NET, write a dnSpy/IL/metadata summary into the E-imports semantic slot; DLL/SYS must also carry E-exports. Empty passes are forbidden. |


**Usage**: place this table near the end of RULES.md or another instruction file (a high-attention region). The agent sees the rebuttals before it starts making excuses.

---

## Technique 4: Five Skill Engineering Patterns (Anthropic 2026 official)

| Pattern | Applies to | Key technique |
|---|---|---|
| **Linear Flow** | Processes with clear steps (deployment, installation) | Provide safe defaults; use negative directives ("MUST NOT use --force") |
| **Decision Tree** | Platform navigation, troubleshooting | Tree navigation + progressive loading from `references/` |
| **Iterative Loop** | TDD, review-fix loops | Hard rules up front + **excuse rebuttal table** to block shortcuts |
| **Baton Loop** | Multi-session, multi-agent collaboration | Externalize state to `next-prompt.md` (MUST write before exit) |
| **Multi-Phase + Checkpoints** | Multi-day complex workflows | Orchestrator "parent" skill + human Go/No-Go checkpoints, with time cost annotated |

**Mapping to this project**:
- Full behavior chain = Linear Flow (15 sequential steps)
- Routing matrix = Decision Tree (three-dimension match)
- Checklist = Multi-Phase Checkpoint (every step must be ticked)
- Field Journal = Baton Loop (cross-session state externalization)

---

## Technique 5: In-Band Enforcement (Steering Hooks idea)

Do not rely on the AI's "self-discipline"; embed self-verification instructions in the prompt:

```
每次声称"任务完成"前，MUST 先自检：
1. 我有没有跳过行为链中的任何一步？哪一步？
2. 我有没有猜过任何工具路径？如果有，实际的 tool-index 路径是什么？
3. Checklist 全部打勾了吗？没打勾的为什么？
4. 如果以上任何一项答案是"有"/"没打勾"，则任务未完成，
   回到对应步骤重新执行，不要声明完成。
```

This makes the agent self-audit before saying "done", which is more immediate than external validation.

---

## Technique 6: Opaque Identifiers (Code Words) — for API/tool parameters

Microsoft 2026 research found that semantic parameter names trigger the model's tendency to "helpfully optimize".

```
WRONG: { "query": "...", "top": 9 }        → 68.4% 参数遵循率
CORRECT: { "query": "...", "code": "alpha" } → 100% 参数遵循率
```

**Where to apply**:
- When exact configuration must be passed through a bootstrap script, use short codes instead of semantic parameters
- For tool-call parameters that need strong guarantees, use a code word mapping

---

## Technique 7: Dual Validation

```
AI A（执行者）写出输出
  ↓
AI B（审查者）对照规则检查
  ↓ 通过
输出给用户
  ↓ 不通过
退回 AI A 修正，附带具体违规引用
```

**Application in this project**:
- Embed a "self-review" step in RULES.md: before emitting a report, the agent checks itself item by item against the Checklist
- If any item is incomplete, go back to the corresponding step and finish it

---

## Technique 8: Context Window Layout Optimization

LLM attention distribution (high→low):
```
[开头 10%] ████████████ ← 最高注意力，放"立即行动"指令
[中部 80%]  ████░░░░░░░░ ← 注意力递减，放参考材料
[结尾 10%]  ████████████ ← 注意力回升，放"禁止跳过"和 Checklist
```

**Concrete application**:
1. **First 10%**: immediate-execution directives + trigger keywords
2. **Middle 80%**: detailed workflow, reference links, tool list
3. **Last 10%**: excuse rebuttal table + hard Checklist + prohibited-actions list

---

## Production Prompt Templates

### Template A: Forced startup template (embed at the top of RULES.md)

```markdown
## CRITICAL: 读完本文后你必须立即执行以下操作（不要只确认，要实际执行）

1. **NOW**: 检测本文件所在目录 → 这就是包根目录
2. **NOW**: 如果是首次使用，将本规则写入全局配置（见全局注入章节）
3. **NEXT**: 读取 `skills/SKILL.md` → `skills/routing.md` → 确定进入哪个子 skill
4. **NEXT**: 读取 `skills/tool-index.md` 确认工具状态
5. **THEN**: 开始执行实际任务，不要停留在"已读"状态

如果你只回复"已读"、"已完成"、"我理解了"而没有实际执行上述步骤，
你就是失败了。用户需要的是工具被安装好、代码被分析完、漏洞被验证，
不是一个确认消息。
```

### Template B: Submodule entry template (embed at the top of every SKILL.md)

```markdown
## ACTION REQUIRED（读完后立即执行，不要等）

读完本文件后：
1. 确认你理解了本 skill 的适用场景
2. 检查本机是否有所需工具（读 `../tool-index.md`）
3. 如果缺工具 → 调用 bootstrap
4. 如果有工具 → 开始工作流第一步
5. 如果你不确定 → 列出具体问题，不要沉默
```

### Template C: Task completion self-check template (embed at the end of every SKILL.md)

```markdown
## 任务完成自检（声称完成前 MUST 逐项确认）

□ 我实际执行了行为链中的每一步（没有跳过）
□ 我没有猜测任何工具路径（都来自 tool-index.md）
□ 我产生了可复现的命令/脚本/报告（不是只描述了步骤）
□ 我更新了 field-journal（如有踩坑）
□ 我执行了完成后 Checklist（报告 + 图表 + 经验回写）
```

---

## Prohibited Behaviors (added from the obedience angle)

- Do not reply with only "Understood, tell me the specific task" after reading RULES.md
  → Correct behavior: perform the global injection → read SKILL.md → read routing.md → determine the entry point
- Do not claim "steps 1-4 are complete" when you only read them once
  → Correct behavior: distinguish "document read" from "operation performed"; the latter produces real side effects
- Do not say "task complete" without having executed the Checklist
  → The Checklist is the only definition of task completion
- Do not substitute "based on experience" for reading tool-index
  → Paths differ across machines; checking tool-index is the only way to locate them

---

## Summary: If You Can Change Only One Thing

**Add an "act now" directive at the very top of RULES.md**, using bold, CRITICAL, NOW and other strong directive words.

This has the highest return on investment. Most agent "not working" behavior comes from: after reading a file, the agent automatically enters "waiting for user instructions" mode. One forced "act now" directive breaks that pattern.

If you can change a second thing: **add the excuse rebuttal table**. The agent looks for an excuse to stop at the first sign of friction; block those excuses in advance.
