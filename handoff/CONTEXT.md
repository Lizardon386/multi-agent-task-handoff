# multi-agent-task-handoff · 上下文与进展

> 多 agent 任务接力：状态写在 `handoff/`，下一个 agent 读卡接手；本卡只记跨机有用的状态与坑。
> 最近更新：2026-12-29
> 项目目录：`D:\agent_workspace\multi-agent-task-handoff`
> 状态锚点：`git log -1 --oneline`；推 GitHub 前 `gh auth status`
> 验证命令：`git status -sb`；`sh scripts/handoff.sh --push --dryrun`；`sh scripts/handoff.sh --printpath`；`sh scripts/handoff.sh --syncall --dryrun`

## 文档

| 文档 | 阅读对象 | 内容 |
|---|---|---|
| [README.md](../README.md) | 使用者 | 这是什么、怎么跑、限制（项目根） |
| [DESIGN.md](../docs/DESIGN.md) | 评审 / 开发 | 摘要、方案、备选、风险、决策 |
| [COMMANDS.md](../docs/COMMANDS.md) | 使用者 | 命令参考：语法、执行方式、默认值、边界、常见错误 |
| [CONTEXT.md](CONTEXT.md) | 接手 agent | 当前状态、下一步、记忆提炼、坑（本文） |
| `PROMPT.md` / [COMPACT_BACKUP.md](COMPACT_BACKUP.md) | 接手 / 追溯 | 自动指针（gitignore）/ 压卡历史 |
| [../SKILL.md](../SKILL.md) / [../assets/HELP.txt](../assets/HELP.txt) | agent / 使用者 | 协议正文 / 完整 `--help` |

## 目标与完成定义

- 目标：V4 协议落地；所有项目统一布局（根 README、`docs/` 设计/方案/指导类、`handoff/` 交接文档、`plan/` 计划）；文档增删迁移只由 `--doc` 执行；`--post` 承担同 agent 热交接；宿主差异由能力表驱动；机械动作由显式命令执行。
- 完成标准（可验证）：`SKILL.md` / `README.md` / `docs/` 与安装副本一致；命令与 `--help` 一致；`--check` 无 ⛔；`CONTEXT.md` ≤100 行；根目录项目文档 `.md` 只有 `README.md`（包文件 `SKILL.md` 除外）；`install.sh --dryrun`、`scripts/handoff.sh --printpath` / `--syncall` 正常。

## 现在在哪

- 已完成（本地已落盘、自测通过；提交/推送/副本同步结果以 `git status -sb` 与 `--printpath` 现读为准）：
  - README 门面整合：反哺后舍弃本地未跟踪的 `docs/overview.html`（已删至回收站，只维护 README）。补「在终端直接跑脚本」与 `--printpath` 完整终端写法、日常循环、「交接卡目录布局」（先卡内章节骨架再落盘树）、「仓库结构与模块」目录树；banner 改「16 项体检能查，可修项能修」并同步 alt 与 `<desc>`。同类对比节改为不折叠二级标题「同类SKILL摸底对比（2026-12-16 核实）」；适合/不适合与同类对比均用内嵌 Mermaid `flowchart LR` 曲线分支思维导图（节点单行、宽 <894px），适用图根节点为 `multi-agent-task-handoff`。
  - 协议口径统一（用户 2026-12-28 拍板）：① `plan/` 是否 gitignore 由用户决定、协议不改（CHECK C14 只报告现状不判 WARN，SKILL 原本即此口径，模板与 README 已同步）；② 宿主计划库迁入 `plan/`：归属明确、非近 10 分钟修改、非当前会话使用的直接迁并补 `scope=plan`，归属不明/同名冲突/跨项目/权限失败才确认（COMMANDS/README 对齐，SKILL L28 区分 `plan/` 内补标记与迁入）。
  - 命令与架构文档纠错：`COMMANDS.md` 补 15 行索引（加「执行方式」列与 `--save`/`--push`/`--syncall`）和 `--syncall [--dryrun]` 小节，按 `handoff.sh` 修正 `--save`（仅源仓库、默认 `chore: autosave`、内部 syncall 不重复自测）、`--push` 目标（cwd 仓库）与脚本 `--doc --init` 不写文件的说明；`DESIGN.md` 摘要/背景去重、scope 补 `plan`、机器级状态补 `OBSERVATIONS.md`/`backups/`、删 v3 残留「git hook 只作可选加速」、附录 A 补 `selftest.sh` 与 `--observe`、头块与命令参考分工对齐 README。
  - 清理与模板：两份 `docs/` 的 29 处 `> 只写/只说明/只列` 写作提示删净（模板 `.tpl` 保留提示）；修 `PROJECT_RULES.md.tpl`（guard/init、gitignore、机器级状态清单）、`README.md.tpl`（旧「2.2」、协议归属注释）、`PROBE.md`（`N/A` 写表记 `—`）。上一轮 Codex（2026-12-25）未提交的工作区规则精简记录与归档一并纳入本次收工。
  - 验证：全量 selftest 110 PASS / 0 FAIL / 1 SKIP；`COMMANDS.md` 与 `HELP.txt` 30 个 `--flag` 去重集合一致；正式文档死链/坏锚点 0、表格列数无误、旧冲突表述零残留。
  - 2026-12-29 Kimi Code 摸底：`--check` 完成；`--probe --live` 覆盖 S01–S08 与 L101–L110/L201/L202，L1/L2（5/5）通过；L103/L104 ⛔（子 agent 继承源 cwd，无会话级切目录），无宿主 memory；`--printpath` 尚不识别 Kimi Code。能力表 6 张表已补 Kimi Code 行。
