# reasonix-skills

个人安装的 agent skills 备份仓库，方便换设备后一键还原。

本仓库收录 **15 个 skill** 的完整文件（已排除 `.git`、`node_modules`、`__pycache__` 等），外加还原脚本。
每个 skill 都保留原始 `SKILL.md` 与全部附属文件（references / templates / scripts / tests 等）。

## 快速还原

```powershell
# Windows PowerShell（默认同时安装到 Claude 与 Reasonix 两处）
git clone https://github.com/fanTx778/reasonix-skills.git
cd reasonix-skills
.\install.ps1
```

```bash
# macOS / Linux
git clone https://github.com/fanTx778/reasonix-skills.git
cd reasonix-skills
./install.sh
```

只装其中一处、或只装指定的 skill：

```powershell
.\install.ps1 -Target reasonix          # 只装到 Reasonix
.\install.ps1 -Target claude            # 只装到 ~/.claude/skills
.\install.ps1 -Skills si-remember,test-driven-development
.\install.ps1 -List                     # 只列出仓库里的 skill
```

## 安装位置

| 平台 | Claude | Reasonix |
| --- | --- | --- |
| Windows | `%USERPROFILE%\.claude\skills` | `%APPDATA%\reasonix\skills` |
| macOS | `~/.claude/skills` | `~/Library/Application Support/reasonix/skills` |
| Linux | `~/.claude/skills` | `~/.config/reasonix/skills` |

## Skill 清单

| Skill | 说明 |
| --- | --- |
| `drawio-skill` | 生成/编辑 draw.io 图（架构、UML/ERD、时序、BPMN、网络、泳道），支持导入导出与校验 |
| `find-skills` | 发现并安装可用的 agent skill |
| `humanizer-zh` | 润色中文文本，去掉空话、重复与模板化表达 |
| `requesting-code-review` | 完成任务 / 合并前发起代码审查，带上精准上下文 |
| `self-improving-agent` | 整理 agent 记忆：把经验提升为永久规则、清理过期条目、沉淀为 skill |
| `si-extract` | 把反复出现的修复/模式沉淀成可复用的 skill |
| `si-memory-review` | 审查自动记忆：哪些该提升、哪些该删、哪些重复 |
| `si-memory-status` | 自动记忆健康检查（行数、容量、过期条目） |
| `si-promote` | 把已验证的模式从 MEMORY.md 提升到 CLAUDE.md / `.claude/rules/` |
| `si-remember` | 显式保存重要经验到自动记忆 |
| `solidworks-automation` | SolidWorks CAD 自动化：零件、孔槽、装配、工程图、导出与交付复核 |
| `systematic-debugging` | 遇到 bug / 测试失败时的系统化排查流程 |
| `test-driven-development` | 写实现前先写测试的 TDD 流程 |
| `verification-before-completion` | 声称“完成/修好”前必须先跑验证并给出证据 |
| `writing-plans` | 动手前为多步骤任务写实施计划 |

## 说明

- 这些 skill 中既有自行编写的（`si-*`、`solidworks-automation` 的本地改动），也有从上游项目安装的副本；本仓库只做备份，不跟踪上游更新。
- 还原脚本默认覆盖同名目录。若目标位置已有你后来修改过的版本，请先自行备份。
- `solidworks-automation` 依赖 `python`/`py`，`drawio-skill` 依赖 `python3`，其余为纯 Markdown 提示词，无需额外依赖。
