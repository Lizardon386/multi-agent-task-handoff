# multi-agent-task-handoff · 上下文与进展

> 多 agent 任务交接：状态写在 `handoff/`，下一个 agent 读卡接手；本卡只记跨机有用的状态与坑。
> 最近更新：2026-12-23
> 项目目录：`D:\agent_workspace\multi-agent-task-handoff`
> 状态锚点：`git log -1 --oneline`；推 GitHub 前 `gh auth status`
> 验证命令：`git status -sb`；`bash install.sh --dryrun`；`bash scripts/handoff.sh --printpath`；`bash scripts/handoff.sh --syncall --dryrun`

## 文档
> 只列项目文档与阅读对象；交接文档同级，README/docs 用 `../`；不复制正文。

| 文档 | 阅读对象 | 内容 |
|---|---|---|
| [README.md](../README.md) | 使用者 | 这是什么、怎么跑、限制（项目根） |
| [DESIGN.md](../docs/DESIGN.md) | 评审 / 开发 | 摘要、方案、备选、风险、决策 |
| [COMMANDS.md](../docs/COMMANDS.md) | 使用者 | 命令参考：语法、默认值、副作用、错误 |
| [CONTEXT.md](CONTEXT.md) | 接手 agent | 当前状态、下一步、记忆提炼、坑（本文） |
| `PROMPT.md` / [COMPACT_BACKUP.md](COMPACT_BACKUP.md) | 接手 / 追溯 | 自动指针（gitignore）/ 压卡历史 |
| [../SKILL.md](../SKILL.md) / [../assets/HELP.txt](../assets/HELP.txt) | agent / 使用者 | 协议正文 / 完整 `--help` |

## 目标与完成定义
> 目标一句话；完成标准必须可验证，不写过程。

- 目标：V4 协议落地；所有项目统一布局（根 README、`docs/` 设计/方案/指导类、`handoff/` 交接文档）；文档增删迁移只由 `--doc` 执行；`--post` 承担同 agent 热交接；宿主差异由能力表驱动；机械动作由显式命令执行。
- 完成标准（可验证）：`SKILL.md` / `README.md` / `docs/DESIGN.md` 与安装副本一致；命令表与 `--help` 一致；`--check` 无 ⛔；`CONTEXT.md` ≤100 行；根目录若存在项目文档 `.md`，只能是 `README.md`（包文件 `SKILL.md` 除外）；`install.sh --dryrun`、`scripts/handoff.sh --printpath` / `--syncall` 正常。

## 现在在哪
> 只写当前状态与在飞文件；已完成项压缩为结果，逐版本流水搬入 `COMPACT_BACKUP.md`；推送状态以 `git status -sb` 为准。

- 已完成：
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
  - 更早：密钥门禁（C15）、`plan/` 落点（C14）、`--observe`、selftest 建立；详细流水见 `COMPACT_BACKUP.md`。
- 进行中：无。
- 在飞文件（勿动）：无。
- 维护侧优化：selftest 110 PASS / 0 FAIL / 1 SKIP / CHECK C01–C16 / 卡片新鲜度与密钥门禁（handoff + 带 scope 标记文档）/ 副本覆盖前备份（`.skill-manifest` + backups）/ 计划落点 / 观察 R 返工信号；剩余优化项使用率为 0，不实施。

## 下一步
> 只写可执行的 1–3 条；不写愿望或背景。

1. 低优先级：其他宿主升级后按 `--probe` 复验，不复用旧结论；Ubuntu/Linux 双平台往返；`plan/golden-squishing-map.md` 稳定期观察点持续观察（未触发实施）。

## MEMORY 提炼

> 只放会影响下一家的规则/偏好；不复制记忆原文、不写本机路径/会话 ID；没有写「无」。

