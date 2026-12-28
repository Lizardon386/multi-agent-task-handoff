# multi-agent-task-handoff · 命令参考

> 面向使用者和 agent：逐命令说明语法、默认值、执行方式、行为边界和常见错误。
> 终端脚本写法：bash scripts/handoff.sh <命令>（Windows 用 scripts\运行时.bat <命令>）。
> 最近更新：2026-12-28

## 文档

| 文档 | 阅读对象 | 内容 |
|---|---|---|
| [README.md](../README.md) | 使用者 | 这是什么、怎么跑、限制 |
| [DESIGN.md](DESIGN.md) | 评审 / 开发 | 摘要、方案、备选、风险、决策 |
| [COMMANDS.md](COMMANDS.md) | 使用者 | 命令参考（本文） |
| [CONTEXT.md](../handoff/CONTEXT.md) | 接手 agent | 完整文档表、当前状态、下一步、记忆提炼、坑 |

完整文档表（含 PROMPT、SKILL、HELP、压卡备份）见 [CONTEXT.md](../handoff/CONTEXT.md)。

## 命令索引

> 脚本层直接支持 `--printpath` / `--doc` / `--syncall` / `--push` / `--save` / `--gear` / `--observe`；`--resume` / `--suspend` / `--post` / `--check` / `--fix` / `--probe` / `--workspace` 由 agent 按 SKILL 执行；`--probe` 的固定清单见 `assets/PROBE.md`。

「执行方式」说明在聊天里发给 agent 的参数由谁处理；传给 `handoff.sh` 只支持脚本层命令，传 agent 层命令会被脚本拒绝并打印用法。

| 命令 | 执行方式 | 用途 | 默认值 / 挡位 |
|---|---|---|---|
| `--resume` | agent | 接手：读 PROMPT → CONTEXT，核锚点、跑验证 | 不写命令时默认 |
| `--suspend [--local \| --commit \| --push]` | agent（内部调脚本 `--push`） | 收工：压卡、写 CONTEXT、生成 PROMPT、对齐副本 | `[defaults].suspend`，默认 `local` |
| `--post <message> [--new \| --next <ID \| 会话名>]` | agent | 热交接：把消息投给另一个会话 | `[defaults].post`，默认 `new` |
| `--doc [--guard \| --init] [--target DIR]` | 混合（guard 脚本跑，迁移与 init 由 agent 做） | 文档整理：布局、标记、迁移；guard 维护/删失效行，init 只新增 | `[defaults].doc`，默认 `guard` |
| `--observe <L2\|L3\|R> <事件>` | 脚本 | 记录一条 skill 使用观察 | `[defaults].observe`，默认 `on` |
| `--save [--all] [-m MSG] [--retries N] [--delay S]` | 脚本（仅源仓库） | 提交前查卡/密钥/自测，通过后提交、同步副本、推送 | 提交已跟踪修改 |
| `--push [--dryrun] [--retries N] [--delay S]` | 脚本 | 推送前查卡与密钥后推送；`--dryrun` 只查不推 | — |
| `--syncall [--dryrun]` | 脚本（源仓库/发布源） | 把安装副本对齐到源仓库 HEAD / 发布源 commit | 只补落后副本 |
| `--check` | agent | 按 `assets/CHECK.md` C01–C16 只读体检 | — |
| `--fix` | agent | 同一清单 + 修可修项 | — |
| `--probe [--static \| --live]` | agent | 摸底宿主能力并更新能力表 | `[defaults].probe`，默认 `static` |
| `--printpath [--host NAME \| --target DIR]` | 脚本 | 只读路径诊断 | — |
| `--gear <key>[=<值>] \| --gear list` | 脚本 | 读写 `config.toml` 的 `[defaults]` 挡位 | 见下文 |
| `--workspace <PATH> [--nosave]` | agent（随命令附加） | 指定工作区根，默认写回配置 | — |
| `--help` | 脚本 / agent | 输出帮助（脚本直接打印内置用法） | — |

## --resume

