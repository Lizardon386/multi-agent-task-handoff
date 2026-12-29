# multi-agent-task-handoff · 压卡备份

> 状态历史、已完成归档与逐条变更，2026-10-28 从 CONTEXT.md 原样搬出；当前状态以 [CONTEXT.md](CONTEXT.md) 为准。
> 最近更新：2026-12-28
> V3 起文档迁入 `handoff/`；本文件是历史归档，不复制当前状态。

## 状态历史
> 只按时间追加；当前状态以 CONTEXT 为准。

- 2026-11-03：V3 落地——术语统一（项目 / 项目目录 / 工作区根）、文档迁入 `handoff/`、7 个命令、`config.toml`、能力差异表；删除作者快照与同步脚本。
- 2026-10-23：v2 已落地。`SKILL.md` 改为默认单档 + `工程化` / `交接` / `接续` + 只读自检；三份模板重写；当前工作树只保留 v2 的 SKILL、三份根文档和三份模板。
- 2026-10-28：uno-webgame 试点通过。新会话只输入「继续」，自动读 `AGENTS.md` + `CONTEXT.md`；任务级 AGENTS.md 触发成立。3178 暂不使用。
- 2026-10-28：建立 agent 能力矩阵 `AGENT_CAPABILITIES.md`（工作区根）：一行一个 agent/版本、固定能力列、就地更新；Qoder 行已填，Codex 待测。
- 2026-10-28：handoff-pilot-test 闭环通过——收工自动回填 CONTEXT；接手会话读 CONTEXT + PROJECT_RULES；send/wait/read 成功。三档与真实命令已验；实际跨目录迁移未实测。
- 2026-10-28：P0.3 工程化模拟通过——读 SKILL/templates，接管 handoff-pilot-test，三档生成，AGENTS 与 snippet 一致，素材 hash 不变，dry-run 0 迁移。
- 2026-10-28：P0.3 真实命令通过——临时装薄 skill 后新会话执行 `工程化 handoff-pilot-test`，Skill 正常加载；接管后三档刷新（README 58 / DESIGN 199 / CONTEXT 68），AGENTS 未变，素材 hash 不变，dry-run 0 迁移；测试后临时 skill 已删除。
- 2026-10-28：补回 v1 的「DESIGN 可由交付文档承担」规则（`架构设计.md`、`XX实施方案.md` 这类复合名；评审意见不算），v2 收敛时随 references 误删。dsp-hal-eval 无 DESIGN 属正常。
- 2026-10-28：加自动化边界：可逆整理可自动；内容取舍先按证据判；默认只搬不删。同时加默认决策规则：协议/文档/锚点/能力表能判的自己决定并记依据，只在规则冲突、缺事实、不可逆时问人。uno-online / dsp-hal-eval 的卡超 100 行，未加触发器。
- 2026-10-28：本机已装薄 skill（`~/.qoder-cn/skills/multi-agent-task-handoff`，来自 `git archive`，无 `.git`）；全局规则/钩子/计划任务仍无。
- 2026-10-28：加 `压卡 <任务名>` 正式命令（`--help` 可见）；snippet 要求收工时卡超 100 行即调用，不再靠口述。

## 已完成（归档）

- [x] 三份文档、`SKILL.md`、三份模板按 v2 重写。
- [x] uno-webgame 试点：任务级 AGENTS.md 触发成立（新会话只输入「继续」即读 AGENTS.md + CONTEXT.md）。
- [x] handoff-pilot-test 闭环：收工自动回填、接手读卡、send/wait/read 通过。
- [x] uno-online：卡 183 行 / 46 KB → 83 行 / 6.9 KB，历史原样搬到 `工作记录.md`；加 `AGENTS.md`，新会话自动读卡，未改文件。
- [x] 工程化模拟：三档生成 + AGENTS 一致 + dry-run 0 迁移（handoff-pilot-test）。
- [x] 真实 `工程化` 命令：临时装薄 skill 实测通过（2026-10-28）。
- [x] 薄 skill 常驻安装；自然语言「接手这个目录」自动加载 skill 并发起接手流程，已验（会话 `<会话ID>`）。

## 变更记录（历史）

- 2026-10-23：v2 落地——默认单档、`工程化`/`交接`/`接续`、只读自检；工作树只保留 v2。
- 2026-10-28：uno-webgame 试点通过；任务级 AGENTS.md 触发成立，新会话只输入「继续」即读 AGENTS.md + CONTEXT.md。
- 2026-10-28：建立能力矩阵（`assets/AGENT_CAPABILITIES.md.tpl` + 工作区根 `AGENT_CAPABILITIES.md`），Qoder 行已填，Codex 待测。
- 2026-10-28：handoff-pilot-test 闭环通过；收工自动回填、接手读卡、send/wait/read 均验；工程化未测。
- 2026-10-28：P0.3 工程化模拟通过；三档生成、AGENTS 一致、素材 hash 不变、dry-run 0 迁移。
- 2026-10-28：P0.3 真实命令通过；薄 skill 加载、三档刷新、素材 hash 不变、dry-run 0 迁移；临时 skill 已删。
- 2026-10-28：补回「DESIGN 可由方案设计交付文档承担」（v1 agents-rule 规则，v2 误删）；SKILL/README/DESIGN 同步。
- 2026-10-28：SKILL/DESIGN 加自动化边界「可逆整理可自动、内容取舍按证据判、默认只搬不删」。
- 2026-10-28：SKILL 加默认决策规则「能按协议/文档/锚点/能力表判定的自己做并记依据，例外才问」；README/DESIGN 同步。
- 2026-10-28：uno-online 压卡 + 触发器落地：CONTEXT 183 行 / 46 KB → 83 行 / 6.9 KB，历史原样搬到 `工作记录.md`；新会话自动读 AGENTS/CONTEXT，未改文件。
- 2026-10-28：SKILL/DESIGN 加两条评估指标（先省开场读取量、再提高自动化）与压卡步骤。
- 2026-10-28：装薄 skill 并验证自动加载：自然语言「接手这个目录」→ 新会话读 AGENTS/CONTEXT/README/DESIGN + PROJECT_RULES、核 sha256、未写入。
- 2026-10-28：压卡收成正式命令（`--help` 可见）；snippet 加压卡检查，uno-online / handoff-pilot-test 的 AGENTS 同步（fixture 432 字节）。
- 2026-10-28：`接手/工程化/压卡/接续` 的任务名改为可选，默认 cwd 目录名；只有操作别的目录时才带名字。

