# 跨任务规则（工作区级）

> 适用于本工作区下的所有项目；项目特有规则放项目目录，宿主差异放能力表。
> 协议以 skill 的 `SKILL.md` 为准；本文件只写跨项目的约定。
> 最近更新：YYYY-MM-DD

## 输出与文档

- 文档内链接用相对路径；聊天回复按宿主习惯给可点击路径。
- 任务卡只记跨机有用的状态与坑；本机路径、本机副本数、本机安装状态不写。
- 用工程师的直述句；术语先用一句人话定义。
- 大改文档贴 before/after 行数或字节，不只说“已完成”。

## 改文档前自查

- 宿主差异（memory 位置、会话 ID 格式、投递/读回手段、安装目录）只记 `$AGENT_CONFIG/AGENT_CAPABILITIES.md`。
- 改通用文档前问：**这条换个宿主还成立吗？** 不成立就写进能力表。
- 不改协议适配本机环境；缺能力就在能力表标 🟡/⛔，不改 `SKILL.md` 流程去绕。
- `--doc` 只处理布局/标记/迁移造成的链接；文档原有死链、旧路径与历史内容不改，另列报告。
- `--doc` 默认 guard 不生成文档；`--doc --init` 才新增缺失文档（CONTEXT 必生成，README 仅 GitHub 项目或用户确认要发布时生成），不重建/还原缺失文档。
- `--doc` 先跑 `scripts/handoff.sh --doc --guard`；guard 只删 `## 文档` 表失效协议行，其余只报告；内容创建只走 `--doc --init`（只新增、显式确认）。
- 衍生挡位统一 `--命令 [--模式 ...]`；默认值放 `[defaults].<命令>`，`--gear` 可改；标题/HELP 写全签名。

## 工作方式

- 先给计划等批准；交付可逐条标注的清单。
- 不编造路径/行号/结果；不确定就说不确定；来源矛盾时列出来问。
- 修复本 skill 的 bug 优先找结构性根治（脚本守卫、收敛动作/权限面），不要靠记忆或追加散文规则；跨 agent 问题必须落在安装副本可执行的机制上。
- 一个项目同一时间只允许一个写者；交接后旧 agent 停写。
- 宿主 memory 是辅助回忆，不是交接契约；收工只把会影响下一家的坑提升到 `handoff/CONTEXT.md`。
- 每个功能改完必须实际测试：正常路径、非法/缺省/边界、安装副本；汇报实际命令与结果，不把静态检查或“应该可以”当验证。
- 同一问题连续两次纠正仍未解决：停下，写清现状与已试方案（交接卡或会话消息），重开会话；不在同一上下文里继续试。

## 工作区与产物

- 工作区根 = `$AGENT_WORKSPACE`；未设置时 `$HOME/agent_workspace`（Windows `%USERPROFILE%\agent_workspace`）；本机自定义写在 `$AGENT_CONFIG/config.toml`。工作区根只存放项目目录，不直接写 `handoff/`。
- 产物落在 `<工作区根>/<项目名>/`；纯问答可留临时目录；不要把产物散落到其他盘符、用户目录或会话临时目录；不搬 agent 应用内部缓存。
- 计划产出放 `plan/`；是否加入 `.gitignore` 由用户按项目需要决定，协议不自动改 `.gitignore`。
- 同主题项目用不同子目录区分，不覆盖既有产物。
- 换机/交接：复制本文件和 `AGENTS.md` 到新工作区根；能力表整表复制到 `$AGENT_CONFIG/AGENT_CAPABILITIES.md`（覆盖模板；`install.sh` 只在文件不存在时播种），只重填「本机环境」块；`sync-paths` 不带，由新机器 `install.sh` 重建；改 `config.toml` 的 workspace 后按其低成本项复验。
- 机器级状态（`config.toml`、`AGENT_CAPABILITIES.md`、`sync-paths`、`OBSERVATIONS.md`、`backups/` 等）放在 `$AGENT_CONFIG`（Linux/macOS `${XDG_CONFIG_HOME:-$HOME/.config}/multi-agent-task-handoff`；Windows `%APPDATA%\multi-agent-task-handoff`），不进工作区根或仓库。

## 维护

- 规则变了才改本文件并更新日期；测了新 agent/宿主/版本只改能力表对应行。
- 读序：见 `AGENTS.md`（入口指针）。
- 能力表按通用能力 + 操作类分表（投递/读回、memory、项目目录），带「验证方法 / 复验成本」；迁移时整表带走。