- 语法：`--resume`，无参数；不写命令时默认也是它。
- 行为：读 `handoff/PROMPT.md` → `handoff/CONTEXT.md` → 跨任务规则；核对 cwd 与项目目录、HEAD/工作树/副本锚点；验证分级：必跑 `git status -sb` 和 `scripts/handoff.sh --push --dryrun`（只读），FAIL/WARN 先报告；汇报状态、下一步、阻塞。
- 按需标准：锚点不可核对（非命令式 / 无上次 HEAD / 与当前 HEAD 不符）或副本无法确认（非本次收工、行为异常、点名宿主、超 30 天 / 版本变化）→ `--printpath` + `--syncall --dryrun`；文档动过（`--doc` / 迁移 / 布局变更）→ `--doc --guard`；用户明确要求 → 对应命令；未跑项在汇报中注明。
- 边界：只读；不写卡、不迁移文档、不动 git；冲突以 CONTEXT 为准。
- 常见错误：cwd 与项目目录不一致、PROMPT 缺失或锚点过期、验证命令失败；先报告，不静默按过期状态开工。

## --suspend [--local | --commit | --push]

- 语法：`--suspend`，可选一个挡位。
- 默认：`[defaults].suspend`；未配置按 `local`。
- 挡位：
  - `--local`：写 CONTEXT/PROMPT、按需压卡，不操作 git。
  - `--commit`：额外提交协议管理文档（`handoff/` 与带标记文档及其移动/删除）。
  - `--push`：隐含 commit，提交后推送；普通项目在项目目录运行安装副本的 `scripts/handoff.sh --push`（推当前目录仓库），源仓库环境推源仓库；网络错误重试 3 次 / 3 秒，Windows 再加 HTTP/1.1 + OpenSSL 回退 3 次。
- 行为：必要时压卡；覆盖 `handoff/PROMPT.md`（瘦身指针卡，已决策 / 勿动 / 坑在 CONTEXT）；`--commit` / `--push` 前先跑 `scripts/handoff.sh --push --dryrun`，FAIL 先补写 PROMPT/压卡再提交；源仓库收工末尾跑 `scripts/handoff.sh --syncall` 对齐安装副本。
- 边界：默认不操作 git；不装钩子；安装副本跳过 syncall；未确认推送成功不写「已推送」。
- 常见错误：CONTEXT 缺失、推送认证失败/非快进、从安装副本或普通非 git 目录跑 `--syncall`（只允许源仓库或发布包解压目录）；保留本地提交并报告。

## --post <message> [--new | --next <ID | 会话名>]

- 语法：`--post "<message>"`，必须给 message；目标二选一。
- 默认：`[defaults].post`；`new` 或 `next`。配成 `next` 但没给目标时停下问。
- `--new`：新建会话后投递；新会话必须绑定当前项目目录。落 worktree / fork 视为失败；已知会落 worktree 的宿主（如 Claude Code）应改走 UI 新建 + `--next`。
- `--next <ID | 会话名>`：投给已有会话；先按 ID 精确匹配，再按标题匹配；有会话列表工具就直接查，必须按返回项的 `title` 过滤后再判唯一；目标会话的 `workDir` 必须等于项目目录。
- 状态检查：解析到目标后先查会话状态；stopped/completed 且宿主不会自动唤醒时给手动卡（打开/继续目标会话后再投递），不把消息盲目入队。
- 边界：只投消息；不写卡、不改文档、不动 git；报告实际结果，不伪造成功。
- 常见错误：message 为空、目标会话不存在/不唯一、workDir 不一致、宿主不支持跨会话；停下报告或给替代。

## --doc [--guard | --init] [--target DIR]