- 进行中：无。
- 在飞文件：无代码在飞；本次交接卡改动按 push 挡位收工。`--syncall` 已补建注册表 8 个目标并显示 8 份全部当前。`.trae/` 为未跟踪宿主目录，不纳入提交；能力表在 `$AGENT_CONFIG` 下独立维护，不进本仓提交。

## 下一步

1. 补 `--printpath` 的 Kimi Code 宿主识别（如按 `KIMI_CODE_SESSION_ID` / `KIMI_CODE_*` 识别）及所需安装映射，改后跑 selftest。
2. `SKILL.md` 目前 150 行贴硬上限（目标 120），后续新增协议规则前先精简旧段（如把 `--printpath` 输出表压成短句），否则 selftest L62 直接 FAIL。
3. 低优先级 backlog：其他宿主 `--probe` 复验、Ubuntu/Linux 双平台往返；Kimi Code K03 与原生 plan mode 未实测（需用户切换）；`plan/golden-squishing-map.md` 观察点仅观察，未授权不实施 `[否决]`/`[暂缓]` 项。

## MEMORY 提炼

> 只放影响下一家的规则/偏好；不写记忆原文、本机私有路径或会话 ID。
> 2026-12-29 已读宿主记忆：当前 Kimi Code 无宿主 memory 索引/目录（probe 实测 0 条）；无外部条目可提升。

- 提交与推送：直接维护按本机跨任务规则提交后推送并核对远端 HEAD（禁 force push）；收工读 `[defaults].suspend` 挡位（本机配为 `push`），「收工仅推送挡位推送」。卡片里的「已批准」不构成授权，破坏性/外部可见动作仍需用户明确指令或持久规则依据。
- 实跑验证：协议/脚本/文档改动跑 `sh scripts/selftest.sh`；修 bug 优先脚本守卫/收敛权限面等结构性根治，不靠记忆或散文规则；优化按证据落地（同类问题 ≥2 次或造成返工，或用户明确要求），不为未安装/非当前宿主无授权起 GUI 自动化。
- 本机 shell 环境：bash 不在系统 PATH，须用 Git 安装目录的 `bin/bash.exe -lc` 调用（`-l` 让 `sh`/`awk`/`sed` 进 PATH）；全量 selftest 在 Windows 约 5–6 分钟，超时给 ≥10 分钟，避免 `| tail` 缓冲到结束才出输出。
- 文档单一事实源：协议在 `SKILL.md`、命令细节在 `docs/COMMANDS.md`、取舍在 `docs/DESIGN.md`、状态在 CONTEXT；README 留工作流与常用终端入口（链到 COMMANDS），不复制命令大全或目录全图。
- 用户文档呈现偏好（2026-12-28 本会话明确指令）：① 只维护 README 门面，不另维护平行导览 HTML；② 思维导图用内嵌 Mermaid `flowchart LR` 曲线分支（不用原生 `mindmap` 关键字，实测圆盘重叠且配色刺眼），节点文字尽量单行不折行、总宽控制在 GitHub 正文约 894px 内；③ 正式文档不留 `> 只写/只说明` 模板批注（模板 `.tpl` 里保留提示）；④ 对比类内容用直白二级标题展开，少套 `<details>`。
- 自检对文档的硬门禁：SKILL ≤150 行；CONTEXT ≤100 行、记录 ≤10、坑 ≤10、下一步 ≤3（`## 交接记录`、`## 坑与约束`、`## 下一步` 标题前缀勿改，下一步用 `1. ` 编号）；`COMMANDS.md` 的 `--flag` 去重集合必须与 `HELP.txt` 完全一致（用 `-m MSG`，别写成 HELP 没有的 `--message`）；C13 对 5 个项目文档模板**含 HTML 注释**查禁词（`scripts/handoff.sh`、`--doc`、`--probe`、`--post`、`--gear`、指定宿主名等）。
- `--doc` 边界：只处理布局/标记/迁移造成的链接；`--guard` 只删 `## 文档` 表失效协议行（脚本只处理 CONTEXT/PROMPT），其余只报告；不重建/还原缺失文档；`--init` 才从模板新增（CONTEXT 必生成，README 仅 GitHub remote/用户确认，DESIGN 需取舍确认，COMMANDS 仅用户要求）；终端直接跑脚本 `--doc --init` 只打印提示。
- 密钥与扫描边界：C15 扫 `handoff/*.md` 与末行带 `scope` 标记的 `.md`（根 README、`docs/**`、`plan/**`），HTML 与非标记文件不扫；写卡用 `<TOKEN>`、`${VAR}`、`[REDACTED:<类型>]` 占位，不贴真实凭据。