- 直接维护：改完跑 `scripts/handoff.sh --save`（提交 + 同步 + 推送重试）；任务收工按 `--suspend` 挡位；衍生挡位统一 `--命令 [--模式 ...]`，默认值放 `[defaults].<命令>`，`--gear` 可改，标题/HELP 写全签名。
- 功能改动必须实跑测试（正常/非法/边界/安装副本）；修 skill bug 优先结构性根治（脚本守卫、收敛动作/权限面），不靠记忆或追加规则；不加无谓检查。
- 功能改完跑 `sh scripts/selftest.sh`；`--save` 提交前自动跑，FAIL 不提交；`--syncall` 在首次落后时自测，`--dryrun` 不跑。
- `--probe` 只实测当前宿主；非当前宿主的探测缺口记可选 / 手动或 backlog，不为它启动 GUI 自动化（用户明确授权时实跑）。
- `--doc` 边界：只处理布局/标记/迁移造成的链接；`--guard` 只删 `## 文档` 表失效协议行，其余只报告；不重建/还原缺失文档；默认 `[defaults].doc=guard`；内容创建只走 `--doc --init`（只新增）；不默认生成 README（仅 GitHub remote/用户确认）。
- `--probe --live`：按 `assets/PROBE.md` 固定清单，先出计划、确认一次后跑完 S+L1+L2；L2 未过投递/读回不记 ✅；完成时当前宿主必测格无「待测」。
- `--post --next`：目标 stopped/completed 不自动唤醒；先给手动卡（打开/继续后重投），不把 queued 当已消费。
- 宿主识别：`--printpath` 按环境变量粗分；包装版在能力表 Host/版本区分，协议不写宿主分支。
- 注册表迁移只在 `install.sh` 实际安装并登记时；只读/dryrun 不写；`--gear` 读取/写入需要 `config.toml`，`list` 不需要配置。
- 观察记录：协议命令出现 L2/L3 异常或 R 返工信号且 `[defaults].observe` 未关闭时，跑 `scripts/handoff.sh --observe <L2|L3|R> "<事件>"`；L2/L3 只记 skill 自身缺陷，不记环境故障/宿主限制/用户操作错误；R 记接手首轮因卡片缺项/错误导致的额外追问或返工；开关默认 on。
- 密钥：`--save` / `--push` 扫描 `handoff/*.md` 与带 `scope` 标记文档（根 README、`docs/**`、`plan/**`；无标记不扫），命中即阻断且只报类型与位置；写卡时用 `<TOKEN>`、`${VAR}`、`[REDACTED:<类型>]` 等占位符，不贴真实凭据。
- 优先级：Windows 体验维护优先；Ubuntu/Linux 双平台往返降为低优先级 backlog，Windows 稳定后再做。
- 优化项按证据落地：同类问题 ≥2 次或造成返工才实施；检查项优先留 `CHECK.md`，不预先脚本化；用户明确要求时除外。
- README/封面文案按脚本实际行为写，不写「独有/最/零冲突/自动」等不可验证词；先核实同类再作对比。

## 坑与约束
> 只写会踩的坑与约束；协议级边界见 `SKILL.md` / `../docs/DESIGN.md`，本卡不重复；平时可追加，`--suspend` 时归并，≤10 类。