- 语法：`--doc [--target DIR]`，可选一个挡位。
- 默认：`[defaults].doc`；未配置按 `guard`。
- `--guard`：维护已有文档；检查缺失角色、被引用文档、README 引用、标记、`docs/` / `handoff/` / `plan/` 的布局和链接；删除 `## 文档` 表中指向缺失协议角色的整行；其余输出 `OK` / `WARN` / `SUGGEST`，只报告；不新增、不还原、不改正文。
- `--init`：只新增缺失文档，先出清单并确认：
  - `CONTEXT.md`：必生成。
  - `README.md`：仅 GitHub 项目（`git remote -v` 指向 GitHub）或用户明确要发布到 GitHub 时生成。
  - `DESIGN.md`：仅在有设计取舍且用户确认时生成；`--guard` 检出设计/方案类文档时会建议。
  - `COMMANDS.md`：仅在用户明确要求时生成；`--guard` 检出 CLI/多命令迹象时会建议。
  - `PLAN.md` 等计划文件：不生成；计划由宿主计划模式或 agent 按 `plan/` 约定产出，`--doc` 只负责归位与补标记。
  - 一律从模板创建；不从会话记录、历史副本或备份还原。
- 行为：布局整理、角色迁移、补标记、只修迁移造成的链接；内容增删迁移只由 `--doc` 执行。终端直接跑 `scripts/handoff.sh --doc --init` 时，脚本只打印提示并退出，不创建文档；内容创建由 agent 按下述规则执行。
- 宿主计划库迁移：`--guard` 挡位同样执行，且作为动作清单逐批确认的例外：按能力表「计划产出」的归属判定列候选，归属明确、非最近 10 分钟修改、非当前会话正在使用的文件直接迁入 `plan/` 并补 `scope=plan`，不逐项确认；仅同名冲突、归属不明、跨项目候选或权限失败时停下请示。不覆盖，不改源文件内容（跨文件系统复制并校验后再删源）。`plan/` 目录内已有文件缺标记仍列入动作清单确认后补标记。
- 边界：`--guard` 只改 `## 文档` 表（删失效协议行）；正文/历史/项目内容死链只报告；冲突停，不覆盖、不改名、不合并。
- 常见错误：目标已存在且非本协议生成、角色有多份候选、判不准分类；出选择题，未选不动。

## --check

- 语法：`--check`，无参数。
- 行为：按 `assets/CHECK.md` 固定清单逐项执行（C01–C16），逐项输出 `[OK]/[WARN]/[SKIP]`；只读。
- 边界：不改文件；缺 README/DESIGN 只提示 `--doc`；文档整理项只报告；非源仓库跳过 C11。
- 常见错误：漏项（每项必须有状态）；把 `--check` 当迁移工具。

## --fix

- 语法：`--fix`，无参数。
- 行为：先跑同一清单，只修 C01/C04/C07/C10 标记「可修」的项。
- 边界：文档布局/分类/标记/链接/文档表只报告「需跑 `--doc`」；不创建、不删除、不移动、不改链；默认不提交。
- 常见错误：把 `--fix` 当文档整理用；它不会迁移旧布局。

## --probe [--static | --live]

- 语法：`--probe`，可选一个挡位。
- 默认：`[defaults].probe`；未配置按 `static`。
- 清单：读取 skill 安装目录的 `assets/PROBE.md`，按 P 项执行；static 只填 S 项。
- `--live`：先输出完整计划（P 项、副作用、清理、将写的能力表格），确认一次后跑完全部适用项，仅计划外副作用停下。
- L1 只证通道可达；L2 用临时项目真实投递指针，目标读 PROMPT/CONTEXT 后回报项目目录、锚点、下一步、勿动、MEMORY 提炼 5 项并核对；每次 live 都跑 L2。
- 清理：删除临时项目/测试会话，删不掉只报告残留；不写真实会话 ID/凭据。
- 行为：就地更新 `$AGENT_CONFIG/AGENT_CAPABILITIES.md`；写表按 `assets/AGENT_CAPABILITIES.md.tpl` 的填表规则（单事实单主表、P ID + 日期、无运行时排障）。
- 完成：当前宿主必测格无「待测」，缺失/策略阻止记 ⛔/🟡 + 证据；未安装宿主整行可留「待测」。
- 常见错误：把 L1（PONG）当 L2；把「建会话成功」当「投递成功」；落 worktree 记 🟡/⛔；把工具缺失留在「待测」。