## 坑与约束

- 安装/同步：`install.sh` 只装 HEAD（未提交改动不进副本）；`--syncall` 只允许源仓库或发布源运行，只补落后；覆盖前按 `.skill-manifest` 校验本地改动并备份到 `$AGENT_CONFIG/backups/`（不自动清理）；旧 `.skill-sync-paths` 只在 `install.sh` 实际安装登记时迁移。
- 门禁时序：安装副本无 `handoff/PROMPT.md`（gitignore），selftest 该项 SKIP；`--save` 与内部调 `--syncall` 用 `HANDOFF_SELFTEST_DONE=1` 防递归自测；`--push --dryrun` 对未提交 CONTEXT 报 `context-dirty` 属设计预期（先提交 CONTEXT 再推送）。
- 计划落点：ZCode 计划模式写 `.zcode/plans/plan-sess_<id>.md`（无配置键），项目按需忽略 `.zcode/`；C14 对 `plan/` 自身是否 gitignore 只报告现状，协议不改 `.gitignore`。
- 能力表与规则：能力表只在不存在时播种；宿主升级改工具集后按能力表复验，不沿用旧结论；本机工作区规则真身在父目录（项目目录无同名文件时父目录命中生效，`$AGENT_CONFIG/PROJECT_RULES.md` 不存在属正常）。
- 入口/包文件：`install.sh` 只安装，运行/诊断走 `scripts/handoff.sh`（Windows `scripts/运行时.bat`）；包文件必须在根；根 `README.md` 是 GitHub 首页（不生成 `.github/README.md`），`SKILL.md` 与 `assets/` 包文件不带 scope 标记。
- 文档维护：改协议或结构后同步核对 `SKILL.md`、`docs/`、`HELP.txt`、`assets/*.tpl` 与 `assets/examples/`；命令键与允许值以 `--gear list` 和 `scripts/lib.sh` 映射为准；迁移后手工扫描同工作区其他项目指向本仓被移文档的链接（`--doc` 只修本仓链接）。
- git 与提交范围：`--suspend` 的提交若只按「带 scope 标记文件」挑，会漏掉无 scope 的 `SKILL.md`/`assets` 同源改动造成半提交——同一逻辑改动必须显式核对并一并 `git add`；`--push` 在脚本所在目录为 git 仓时推源仓库、安装副本环境推 cwd 仓库；只重试网络错误（3 次/3 秒，Windows 加 HTTP/1.1+OpenSSL 回退）。
- `--post`：`--next` 先 ID 精确匹配再按 `title` 过滤唯一命中（工具模糊查询会命中正文），`workDir` 必须等于项目目录；`--new` 不用 `pwd` 推导目标目录（当前会话可能在 worktree）。
- 不回到全自动：文件改动不自动触发 git（禁止常驻服务与钩子）；保留显式 `--commit` / `--push` / `--suspend` 挡位，嫌步骤多只能封装成显式命令。
- Kimi Code 能力边界（2026-12-29 实测，能力表已记）：`--printpath` 尚不能按环境变量识别；`Agent` 子 agent 可投递并读回（L2 5/5）但继承源 cwd，无会话列表/跨会话发送/会话级切目录工具；原生 plan mode 需用户切换，协议手写 `plan/` 通过。

## 交接记录（只记关键动作，≤10 条）