## 已完成流水（2026-11-05 自 CONTEXT「现在在哪」搬出）

> 原样保留；当前状态以 [CONTEXT.md](CONTEXT.md) 为准。

- V3 协议与 `handoff/` 布局；8 个命令；`config.toml`；能力差异表；memory 只读。
- v3.1：`--syncall` 改名并只允许从源仓库运行；迁移语义（能力表可搬、`sync-paths` 不带）；`--printpath` 显示宿主来源、能力表日期与全部副本状态。
- v3.2：副本同步与 push 收归 `--suspend` 显式执行；`post-commit` 降级为可选加速、不再自动 push；`core.hooksPath` 不再是必需状态。
- v3.3：入口按动作拆分——`install.sh` 只安装；`scripts/` 下的 `handoff.sh` / `运行时.bat` 负责诊断与同步，`lib.sh` 共享函数。
- v3.3.1：`--push` 走 `scripts/handoff.sh --push`，默认重试 3 次 / 3 秒，只重试网络错误；认证/冲突立即失败。
- v3.3.2：参数名去掉中间连字符——`--dryrun` / `--nohook` / `--noregister`，旧参数立即失效。
- v3.3.3：运行时脚本归入 `scripts/`（`handoff.sh` / `lib.sh` / `运行时.bat`），`install.sh` 留根；归档为 `handoff/压卡备份.md`。
- v3.4：新增 `scripts/handoff.sh --save`（提交+同步+推送重试）；`[defaults].suspend` / `.probe` 挡位，本机 `push` / `live`。
- v3.5：删除 `.githooks`，同步/推送全部显式执行；归档文件名改回 `压卡备份.md`。
- v3.6：归档文件名改为 `COMPACTION_BACKUP.md`（精确英文）；H1 保持中文。
- v3.7：handoff 文档头块统一（用途 / 阅读对象 / 更新 / 项目目录）；CONTEXT 章节加编号。
- v3.8：DESIGN 维护章同步 `--save`、挡位默认与「命令内部」流程图。
- v3.9：撤销顶块版本摘要，改为稳定描述；各文档章节补用法头。
- 文档：README 按落地页重构（快速导航、平台安装表、最短路径、样例卡、FAQ、参与）；模板同步。
- v3.10：归档文件名改为 `COMPACT_BACKUP.md`（H1 保持中文）；文档、模板、规则引用同步。
- v3.2 后续：评估「全自动化 + 删 `--commit`/`--push`」后不采纳，理由记入「坑与约束」；一条显式封装命令列为候选，未实施。
- 文档重整：README 安装/使用分章并补换机迁移；DESIGN 完整历程、版本表收敛、废弃表补全；交接主体统一为 agent；5 份模板对齐。
- 安装副本 5 份（Qoder / OpenCode / ZCode / WorkBuddy / Claude）同步到当前 HEAD。
- Claude `--probe --live` 通过：`CreateSession` 投递、`ReadSession` 读回；能力表补 `workDir` 落 worktree 的实测结论。
- WorkBuddy `--probe --live` 通过：前台子会话投递、同步读回，回传内容一致，无残留。
- 推送状态以 `git status -sb` 为准（网络异常时可能 ahead）。
- 2026-11-06：临时 git / 非 git 项目往返测试通过（分类、迁移、标记、改链、PROMPT 读序）。
- 2026-11-06：`--post` 实测——`--next` 投递到主目录手动会话通过（读卡、HEAD、工作树均正常）；`--new` 仍落 worktree，且新 worktree 无 `PROMPT.md`，判定失败；能力表已更新。
- 2026-11-06：完备体检通过（布局/标记/链接/上限/忽略/副本/安装守卫/命令面）；`--post --next` 名称解析实测发现 `ListSessions` 会命中正文，SKILL 已要求按 `title` 过滤；`--suspend --local` 写路径本次自测。
- 2026-11-06：`--gear <key>[=<值>]` / `--gear list` 支持读写 `[defaults]`（含 `post`）；键/默认值/允许值由 `scripts/lib.sh` 映射驱动，非法值不修改；SKILL/HELP 增命令与独立小节（保持 150 行）。
- 2026-11-06：`--gear` 改为映射驱动收尾；文档复核修正 PROMPT 锚点、硬编码命令计数与 DESIGN 本机挡位值，模板补自测规则与 gear 注释。
- 2026-11-06：`--doc` 不再默认生成 README，仅 GitHub remote 或用户确认发布时生成；CONTEXT 仍必生成；SKILL/README/HELP/DESIGN/模板同步；dsp-hal-eval 实测：非 git 项目跳过 README，旧 README 引用只报告不改。
- 2026-11-06：`--doc [--guard | --init]`——默认挡位 `[defaults].doc=guard`；`--guard` 只删 `## 文档` 表失效协议行，其余只报告；`--init` 只新增（不还原）；跨会话验证通过（371d87f）。