## --printpath [--host NAME | --target DIR]

- 语法：`--printpath`，可选显式宿主或安装目录。
- 行为：只读表格输出配置目录、配置文件、工作区根及来源、能力表日期、安装注册表、源仓库（有发布版本时带 `vX.Y.Z`）、宿主识别来源、当前安装副本和全部副本的路径/commit；宿主识别按环境变量粗分，包装版（如 cc-haha）需在能力表 Host/版本区分；注册表缺失且检测到旧 `.skill-sync-paths` 时只提示，不迁移。源仓库是 git 仓库时对照 HEAD，是发布包解压目录（有 `.skill-release`）时对照其中的 commit；在安装副本内运行时，源仓库路径失效则取 `.skill-version` 记录的 commit/version。
- 边界：不写文件、不生成缓存；`--host` / `--target` 只用于显式指定。
- 常见错误：把路径诊断当安装/修复命令；它只读。

## --gear <key>[=<值>] | --gear list

- 语法：`--gear suspend` / `--gear probe` / `--gear post` / `--gear doc` 读取；`--gear <key>=<值>` 写入；`--gear list` 列出键、默认值与允许值。
- 允许值：`suspend=local|commit|push`、`probe=static|live`、`post=new|next`、`doc=guard|init`、`observe=on|off`。
- 行为：只改 `config.toml` 的 `[defaults]`；键不存在时插在 `[defaults]` 后。
- 配置：读取/写入需要 `config.toml`，缺失报错；`--gear list` 不需要配置。
- 边界：值/键不在白名单时报错且不修改文件；配置文件不存在时报错，不自动创建。
- 常见错误：拼错键/值、在未安装配置的机器上直接写；先跑 `install.sh` 或 `--gear list`。

## --observe <L2|L3|R> <事件>

- 语法：`--observe L2 "<事件>"`，等级只支持 `L2` / `L3` / `R`；R 为交接返工信号（接手首轮因卡片缺项/错误额外追问、回看会话或返工）。
- 行为：读取 `[defaults].observe`（缺省 `on`）；`on` 时追加一行到 `$AGENT_CONFIG/OBSERVATIONS.md`（不存在则建表头；已有文件不改写表头）；`off` 时跳过。
- 触发：协议命令（`--resume` / `--suspend` / `--check` / `--fix` / `--post` / `--probe`）出现 L2/L3 异常或 R 返工信号时由 agent 调用；不装钩子、不自动采集。
- 边界：L2/L3 只记 skill 自身缺陷/异常，不记环境故障、宿主限制或用户操作错误；R 只记交接返工信号（正常按需读文档不算）；不记完整路径、会话 ID、凭据。
- 常见错误：等级写成 L1/L4、事件为空、把普通 WARN 当 L2；按 SKILL 的等级定义判断。

## --save [--all] [-m MSG] [--retries N] [--delay S]

- 语法：`--save [--all] [-m MSG] [--retries N] [--delay S]`；脚本层命令，必须在源仓库运行。
- 默认：只提交已跟踪修改（`git add -u`）；默认提交说明为 `chore: autosave <日期时间>`，`-m MSG` 可指定；重试次数与间隔透传给 `--push`。
- 行为：无改动时直接退出；有改动时先检查卡片新鲜度与限额，再扫描协议文档（`handoff/*.md` 与带 `scope` 标记文档）密钥，再跑 `scripts/selftest.sh`；任一 FAIL 不暂存、不提交。通过后 `git add`、提交、调用 `--syncall` 同步副本（此时跳过重复自测），最后调用 `--push` 推送。
- 边界：同步失败则不推送，提交留在本地；`--syncall` 同步副本覆盖前有本地改动会先备份到 `$AGENT_CONFIG/backups/`；只支持源仓库 git 提交，不受理非 git 目录。
- 常见错误：非源仓库运行报错、selftest FAIL（先修）、`sync-paths` 缺失、无上游分支或推送认证失败（提交已留本地，处理后可单独重跑 `--push`）。

