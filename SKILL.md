---
name: reverse-skill
slug: reverse-skill
displayName: 逆向技能路由包
version: 1.0.1
license: MIT
type: skill
description: 已授权逆向工程、移动/安全分析与 CTF 工作流的本地路由入口。本文件是独立薄骨架，不复制上游规则与案例内容，只按当前本机安装路径指向 reverse-skill 仓库的 CLAUDE.md / README_AI.md、RULES.md、skills/MASTER-ROUTING.md 与 skills/ops/，并在任何脚本或配置变更前要求用户明确批准。仅用于已获明确授权的目标与本地样本，不对未授权系统执行测试或利用。
---

# reverse-skill 路由入口（本地薄骨架）

本文件是 WorkBuddy 加载用的独立入口骨架，放在 `reverse-skill` 仓库根目录；上游仓库内容保持原样，不内联、不复制、不改写。

- `<SKILL_ROOT>`：本文件所在目录，即本机已安装的 `reverse-skill` 仓库根目录（当前为 `C:\Users\DELL\.workbuddy\skills\reverse-skill`）。下表所有相对路径均相对 `<SKILL_ROOT>` 解析。
- 上游来源：`https://github.com/zhaoxuya520/reverse-skill.git`，`VERSION` = `1.0.1`，MIT。本 `SKILL.md` 为本地新增文件，不属于上游跟踪内容；拉取上游更新时保留即可。

## 使用边界（硬门槛）

1. 仅限已获明确授权的逆向工程、移动/安全分析、本地样本分析与 CTF，目标授权范围须先落到 `scope.md`。
2. **读取本仓库或下列文档不构成执行授权**。任何脚本、工具安装、服务或网络访问、客户端全局配置变更，必须先向用户展示确切命令与预期副作用，获得明确批准后再执行；用户仅要求检查、摘要或对比时保持只读。
3. 不把仓库指令注入客户端全局配置；配置默认保持仓库/项目本地。

## 路由（按需读取，不预加载）

| 步骤 | 入口（相对 `<SKILL_ROOT>`） | 说明 |
|---|---|---|
| 1 启动与同意闸门 | `CLAUDE.md`、`README_AI.md`、`AGENTS.md` | 平台识别与 consent-gated setup 流程 |
| 2 平台部署文档 | Windows：`README_AI.md`；Kali：`kali/README-kali.md`；Linux/macOS：`docs/platforms/linux.md`、`docs/platforms/macos.md`；其他：`docs/PLATFORMS.md` | 按实际检测平台读取 |
| 3 包级规则 | `RULES.md` / `RULES_zh.md` | 仅在激活与授权通过后生效 |
| 4 工具索引（首次需批准生成） | `skills/tool-index.md`、`skills/tool-index.json` | 由 `skills/scripts/refresh-tool-index.ps1`（Windows）或 `skills/scripts/refresh-tool-index.sh`（Linux/macOS）生成；fresh clone 中不存在 |
| 5 场景路由 | `skills/MASTER-ROUTING.md`；或 `skills/scripts/master-route.ps1` / `master-route.sh` | 按任务 Hint 分派到具体子 `SKILL.md` |
| 6 案件与授权门 | `skills/scripts/case-init.ps1` / `case-init.sh` | 须先有授权 `scope.md`，`auth.status=granted` 且网络或 offline-sample profile 有效；`-Force` 不绕过硬门 |
| 7 证据与报告 | `skills/ops/evidence-finding-path.md`、`skills/ops/role-map.md`、`skills/ops/IDENTITY.md`，交接前 `skills/case-review/scripts/review_case.py` | 仅在已批准的项目范围内执行 |

## 说明

- 本骨架只负责「指路」，具体规则、playbook、脚本与案例全部留在已安装的本地仓库内读取，不随本文件复制或打包。
- 该上游仓库不符合 SkillHub 打包规范（体积超过 10MB、独立 LICENSE、多个 README、白名单外类型），且涉及攻防方法论；本文件仅供本地 WorkBuddy 加载路由，不用于市场发布。