> 以下 4 条 2026-11-10 自 CONTEXT「现在在哪」搬出，原样保留。

- 2026-11-06：`SKILL.md`、`assets/*.tpl`、`HELP.txt`、`README.md`、`docs/DESIGN.md`、`CONTEXT.md`、工作区根规则全部更新；提交 `4d05229`，5 份副本已同步。
- 2026-11-09：修正 `docs/DESIGN.md` 5 处图问题（悬空节点 `P`、开工误绑 `--doc`、`PROJECT_RULES` 误归 `$AGENT_CONFIG`、`README / COMMANDS` 标签、带文本箭头缺空格）；全局校验 8 张 Mermaid 图节点引用通过；提交 `9de3a1f`，5 份副本已同步。
- 2026-11-09：`--push` 支持普通项目（安装副本环境推当前目录仓库，源仓库环境推源仓库）；脚本对 agent 协议命令给出明确提示，HELP/SKILL/COMMANDS/DESIGN/README 标注执行层；提交 `913431d`，5 份副本已同步。
- 2026-11-09：`--probe` 固定清单（`assets/PROBE.md`）+ 一次性确认 + L1/L2 验收 + 完成定义；能力表模板/HELP/COMMANDS/DESIGN/README 同步；Claude 全项实测：S 全过、L1/L2 5/5、自动新建落 worktree、手动主目录会话 `--next` 可用；测试会话有残留（无法删除），测试 worktree 已清理；提交 `d76add9`，5 份副本已同步。

> 以下 4 条 2026-11-10 OpenCode 收工时自 CONTEXT「现在在哪」搬出，原样保留。

- V4 协议：统一布局（根 README、`docs/` 设计/方案/指导类、`handoff/` 交接文档）；文档增删迁移只由 `--doc`；`--post` 热交接；`--suspend` 去掉 `<ID>`；不再生成 `.github/README.md`。
- 2026-11-10 WorkBuddy：按 `assets/PROBE.md` 全量跑 `--probe --live`（计划先行、一次确认）；S + L1 + L2 全执行，L101 PONG 逐字回显、L201 真接盘 5/5、L202 哨兵一致；L103 绑定临时项目、L104 会话级切目录记 ⛔（无 workDir / 无切目录工具）；临时项目与会话清理干净；能力表就地更新 6 处，WorkBuddy 必测格无「待测」，投递/读回改记 `✅ L2（5/5）`。
- 2026-11-10 Qoder：`--check` 通过，报 4 条源仓库一致性问题（修复计划待批准）；`--probe --live` 按 `assets/PROBE.md` 全项实测：L201 真接盘 5/5、L202 哨兵一致、K03 fork 重测通过，L103/L104 记 ⛔（建会话只绑注册 workspaceId，无建工作区/切目录 API）；能力表就地更新至 Qoder Desktop 0.5.7（stable 73fe8d7），Qoder 必测格无「待测」；临时项目已删，4 个测试会话（含 11-05 残留）经用户 UI 删除并复验清零；`--suspend --push` 收工。
- 2026-11-10 cc-haha：修复 4 条一致性问题（HELP `--target` 适用范围、SKILL 别名补「路径诊断」、CONTEXT/PROMPT 模板改命令式锚点、examples 跨任务规则改工作区根）并补齐 `--doc [--target DIR]` 签名；`--help`/别名一致，`--doc --target` 实跑通过。

## 已完成流水（2026-11-11 自 CONTEXT「现在在哪」搬出）

> 原样保留；当前状态以 [CONTEXT.md](CONTEXT.md) 为准。

- 2026-11-10 OpenCode：`--probe --live` S+L1+L2 全项通过；L101 PONG 逐字、L103 实际 cwd=临时项目、L104 `opencode.session_move` 可搬空闲会话、L105 `cd` 不影响项目、L106 哈希一致、L107 无独立 memory、L201 5/5、L202 哨兵一致、K03 fork 独立；能力表更新至 OpenChamber 2.5.3 + OpenCode 2.2.0（内置 managed；PATH CLI 2.1.2），OpenCode 必测格无「待测」；临时项目与 3 个测试会话已删，残留 1 条 `opencode.db` 项目元数据。
- 2026-11-10 `--fix`：非文档整理项全部通过，6 份副本对齐，工作树干净；PROMPT 内容过期与两条源仓库一致性问题（`--printpath`/`--dryrun` 可迁移注册表、`--gear` 读缺配置不报错）未修。
- 2026-11-10 cc-haha：拆分 `resolve_paths` / `migrate_paths_file`，注册表迁移只在 `install.sh` 实际安装并登记时；`--printpath` / `--dryrun` 只提示不写，`--syncall` 缺注册表+旧文件报错；`--gear <key>` 读取缺配置报错，`--gear list` 不需要配置；临时仓库与真实仓库验证通过。

## 交接记录（压卡沉降）

> 交接记录超 10 条时先沉降到本节，条目一字未改。