## --push [--dryrun] [--retries N] [--delay S]

- 语法：`--push [--dryrun] [--retries N] [--delay S]`；脚本层命令。
- 目标：脚本所在目录是 git 仓库（源仓库）时推源仓库当前分支；脚本所在目录不是 git 仓库（安装副本环境）时推当前工作目录（cwd）所在的 git 仓库——普通项目须先进入项目目录再运行安装副本的脚本。
- 行为：推送前检查 handoff 卡片新鲜度、限额与提交一致性，并扫描协议文档（`handoff/*.md` 与带 `scope` 标记文档）密钥；任一 FAIL 不推送。
- `--dryrun`：只检查、不推送，不要求上游；非 git 项目也可用（只检查卡片与密钥）。
- 边界：上游缺失仍报错（dryrun 除外）；只重试网络错误；认证/非快进立即失败。
- 常见错误：PROMPT 早于 CONTEXT、CONTEXT 未提交、卡片超限；先 `--suspend` 重建/压卡。

## --syncall [--dryrun]

- 语法：`--syncall [--dryrun]`；脚本层命令。
- 行为：按 `$AGENT_CONFIG/sync-paths` 逐份把安装副本对齐到源仓库当前 HEAD（发布包解压目录则对齐其中 `.skill-release` 记录的 commit）；只补 `.skill-version` 里 commit 落后的副本，已一致的跳过。第一次遇到落后副本时先跑一次 `scripts/selftest.sh`，自测不过则不开始同步；随后逐份整体重装，覆盖前由安装器校验本地改动并备份到 `$AGENT_CONFIG/backups/`（不自动清理备份）。
- `--dryrun`：只打印需更新的副本路径与 `旧 commit -> 新 commit`，不跑自测、不改任何文件。
- 边界：只能从源仓库（含 `.git`）或带 `.skill-release` 的发布包解压目录运行；在安装副本或普通项目目录运行会直接报错退出（防止把副本同步成 `commit=unknown`）。缺 `sync-paths` 或检测到旧 `.skill-sync-paths` 时提示先跑 `install.sh`；`--dryrun` 同样要求从源仓库或发布源运行。父目录不存在的注册项会提示跳过。
- 常见错误：非源仓库运行报错、`sync-paths` 缺失、selftest FAIL（先修再重跑）、某份同步失败（脚本最后非零退出并打印手动安装命令，其余成功份不受影响）。

## --workspace <PATH> [--nosave]

- 语法：`--workspace "D:/agent_workspace"`，可搭配一个命令；`--nosave` 只本次生效。
- 行为：设置工作区根；默认写回 `[paths].workspace`。
- 边界：工作区根只是项目目录的容器，不是写入目标；路径含空格必须加引号。
- 常见错误：把项目目录当工作区根；只想本次生效却忘了 `--nosave`。

## --help

- 语法：`--help`，单独使用。
- 行为：输出 `assets/HELP.txt` 的速查表；找不到时输出 SKILL 的用法表和边界。
- 边界：不替代本参考；详细语法和示例以本文为准。

## 默认值与配置

| 键 | 默认 | 允许值 | 说明 |
|---|---|---|---|
| `[paths].workspace` | `$HOME/agent_workspace` | 路径 | 工作区根；项目目录的容器 |
| `[defaults].suspend` | `local` | `local` / `commit` / `push` | `--suspend` 默认挡位 |
| `[defaults].probe` | `static` | `static` / `live` | `--probe` 默认挡位 |
| `[defaults].post` | `new` | `new` / `next` | `--post` 默认目标模式 |
| `[defaults].doc` | `guard` | `guard` / `init` | `--doc` 默认挡位 |
| `[defaults].observe` | `on` | `on` / `off` | 观察记录开关 |

配置只解析简单 `key = "value"`；不 `source`，不依赖 Python。

<!-- multi-agent-task-handoff: scope=docs -->