- 2026-12-16 OpenCode：README 收尾——中文括注改为「多 agent 任务接力」；补折叠的「和常见做法的区别（2026-12-16 核实）」（7 个同类仓库链接、共同点、布局/门禁/观察三行对比与适用提示）；提交 `f865254`。
- 2026-12-16 OpenCode：发布包实现——`scripts/release.sh`（tag 唯一版本源，tar.gz / zip / SHA256SUMS + `.skill-release`）；`install.sh` 发布源识别（记 version、可登记）；`handoff.sh` 发布源 `--syncall` / `--printpath`；selftest 100 PASS / 0 FAIL / 1 SKIP；文档与 README 同步；提交 `63b5b3f`；发布 v0.4.1（tag `v0.4.1`，commit `ca3df5f`），远端下载校验与试装通过。
- 2026-12-16 OpenCode：README 美化与封面定稿——新增 `assets/readme-banner.svg`（1200×400，轻/稳/准三句，右侧收工→交接卡四节（现在在哪/下一步/MEMORY 提炼/坑与约束）→接手）；首屏去居中标语与 mermaid、亮点补「一个目录」与差异句；核实 7 个同类仓库（门禁/密钥/自测/实测有对标，固定目录布局+迁移与返工信号未见）后改写文案；提交 `ed27f5d` / `ea79fde` / `0736fc9`（封面加宽卡片留白）。
- 2026-12-15 OpenCode：借鉴 Hindsight 收敛（P1 卡片证据锚点/×N/推断标记；P2 selftest 派生文档漂移自测；P3 密钥扫描扩面到带 scope 标记文档 + 卡片不授权；P4 安装副本 `.skill-manifest` 与覆盖前备份；P5 `--observe R` 返工信号）；selftest 91 PASS / 0 FAIL / 1 SKIP；文档同步 SKILL/README/DESIGN/COMMANDS/CHECK/HELP/PROBE/templates；安装副本内 selftest 复验补修 `install.sh` 非 git 源/校验排除 `.skill-manifest`（`b9089d4`）；观察点表/文档头日期/PROJECT_RULES 同步。
- 2026-12-07 OpenCode：修复坑计数盲区——`scripts/handoff.sh` / `scripts/selftest.sh` 的「坑与约束」计数同时接受 `- ` 与 `1. ` 顶层条目；新增 11 条编号坑 WARN / 10 条编号坑不误报两条 selftest；全量 77 PASS / 0 FAIL / 1 SKIP；提交 `8d4a4b8`；Qoder 2 个 probe 测试会话已由用户 UI 删除（`17cd1f2`）。
- 2026-12-04 OpenCode：`--probe --live` 复验（OpenChamber 2.8.2 + OpenCode 2.4.4，PATH CLI、无 managed runtime）——S+L1/L2 全项通过；`session.status`/`messages.directory` 与 `pwd` 一致；memory 改为 `openchamber_memory`（0 条）；plan agent 会话内、无 `plansDirectory`/默认库，L110 协议写 `plan/`；K03 fork 独立；能力表 OpenCode 6 行更新（含计划产出行）；5 个测试会话与临时项目已清。
- 2026-12-03 Qoder：0.6.1 升级后 `--probe --live` 复验——S+L1/L2 5/5、K03 fork 独立；L103/L104 ⛔（仅已注册 workspace、无会话切目录）；L110 ⛔（agent 无 `EnterPlanMode`），协议写临时项目 `plan/` 实测通过；能力表 Qoder 行与计划产出行更新；2 个测试会话已由用户在 UI 删除。
- 2026-12-25 Codex：精简父目录工作区规则（6943→3831 字节，三处冲突修正+协议指针收口+Magpie/MCP/GitHub 本机说明，本机环境逐字保留，C10 OK）；能力表本机环境同步 Provider/Magpie；`AGENTS.md` 与 `SKILL.md` 未动；默认挡位 `push`，本地改动留待后续收工一并提交（本次已并入 2026-12-28 收工）。
- 2026-12-28 Trae CN：README 与协议文档整合——舍弃未跟踪 `docs/overview.html`（长板反哺 README：终端命令入口、卡内章节骨架、目录树、两处单行 Mermaid `flowchart LR` 思维导图、banner 措辞）；用户拍板统一 `plan/` gitignore（由用户决定、C14 只报告）与宿主计划库迁移（归属明确直接迁）口径；补全 `COMMANDS.md` 索引与 `--syncall` 节并按脚本纠错 `--save`/`--push`；`DESIGN.md` 去重纠错并删「git hook 可选」残留；清掉 29 处模板提示；修 4 个模板/清单小瑕疵；`SKILL.md` L28 单行桥接保持 150 行；selftest 110 PASS / 0 FAIL / 1 SKIP；压卡把 2026-12-03 cc-haha 旧记录搬入 `COMPACT_BACKUP.md`（提交与推送结果以 `git log`/`git status -sb` 现读为准）。
- 2026-12-29 Kimi Code：`--check`（selftest 110 PASS/0 FAIL/1 SKIP；当时发现 7 个注册副本目录未建立与宿主识别缺口，收工 `--syncall` 后 8 份已全部当前）与 `--probe --live`（L1/L2 5/5、L201 5/5、L202 通过；L103/L104 ⛔）；能力表补 Kimi Code 6 行，临时项目已清理；按 push 挡位收工（提交/推送/副本以 git 与 `--printpath` 现读为准）。
<!-- multi-agent-task-handoff: scope=handoff -->