- 2026-10-28 Qoder：记录滚动改为“先沉降再删最旧”，避免早期决策被滚丢。
- 2026-10-28 Qoder：AGENTS 片段改为稳定入口，协议细则不再复制到任务目录。
- 2026-10-30 WorkBuddy：能力表拆两张；PROJECT_RULES 定「宿主差异只进能力表」。
- 2026-10-30 WorkBuddy：加 workbuddy 宿主；能力表补 WorkBuddy 行；`.workbuddy-ai/` 进 gitignore。
- 2026-11-05 WorkBuddy：v3.2 落地（推送状态以 git 为准）；全自动方案评估后不采纳（理由见坑）；本次 `--suspend --push` 走显式 push + `--syncall` 收工；Claude 修正推送状态表述、收工末尾总是 `--syncall`、`--resume` 核对 cwd 与项目目录；v3.3 拆分 install/handoff 入口；v3.3.1 加 `scripts/handoff.sh --push` 网络错误重试；DESIGN 加开发者维护章，模板同步（提交/推送/同步）；v3.3.2 参数去中间连字符（`--dryrun` / `--nohook` / `--noregister`）；v3.3.3 运行时归入 `scripts/`，归档改回 `压卡备份.md`；DESIGN 版本表只留主版本，小版本细节归本卡与 `压卡备份.md`；主版本表的「结果」改为「理由与结果」，写出转向原因；维护流程标出手动/自动并补流程图；CONTEXT 增 `MEMORY 提炼` 章，承接跨 agent 的规则/偏好；新增 `--save` 与 `[defaults]` 挡位（本机 push / live）；CONTEXT 各章加用法头，模板同步；删除 `.githooks`，同步/推送全部显式执行；v3.5 归档名改回 `压卡备份.md`；v3.6 文件名改 `COMPACTION_BACKUP.md`（H1 中文）；v3.7 文档头块统一，CONTEXT 章节编号；v3.8 DESIGN 维护章同步 `--save`/挡位/流程图；v3.9 撤销顶块版本摘要，各文档章节补用法头；README 按落地页重构（快速导航、平台安装表、最短路径、样例卡、FAQ、参与），模板同步；v3.10 归档文件名改为 `COMPACT_BACKUP.md`，文档/模板/工作区规则同步。
- 2026-10-30 WorkBuddy：收尾写实——三条坑（自动 push、副本同步、验证方法）改成实测表述；验证钩子勿用管道。
- 2026-11-03 Claude：V3 落地——术语统一、文档迁入 `handoff/`、7 个命令、`config.toml`、能力差异表；删除作者快照与同步脚本；`SKILL.md` 118 行。
- 2026-11-05 Qoder：切换 GitHub 推送为 SSH 443，远端与本地对齐；无代码改动。
- 2026-11-03 Claude：V3 文档重整——README 按落地页模板重写；DESIGN 删除进度/待办、已废弃方案移入版本节；CONTEXT 承接待办。
- 2026-11-03 Claude：机器级状态收口——`sync-paths` 迁到 `$AGENT_CONFIG`，仓库内不再留；工作区根能力表副本删除，只留 `$AGENT_CONFIG` 一份；DESIGN 补 5.1.1 与迁移范围。
- 2026-11-03 Claude：钩子防护——`--printpath` 打印 hooksPath，`--check` 校验、`--fix` 恢复；定位 worktree 会话改共享 hooksPath 的坑。
- 2026-11-03 Claude：能力表拆「memory 读取」表；DESIGN 版本表补 v2 卸载、v3 评审排在 v3 前。
- 2026-11-04 Claude：v3.1——迁移语义与 `--syncall` 护栏；能力表路径固定；README 增换机迁移；DESIGN 版本/废弃表收敛。
- 2026-11-04 Claude：文档重整——README 安装/使用分章、DESIGN 完整历程与图表、交接主体统一为 agent、`--printpath` 全量视图、5 份模板对齐；收窄自动提交记忆，`--suspend` 未给 `--push` 时抑制钩子推送；能力表补 `CreateSession` 的 worktree 落点。
- 2026-11-05 WorkBuddy：压卡沉降一条旧记录；`--suspend --push` 收工并推送前序提交。
- 2026-11-05 Qoder：`--check` / `--fix` / `--probe --live` 通过；能力表 Qoder 行补 `--dryrun` 与实测方法；CONTEXT 清掉本机副本/探测状态；压卡一条旧记录。
- 2026-11-05 WorkBuddy / Claude：v3.2–v3.10 迭代（入口拆分、`--save` 与挡位、删钩子、归档改名、README 落地页化、压卡/接手清单）；全自动方案不采纳；SKILL 正文审计（`--syncall` 条件、`--printpath` 输出、模板路径、边界措辞）；`--check` 增源仓库正文一致性审计（只报告，不自动改）；按 WorkBuddy 审计修正 `--printpath` 用法串，并写明 `--save` 属脚本层、不在 SKILL/HELP 命令表；`--push` 内置 Windows HTTP/1.1 + OpenSSL 回退；DESIGN/README 与 SKILL 口径对齐；`.gitignore` 自动评估/维护入 `--check` / `--fix` / `--suspend`。详细流水见 [COMPACT_BACKUP.md](COMPACT_BACKUP.md)。