- 安装/注册表：`install.sh` 只装 HEAD（工作树未提交时副本仍落后）；旧 `.skill-sync-paths` 只在 `install.sh` 实际安装并登记时迁移，`--printpath` / `--dryrun` 只提示，`--syncall` 缺注册表+旧文件报错提示先 install；注册表换机不带，新机器重建。安装副本带 `.skill-manifest`；覆盖前校验本地改动，有改动先备份到 `$AGENT_CONFIG/backups/<skill_id>-<时间戳>/`（不自动清理）；无 manifest 的旧副本首次覆盖也备份一次；`.skill-manifest` 不进安装文件清单校验。
- 安装副本无 `handoff/PROMPT.md`（gitignore）：selftest 的 PROMPT 必需项降为 SKIP；`--save` 的 precommit 自测在 `HANDOFF_SELFTEST_DONE=1` 时跳过，否则副本内 selftest → `--save` → selftest 递归。
- ZCode 计划模式会在会话项目根写 `.zcode/plans/plan-sess_<id>.md`（无配置键）：项目需 `.gitignore` 忽略 `.zcode/`，存量计划按 C14 迁入 `plan/`；协议计划仍由 agent 写 `<项目>/plan/`。
- 能力表/工作区文档：`$AGENT_CONFIG/AGENT_CAPABILITIES.md` 只在不存在时播种；`AGENTS.md` / `PROJECT_RULES.md` 缺失时 `--check` 报 🟡、`--fix` 确认后播种；宿主升级可能改工具集（ZCode 3.18.0→4.1.2、Qoder 0.5.7→0.6.1），投递/读回按表复验，不复用旧结论。Qoder 0.6.1：agent 仅 `ExitPlanMode`（无 `EnterPlanMode`，计划模式由 UI 切换）；测试会话无删除 API，需 UI 手删；cygpath 把 `C:\Users\<用户>` 显示为 `/c/Users/<别名>` 是同一目录。
- 入口/发布：`install.sh` 只安装，诊断/同步用 `scripts/handoff.sh`（Windows `scripts/运行时.bat`），不加运行时子命令；包文件（`SKILL.md`、`scripts/`、`install.sh`、`安装.bat`、`assets/`、`LICENSE`）必须留根；GitHub README 固定在根，不生成 `.github/README.md`。
- 文档：改协议或结构后手动扫 `assets/*.tpl`；命令/挡位文档只写通用机制（键与允许值由 `--gear list` 与 `scripts/lib.sh` 给出）；PROMPT 锚点用 `git log -1 --oneline`；`--doc` 边界与 README 规则见 MEMORY 提炼；审计覆盖参数签名、模板与 examples。
- 跨项目引用：`--doc` 只修本仓链接；其他项目指向被迁移文档的链接会失效（本次 3178→uno-online 已手工同步）。迁移后需手工扫描同工作区引用。
- git：不装钩子；`--commit` 提交协议管理文档；`--push` 在源仓库环境推源仓库、安装副本环境推当前目录仓库，重试 3 次 / 3 秒，只重试网络错误；Windows 再加 HTTP/1.1 + OpenSSL 回退 3 次；未确认推送成功不写「已推送」。
- `--post`：`--new` 的新会话必须绑定当前项目目录，Claude `CreateSession` 落 worktree（2026-11-06 实测）应拒绝，改走主项目 UI 新建 + `--next`；`--next` 先 ID 后 title，按 `title` 过滤唯一命中；`workDir` 必须等于项目目录；工具模糊查询会命中正文。
- 不回到全自动：文件改动无法触发 git（禁止常驻服务）；`--commit` / `--push` 保留；嫌步骤多只能封成一条显式命令。

## 交接记录（只记关键动作，≤10 条）
> 超出先压卡到 `COMPACT_BACKUP.md`；不写日常细节。