- 2026-11-06 Claude：V4 布局落地——README 在根、设计/方案/指导类入 `docs/`、`--doc` 独占增删迁移、`--post` 热交接、`--suspend` 去 ID；本仓库迁移并同步 5 份副本；`--post --new` 加项目目录校验；HELP 的 post 默认值改 `new / next`，坑合并至 10 类，清理 3 个已合并的 worktree 分支；`--post` 实测：`--next` 主目录会话通过，`--new` 落 worktree 判失败（新 worktree 无 PROMPT.md），能力表更新。
- 2026-11-06 Claude：V4 完备测试——`--next` 主目录会话通过；`--new` 落 worktree 判失败（新 worktree 无 PROMPT.md）；`ListSessions` 查询命中正文，SKILL 增按 `title` 过滤；`--suspend --local` 写路径验证；`--gear key=value` 写挡位（非法值不改），改为 `[defaults]` 映射驱动（含 post），SKILL/HELP 增命令与独立小节。
- 2026-11-06 Claude：`--gear` 改为 `[defaults]` 映射驱动（含 post）+ `--gear list`，非法值不改；SKILL/HELP/README/DESIGN/模板/工作区规则同步；文档复核去命令计数、修 PROMPT 锚点与本机挡位值；功能改完必须自测；`--doc` 边界明确（只修迁移链接，不改原有内容；不默认生成 README，仅 GitHub 项目）。
- 2026-11-06 Claude：`--doc` 不再默认生成 README（仅 GitHub remote/用户确认）；dsp-hal-eval 实测非 git 项目零写入，旧 README 引用冲突只报告；发现另一会话从会话日志恢复其 README（5 条旧路径死链），补规则：`--doc` 不重建/还原缺失文档；README/HELP/DESIGN/模板/规则同步；`--doc [--guard | --init]` 拆分，默认 `[defaults].doc=guard`；修 bug 优先结构性根治写入工程约束；跨会话验证通过（371d87f）；guard WARN 汇总修正（根目录多文档/普通死链计入 WARN）；清理死元数据（`.skill-version` date、sync-paths 旧头、config 模板假注释、能力表旧规则）；COMMANDS 作为可选角色，guard 输出 DESIGN/COMMANDS 建议。
- 2026-11-09 Claude：`--probe` 固定清单落地（`assets/PROBE.md`）：S/L1/L2/K 分级、一次计划确认、临时项目隔离与清理、完成定义；每次 live 跑 L2；能力表模板/HELP/COMMANDS/DESIGN/README 同步；Claude 实测 L1/L2 5/5（临时项目，测后清理）；提交 `d76add9`，5 份副本同步。
- 2026-11-09 Claude：修复 `--push` 普通项目支持（安装副本环境推当前目录仓库，源仓库环境推源仓库，保留重试/TLS 回退）；脚本对 `--resume / --suspend / --post / --check / --fix / --probe / --workspace` 提示「由 agent 按 SKILL 执行」；HELP/SKILL/COMMANDS/DESIGN/README 同步执行层分工；临时 bare remote 实测普通项目推送成功、非 git 目录报明确错误、源仓库行为不变；提交 `913431d`，5 份副本同步。
- 2026-11-09 Claude：修正 DESIGN 5 处图问题（悬空节点 `P`、开工误绑 `--doc`、`PROJECT_RULES` 误归 `$AGENT_CONFIG`、`README / COMMANDS` 标签、带文本箭头缺空格）；8 张 Mermaid 图节点引用全局校验通过；提交 `9de3a1f`，5 份副本同步；决定图表检查/修复不纳入 `--doc` / `--check`，保持 guard 权限面与 SKILL 150 行上限。

- 2026-11-10 WorkBuddy：`--probe --live` 按 `assets/PROBE.md` 全项实测（S+L1+L2），L201 5/5、L202 哨兵一致，L103/L104 记 ⛔；临时项目与会话清理干净；能力表更新 6 处、WorkBuddy 必测格无「待测」；PROMPT 锚点改为命令式；`--suspend --push` 收工。

- 2026-11-10 Qoder：`--check` 报 4 条一致性问题（修复计划待批准）；`--probe --live` 全项实测（L201 5/5、L202 哨兵一致、K03 fork 重测），L103/L104 记 ⛔；能力表更新至 Qoder Desktop 0.5.7、Qoder 必测格无「待测」；临时项目已删，4 个测试会话经用户 UI 删除并复验清零；压卡沉降 4 条已完成流水与 1 条最旧交接记录；`--suspend --push` 收工。

- 2026-11-10 cc-haha：确认并修复 Qoder 报的 4 条一致性问题 + 补齐 `--doc [--target DIR]` 签名（SKILL/HELP/COMMANDS/README/DESIGN）；模板锚点改命令式、examples 跨任务规则改工作区根；`--help`/别名一致，`--doc --target`、install/syncall 复验通过。

- 2026-11-10 OpenCode：`--probe --live` S+L1+L2 全项通过（L201 5/5、L202 哨兵一致、K03 fork 独立；L103 cwd=临时项目、L104 session_move）；能力表更新至 OpenChamber 2.5.3 + OpenCode 2.2.0（内置 managed；PATH CLI 2.1.2），OpenCode 必测格无「待测」；临时项目与 3 个测试会话清理，残留 1 条项目元数据；`--fix` 非文档项通过，两条源仓库一致性问题待修。

- 2026-11-10 cc-haha：修复注册表迁移边界（拆分 `resolve_paths` / `migrate_paths_file`，迁移只在 `install.sh` 登记分支；`--printpath` / `--dryrun` 不写；`--syncall` 缺注册表+旧文件报错提示 install）与 `--gear` 读取缺配置报错（`--gear list` 不需配置）；临时 git 仓库实测 5 项、真实仓库回归；SKILL/HELP/COMMANDS/DESIGN 同步；提交 `a186de5`。

- 2026-11-11 ZCode：`--probe --live` 全项（S+L1/L2，L201 5/5、L202 一致、K03 fork 独立）；宿主 3.18.0 跨会话 `SendToSession` / `ReadSession` / `WaitSessions` 可用，推翻旧结论「⛔ 仅子 agent」；L103/L104 记 ⛔；能力表 ZCode 行刷新、无「待测」；临时项目已删，2 个测试会话归档（无删除 API）；压卡搬出 3 条已完成流水与 1 条最旧记录。

- 2026-11-11 cc-haha：瘦身交接卡与验证分级——PROMPT 改指针卡（88→45 行）；resume 必跑 `git status`、其余按需；CONTEXT 去重压缩到 80 行；printpath/syncall 全当前时汇总一行、install dryrun 压缩；临时环境测落后/缺失/空注册表，真实仓库回归。

- 2026-11-12 cc-haha：新增 `assets/CHECK.md` 固定检查清单（C01–C12）；`--check`/`--fix` 按清单输出 `[OK]/[WARN]/[SKIP]`；`--save` 一行摘要、`--syncall` 实际同步汇总；PROMPT 45→26、CONTEXT 80→77（记录 10→7）；实测清单 12 项、save 一行、syncall 2 份汇总。

- 2026-11-12 cc-haha：能力表/工作区规则/AGENTS/模板记录 PowerShell 优先 pwsh 7（绝对路径，不每次探测，5.1 兜底）；实测绝对路径调用返回 7.7.0。

- 2026-11-12 cc-haha：修复文档过时项（README/COMMANDS/DESIGN 日期、README 体检行、DESIGN CHECK.md 资产/完成定义/维护自检）与 `--doc` 措辞；项目文档模板去 skill 专属命令，CHECK 增加 C13 模板通用性；实测 13 项与模板扫描通过。

- 2026-11-12 cc-haha：新增 `--observe` 自动观察记录（`[defaults].observe` 默认 on，`--gear observe=off` 关闭）；写 `$AGENT_CONFIG/OBSERVATIONS.md`；SKILL/HELP/COMMANDS/DESIGN/README/配置模板同步；补测空文件/多行/CRLF/截断/空格路径/非法值与组合参数，修复空文件不建表头与 CRLF/tab 归一化；安装副本回归通过。

- 2026-11-12 cc-haha：AGENTS 收敛为纯入口指针（16→9 行）、PROJECT_RULES 承接工作区根/产物/同主题分目录/$AGENT_CONFIG 路径；新增 `assets/AGENTS.md.tpl`，CHECK C10 改为按模板播种；模板扫描无本机/宿主专属。

- 2026-11-12 cc-haha：`--probe` 清单增 L109（临时 `AGENT_CONFIG` 验证 `--observe` 写入/开关/清理，不写能力表）；下一步删除已完成的「现有项目逐个迁移」条。

- 2026-11-13 cc-haha：多项目执行 `--doc` / `--suspend`（3178 引用清理、uno-online 迁移与解耦并推送 `a95095f`、uno-webgame 标准迁移并删 AGENTS.md、color-duel / dsp-hal-eval 补标记）；发现跨项目链接随迁移失效并手工同步；协议代码未改。

- 2026-12-03 压卡（ZCode 4.1.2 复验）：搬出 3 条最旧交接记录与 7 条「已完成」流水，CONTEXT 由 93 行压到当前状态。
  - 交接记录（2026-11-17 cc-haha）：能力表填表规则接入 `--probe` §5 / CHECK C05 / SKILL `--probe` 完成定义；均指向 `assets/AGENT_CAPABILITIES.md.tpl` 的归属/写法/时效/行规则。
  - 交接记录（2026-11-16 cc-haha）：`plan/` 默认不提交；5 个 git 项目 `.gitignore` 加 `plan/`；PROJECT_RULES / 模板 / CHECK C14 / selftest 增加「plan/ 已忽略」检查。
  - 交接记录（2026-11-13 cc-haha x2）：plan/ 计划产出落地（SKILL 压回 150 行、C14/S08/L110/K05）；新增 `scripts/selftest.sh` 机械回归（40 PASS）并接入 `--save` / `--syncall` 门禁；`--save` 同步失败不再推送；阻断路径（save 无提交、syncall 无副本）实测通过。借鉴 agents-md：PROJECT_RULES/模板增「同一问题两次纠正即停」；OBSERVATIONS 表头增「写具体、同类合并、问题消失删除」；脚本内置表头同步。
  - 已完成流水（2026-11-19）：密钥扫描门禁（`--save` add 前 / `--push` 推送前）+ CHECK C15；selftest 覆盖模式矩阵与不泄露断言（52 PASS）；提交 `07879ac` / `28a6010`。
  - 已完成流水（2026-11-16）：`plan/` 默认不提交；5 个 git 项目 `.gitignore` 加 `plan/`（本仓库已提交，其他项目本地配置）；PROJECT_RULES / 模板 / CHECK C14 / selftest 同步。
  - 已完成流水（2026-11-13）：plan/ 计划产出落地（SKILL 压回 150 行、C14/S08/L110/K05）；新增 `scripts/selftest.sh` 机械回归（40 PASS）并接入 `--save` / `--syncall` 门禁；`--save` 同步失败不再推送；阻断路径实测通过。
  - 已完成流水（2026-11-13）：在 3178 / uno-online / uno-webgame / color-duel / dsp-hal-eval 上执行 `--doc` / `--suspend` 验证；uno-online 完成 V4 迁移并与平台项目双向解耦后推送 `a95095f`；uno-webgame 删除过时 AGENTS.md 并按最新模板重排；3178 侧引用已清理；协议代码未改。
  - 已完成流水（2026-11-12）：`--probe` 清单增 L109（临时 `AGENT_CONFIG` 验证 `--observe` 写入/开关/清理，不写能力表）；删除已完成的「现有项目逐个迁移」下一步。
  - 已完成流水（2026-11-12）：新增 `--observe` 自动观察记录（开关 `[defaults].observe` 默认 on）；AGENTS 收敛为纯指针、补 `assets/AGENTS.md.tpl`、C10 修正；补测修复空文件/CRLF 边界；提交 `d5c1d57` / `62fc12c` / `f6fa360` / `b6885d6`，6 份副本已同步。
  - 已完成流水（2026-11-11 ZCode）：`--probe --live` S+L1/L2 全项（L101 PONG 逐字、L102 建会话、L105/L106、L108、L201 5/5、L202 一致、K03 fork 独立）；L103/L104 记 ⛔；能力表更新至 ZCode 3.18.0、ZCode 必测格无「待测」；临时项目已删，2 个测试会话归档残留。