- 2026-12-23 Claude Code：收紧密钥扫描误报——`check_secrets()` 的 `sk-` 正则加前缀边界，放行 `.ask-doubao-entry-onboarding` 等前缀误报，独立 `sk-` 仍阻断；selftest 110 PASS / 0 FAIL / 1 SKIP；提交 `b5b7a37`；7 份副本同步；KM-office 只读 dryrun 误报消失（仍有独立 `prompt-stale`）；能力表 cc-haha `SendSessionMessage` 校正为非协作组 403。
- 2026-12-16 OpenCode：README 收尾——中文括注改为「多 agent 任务接力」；补折叠的「和常见做法的区别（2026-12-16 核实）」（7 个同类仓库链接、共同点、布局/门禁/观察三行对比与适用提示）；提交 `f865254`。
- 2026-12-16 OpenCode：发布包实现——`scripts/release.sh`（tag 唯一版本源，tar.gz / zip / SHA256SUMS + `.skill-release`）；`install.sh` 发布源识别（记 version、可登记）；`handoff.sh` 发布源 `--syncall` / `--printpath`；selftest 100 PASS / 0 FAIL / 1 SKIP；文档与 README 同步；提交 `63b5b3f`；发布 v0.4.1（tag `v0.4.1`，commit `ca3df5f`），远端下载校验与试装通过。
- 2026-12-16 OpenCode：README 美化与封面定稿——新增 `assets/readme-banner.svg`（1200×400，轻/稳/准三句，右侧收工→交接卡四节（现在在哪/下一步/MEMORY 提炼/坑与约束）→接手）；首屏去居中标语与 mermaid、亮点补「一个目录」与差异句；核实 7 个同类仓库（门禁/密钥/自测/实测有对标，固定目录布局+迁移与返工信号未见）后改写文案；提交 `ed27f5d` / `ea79fde` / `0736fc9`（封面加宽卡片留白）。
- 2026-12-15 OpenCode：借鉴 Hindsight 收敛（P1 卡片证据锚点/×N/推断标记；P2 selftest 派生文档漂移自测；P3 密钥扫描扩面到带 scope 标记文档 + 卡片不授权；P4 安装副本 `.skill-manifest` 与覆盖前备份；P5 `--observe R` 返工信号）；selftest 91 PASS / 0 FAIL / 1 SKIP；文档同步 SKILL/README/DESIGN/COMMANDS/CHECK/HELP/PROBE/templates；安装副本内 selftest 复验补修 `install.sh` 非 git 源/校验排除 `.skill-manifest`（`b9089d4`）；观察点表/文档头日期/PROJECT_RULES 同步。
- 2026-12-07 OpenCode：修复坑计数盲区——`scripts/handoff.sh` / `scripts/selftest.sh` 的「坑与约束」计数同时接受 `- ` 与 `1. ` 顶层条目；新增 11 条编号坑 WARN / 10 条编号坑不误报两条 selftest；全量 77 PASS / 0 FAIL / 1 SKIP；提交 `8d4a4b8`；Qoder 2 个 probe 测试会话已由用户 UI 删除（`17cd1f2`）。
- 2026-12-04 OpenCode：`--probe --live` 复验（OpenChamber 2.8.2 + OpenCode 2.4.4，PATH CLI、无 managed runtime）——S+L1/L2 全项通过；`session.status`/`messages.directory` 与 `pwd` 一致；memory 改为 `openchamber_memory`（0 条）；plan agent 会话内、无 `plansDirectory`/默认库，L110 协议写 `plan/`；K03 fork 独立；能力表 OpenCode 6 行更新（含计划产出行）；5 个测试会话与临时项目已清。
- 2026-12-03 Qoder：0.6.1 升级后 `--probe --live` 复验——S+L1/L2 5/5、K03 fork 独立；L103/L104 ⛔（仅已注册 workspace、无会话切目录）；L110 ⛔（agent 无 `EnterPlanMode`），协议写临时项目 `plan/` 实测通过；能力表 Qoder 行与计划产出行更新；2 个测试会话已由用户在 UI 删除。
- 2026-12-03 cc-haha：L110 临时项目实跑通过——计划落 `<临时项目>/plan/<随机名>.md`，默认库无文件，会话存储可按 cwd 编码反查；能力表 cc-haha 行更新为 ✅ S08+L110；临时项目已删。
- 2026-12-03 zcode：ZCode 4.1.2 重装后 `--probe --live` 复验（S+L1/L2 5/5、L103/L104 ⛔、L110 协议计划落临时项目 `plan/`、宿主默认 `.zcode/plans/`、K03 fork 独立）；`install.sh` 重新登记（注册表 7 条）；能力表 ZCode 行与计划产出行更新；测试残留 `.zcode/plans` 已删并加入 `.gitignore`。
<!-- multi-agent-task-handoff: scope=handoff -->