- 2026-12-03 压卡（Qoder 0.6.1 复验）：搬出 1 条最旧交接记录。
  - 交接记录（2026-11-19 cc-haha）：实现密钥扫描门禁：`--save`（add 前）/ `--push`（推送前）扫 `handoff/*.md`，命中只报文件:行:类型、不打印内容；CHECK 增 C15；selftest 增阻断/不泄露/占位符不误报 + 模式矩阵 fixture（52 PASS）。

- 2026-12-04 压卡（OpenCode 2.8.2 复验）：搬出 1 条最旧交接记录。
  - 交接记录（2026-11-24 OpenCode）：用户调整优先级——Windows 体验维护优先，Ubuntu/Linux 双平台往返降为低优先级；下一步重排为 Windows 回归 / 跨宿主 / ZCode 副本与 cc-haha L110；resume 验证 5/6 副本当前（ZCode 缺失）、doc guard OK；优化计划仍观察；未开工。

- 2026-12-07 压卡（坑计数修复）：搬出 1 条最旧交接记录。
  - 交接记录（2026-11-24 cc-haha）：ZCode 已卸载：从 `sync-paths` 移除副本登记（5 条），能力表保留 3.18.0 历史证据并注明重装后按 `--probe` 复验覆盖；下一步不再追旧副本。

- 2026-12-15 压卡（借鉴 Hindsight 收敛）：搬出 1 条最旧交接记录。
  - 交接记录（2026-11-24 cc-haha）：`--check` C12 改名「probe 待测清零」并注明 🟡 带证据不记 WARN；C13 补「非源仓库默认 SKIP」；DESIGN/README/COMMANDS 的 C 项范围同步到 C01–C15。

- 2026-12-16 压卡（README 美化）：搬出 1 条最旧交接记录。
  - 交接记录（2026-11-25 cc-haha）：交接状态门禁：新增 `check_handoff_state`（PROMPT 新鲜度/限额/未提交/仓库领先），`--save` 提交前与 `--push` 推送前阻断，`--push --dryrun` 供 `--resume` 只读检查；CHECK 增 C16；selftest 70 PASS（含记录数/缺 PROMPT/save precommit/同提交/60s 容差/100 行边界）；真实复验 3178 FAIL、dsp WARN、KM-office OK。

- 2026-12-16 压卡（发布包实现）：搬出 1 条最旧交接记录。
  - 交接记录（2026-12-02 Trae CN）：装机并补宿主识别——`lib.sh` / `install.sh` / `handoff.sh` 支持 `--host trae` 与 `TRAE_USER_DATA_DIR` 自动识别；selftest 增 4 项；能力表补 Trae 行（S+L1/L2，5/5）；文档举例与安装提示同步。

- 2026-12-16 压卡（README 收尾）：搬出 1 条最旧交接记录。
  - 交接记录（2026-12-03 ZCode/Windows）：修复 selftest 在安装副本内递归触发 `--save` 自测（`HANDOFF_SELFTEST_DONE` 守卫；PROMPT 缺失改 SKIP；`--syncall` 非源仓库用例）；7 份副本 selftest 73 PASS / 0 FAIL；Windows 回归与 `--check` C01–C16 通过。

- 2026-12-23 压卡（密钥扫描误报）：搬出 1 条最旧交接记录。
  - 交接记录（2026-12-03 ZCode/cc-haha）：收工交 cc-haha 接力；下一步优先在临时项目验证 cc-haha L110（`plansDirectory` 相对路径）并回填能力表。

- 2026-12-25 压卡（工作区规则收尾）：搬出 1 条最旧交接记录。
  - 2026-12-03 zcode：ZCode 4.1.2 重装后 `--probe --live` 复验（S+L1/L2 5/5、L103/L104 ⛔、L110 协议计划落临时项目 `plan/`、宿主默认 `.zcode/plans/`、K03 fork 独立）；`install.sh` 重新登记（注册表 7 条）；能力表 ZCode 行与计划产出行更新；测试残留 `.zcode/plans` 已删并加入 `.gitignore`。

## 已完成流水（2026-12-25 自 CONTEXT「现在在哪」搬出）

- 2026-12-23：密钥扫描误报修复——`scripts/handoff.sh` 的 `sk-` 正则增加前缀边界（前置字母/数字/`_`/`-` 不命中，独立 `sk-` 仍阻断）；`scripts/selftest.sh` 增 10 条正反用例；selftest 110 PASS / 0 FAIL / 1 SKIP；提交 `b5b7a37`，7 份安装副本同步；KM-office 只读 dryrun 中 `plan/2026-12-08-飞书交互UI取样.md:251` 的密钥误报消失（仍有独立 `prompt-stale`）；能力表 cc-haha `SendSessionMessage` 校正为非同协作组 403。
- 2026-12-16：README 收尾——H1 中文括注改「多 agent 任务接力」；「这是什么」补折叠块「和常见做法的区别（2026-12-16 核实）」（7 个同类仓库链接、共同点、布局/门禁/观察三行差异与适用提示），差异句补「本机返工信号观察」；selftest 100 PASS / 0 FAIL / 1 SKIP；提交 f865254。
- 2026-12-16：发布包——新增 `scripts/release.sh`（从 git tag 构建 tar.gz / zip / SHA256SUMS，注入 `.skill-release`；tag 须指向 HEAD、工作树须干净）；`install.sh` 认发布源（`.skill-version` 记 `version=`、可登记 `sync-paths`，`.skill-release` 不复制进副本）；`handoff.sh` 支持发布源 `--syncall` 与 `--printpath`（源行显示 `vX.Y.Z`）；selftest 100 PASS / 0 FAIL / 1 SKIP；文档与 README 加 Releases 入口；已发布 v0.4.1（tag `v0.4.1`，commit `ca3df5f`，GitHub Release 含 tar.gz / zip / SHA256SUMS，远端下载校验并试装通过）。
- 2026-12-16：README 美化——新增 `assets/readme-banner.svg`（1200×400，轻/稳/准三句 + 收工→卡→接手闭环，卡片列出交接卡四节：现在在哪/下一步/MEMORY 提炼/坑与约束）；首屏去居中标语与 mermaid，亮点补「一个目录」与差异句，不适合补「只想留一张卡、不愿被规定布局」；核实 7 个同类仓库后文案按脚本实际行为写，不称独有。
- 2026-12-15：借鉴 Hindsight 收敛（P1–P5）——卡片证据锚点 / ×N / 推断标记；selftest 增派生文档漂移自测（HELP/CHECK/gear/模板）；密钥扫描扩到带 scope 标记文档 + 卡片不授权；安装副本 `.skill-manifest` 与覆盖前备份到 `$AGENT_CONFIG/backups/`；`--observe R` 返工信号；selftest 91 PASS / 0 FAIL / 1 SKIP；观察点表、文档头日期与工作区 PROJECT_RULES 同步。
- 2026-12-07：修复坑计数盲区（`handoff.sh` / `selftest.sh` 同时接受 `- ` 与 `1. ` 顶层条目）；新增 11 条编号坑 WARN / 10 条编号坑不误报两条 selftest，全量 77 PASS / 0 FAIL / 1 SKIP；Qoder 2 个 probe 测试会话已由用户 UI 删除。
- 2026-12-04：OpenCode `--probe --live` 复验（OpenChamber 2.8.2 + OpenCode 2.4.4，PATH CLI、无 managed runtime）：S+L1/L2 全项通过，L103/L104/L105/L106/L107/L109/L110 均过；`session.status`/`messages.directory` 与 `pwd` 一致（旧滞后修复）；memory 改为 `openchamber_memory` 工具（0 条）；plan agent 会话内计划不落文件、无 `plansDirectory`/默认库，L110 协议写 `plan/`；K03 fork 独立；能力表 OpenCode 6 行更新（含新增计划产出行）。
- 2026-12-03：Qoder 0.6.1（stable dcbbc67）`--probe --live` 复验：S+L1/L2 5/5、K03 fork 独立；L103/L104 ⛔（仅已注册 workspace、无会话切目录）、L110 ⛔（agent 无 `EnterPlanMode`），协议写临时项目 `plan/` 实测通过；能力表 Qoder 行与计划产出行已更新。
- 2026-12-03：ZCode 4.1.2 重装复验（S+L1/L2 5/5、L103/L104 ⛔、L110 协议计划落临时项目 `plan/`、宿主默认计划库 `<项目>/.zcode/plans/`、K03 fork 独立）；`install.sh` 重新登记，注册表 7 条；跨宿主 7 份副本 selftest 全 PASS（73 PASS / 0 FAIL / 3 SKIP）；修复 selftest 在安装副本内递归触发 `--save` 自测（`HANDOFF_SELFTEST_DONE` 守卫，`08c09b8`）；Windows 回归（空格路径、非 git、CRLF、`运行时.bat`、`%APPDATA%`）通过。
- 2026-12-03：cc-haha L110 临时项目实跑通过（计划落 `<临时项目>/plan/<随机名>.md`，默认库无文件，会话存储按 cwd 编码可反查）；能力表 cc-haha 计划产出行 ✅ S08+L110。
- 2026-12-02：Trae CN 宿主识别与安装（`--host trae` / `TRAE_USER_DATA_DIR`；selftest +4；能力表 5/5）。
- 2026-11-25：交接状态门禁 `check_handoff_state`（PROMPT 新鲜度/限额/未提交/领先）接入 `--save` / `--push`；CHECK 增 C16。

## 交接记录搬出（2026-12-28 自 CONTEXT 压卡搬出）

- 2026-12-03 cc-haha：L110 临时项目实跑通过——计划落 `<临时项目>/plan/<随机名>.md`，默认库无文件，会话存储可按 cwd 编码反查；能力表 cc-haha 行更新为 ✅ S08+L110；临时项目已删。

## 交接记录搬出（2026-12-29 自 CONTEXT 压卡搬出）

- 2026-12-23 Claude Code：收紧密钥扫描误报——`check_secrets()` 的 `sk-` 正则加前缀边界，放行 `.ask-doubao-entry-onboarding` 等前缀误报，独立 `sk-` 仍阻断；selftest 110 PASS / 0 FAIL / 1 SKIP；提交 `b5b7a37`；7 份副本同步；KM-office 只读 dryrun 误报消失（仍有独立 `prompt-stale`）；能力表 cc-haha `SendSessionMessage` 校正为非协作组 403。

<!-- multi-agent-task-handoff: scope=handoff -->
