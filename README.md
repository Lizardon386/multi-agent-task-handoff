<p align="center">
  <img src="assets/readme-banner.svg" alt="multi-agent-task-handoff：换 agent、换宿主、换个会话，不用从头讲，接着干。轻：仅依赖 shell，无服务无钩子，仅显式运行，接手只读两张卡；稳：模板规范、结构稳定，单写者，冲突就停不覆盖，带密钥就拦；准：16 项体检能查能修，收工提炼宿主记忆，踩过的坑不再犯。右侧卡片列出交接卡四节：现在在哪、下一步、MEMORY 提炼、坑与约束。" width="100%">
</p>

# multi-agent-task-handoff（多 agent 任务接力）

<p align="center">
  <img src="https://img.shields.io/badge/license-MIT-blue?style=flat-square" alt="License: MIT">
  <img src="https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-blue?style=flat-square" alt="Platform: Windows, macOS, Linux">
  <img src="https://img.shields.io/badge/runtime-POSIX%20shell%20%C2%B7%20git%20%E5%8F%AF%E9%80%89-lightgrey?style=flat-square" alt="Runtime: POSIX shell, git optional">
</p>

[这是什么](#这是什么) · [快速开始](#快速开始) · [常用场景](#常用场景) · [边界与注意事项](#边界与注意事项) · [常见问题](#常见问题)

> 本文件是项目根 `README.md`；GitHub 首页直接显示它，不生成副本。最近更新：2026-12-16。

## 这是什么

agent 的上下文是易失的。换一个 agent、换一个宿主、隔一天回来，上一个 agent 想过什么、试过什么、卡在哪，全都没了；通常只能翻聊天记录，或者靠人复述。

这个 skill 只做一件事：**把“现在到哪了”写成一份任何 agent 都能读的文件**，放在项目目录的 `handoff/` 里。下一位进来，读它，就能接着干。

- **零运行时**：不装钩子、不起后台服务、不内嵌模型调用；git 可选。
- **文件即协议**：状态写在项目目录里，任何 agent 读文件即可接手，不复制聊天历史。
- **一个目录**：README 在根、`docs/` 放设计与方案、`plan/` 放计划产出、`handoff/` 放交接文档；旧布局由 `--doc` 迁移，冲突就停。
- **跨宿主**：装到各宿主的 skills 目录；宿主差异由能力表和 `--probe` 实测驱动，协议正文不写宿主分支。
- **可检查**：接手先核锚点（目录、HEAD、工作树、副本）；`--check` 按 C01–C16 体检；提交与推送前有密钥扫描、卡片新鲜度门禁和自测，不过就提交不上去。

写一份 Markdown 交接卡本身并不新鲜；这里多做的是把**项目文档布局与旧项目迁移**、**提交前检查**和**本机返工信号观察**一并纳入同一套协议。

<details>
<summary>和常见做法的区别（2026-12-16 核实）</summary>

2026-12-16 抽查了 GitHub 上 7 个同类仓库：[cross-agent-handoff](https://github.com/kristianrolando/cross-agent-handoff)、[claude-code-handoff-skill](https://github.com/ostikwhy-blip/claude-code-handoff-skill)、[agent-handoff](https://github.com/Camji55/agent-handoff)、[context-os](https://github.com/pokhrelboss/context-os)、[agenthandoff](https://github.com/srinixrao/agenthandoff)、[handoff](https://github.com/YourAKShaw/handoff)、[sync-context](https://github.com/yutaoshao/agent-skills)。共同点已经不少：一份 Markdown 交接文件、跨 agent 读取、靠项目工作树续接而不搬聊天记录；有的还带写入核对、CI、可选 pre-commit hook、密钥扫描或 hook 自动快照。下面只列这次抽查里本项目额外纳入协议的做法——是设计取舍，不是优劣判断；依据是各仓库的公开文档与文件树，未逐一部署实测。

| 本项目做法 | 这 7 个仓库的做法（抽查所见） |
|---|---|
| 固定整套项目布局：根 `README.md`、`docs/`、`plan/`、`handoff/` 与 scope 标记；旧布局、宿主默认计划库由 `--doc` 迁移，冲突就停 | 交接文件/目录各选各的约定（根 `HANDOFF.md`、`.handoff/CONTEXT.md`、`.context/`、`CONTEXT.md` + `context/`）；未见整套布局、scope 标记与迁移约定 |
| 门禁不装钩子，放在显式命令里：`--save` / `--push` 提交与推送前跑密钥扫描、卡片新鲜度检查与自测，不过就拦 | 有写入核对、validate/CI、可选 pre-commit hook、密钥扫描等（如 sync-context 可用可选 pre-commit hook 拦提交，context-os 带密钥检查） |
| 机器级观察 `--observe`：协议命令出现 L2/L3 异常或 R 返工信号时追加到本机 `OBSERVATIONS.md`，`--gear observe=off` 可关 | 未见等价的本机返工信号观察机制 |

如果你已有自己的文档布局约定、偏好自适应现有文件的工具，这类项目可能更合适；本项目把整套布局一起纳入协议。

</details>

适合：一个任务会跨越多个 agent 实例，或要在不同宿主之间转手；需要留下“为什么这么定、下一步做什么、哪些别动”；想让交接可检查、可迁移，而不是靠记忆。

不适合：纯问答、一次性脚本；已经有完善工单/项目管理流程，且不需要 agent 读上下文的场景；只想保留一张交接卡、不愿被规定文档布局的项目。

## 快速开始

```bash
git clone https://github.com/Lizardon386/multi-agent-task-handoff.git
cd multi-agent-task-handoff
bash install.sh --dryrun     # 确认安装目标，不写文件
bash install.sh              # 只装当前宿主
```

Windows 双击 `安装.bat`；macOS / Linux 需要 bash，git 可选。没有 git 时从 [Releases](https://github.com/Lizardon386/multi-agent-task-handoff/releases) 下载 `tar.gz` 或 `zip`，解压后运行 `bash install.sh`。

> [!TIP]
> 先跑 `--dryrun` 看清安装目标再装；识别不出宿主时用 `--host` 指定。

装好之后三步：

1. **建档**：在项目里说「建档」或跑 `/multi-agent-task-handoff --doc --init`，生成 `handoff/CONTEXT.md`。
2. **收工**：说「收工」或 `--suspend`，写卡并生成 `handoff/PROMPT.md`。
3. **接手**：下次（或换 agent）说「接手」或 `--resume`。

之后不用记命令，自然语言即可；`--check` 用于体检，`--printpath` 用于排查路径。

> [!NOTE]
> 旧项目先跑 `--doc` 整理布局；没有 `handoff/` 不会自动创建。

### 让 agent 装

把仓库地址交给 agent，由它执行安装：

```text
克隆 https://github.com/Lizardon386/multi-agent-task-handoff，
先跑 install.sh --dryrun 确认安装目标，再跑 install.sh 只装当前宿主；识别不出宿主就用 --host 指定。
```

agent 会把 skill 安装到当前宿主的 `skills/multi-agent-task-handoff`，把目标登记到 `$AGENT_CONFIG/sync-paths`；首次安装还会创建 `config.toml` 和能力表模板。

<details>
<summary>多宿主、平台入口与同步</summary>

| 平台 | 入口 | 说明 |
|---|---|---|
| Windows | 双击 `安装.bat` | 自动找 git/bash 并调用 `install.sh`；识别不出宿主时提示选择 |
| Windows（终端） | `bash install.sh` | 在 Git Bash 里执行；诊断/同步用 `scripts\运行时.bat` |
| macOS / Linux | `bash install.sh` | 需要 bash；git 可选 |

需要安装到多个宿主时，对每个宿主各执行一次 `--host` 安装；从源仓库收工时 `--suspend` 会跑 `scripts/handoff.sh --syncall` 对齐各副本（安装副本没有 HEAD，跳过），幂等，可随时手动重跑。

</details>

## 常用场景

触发方式：斜杠命令 `/multi-agent-task-handoff <参数>`；skill 工具里直接说「接手 / 收工 / 修复」；都不支持时把 `SKILL.md` 的路径交给 agent，让它按文件协议执行。参数可省略（默认 `--resume`），完整列表见 `--help`。

| 场景 | 说法 / 命令 | 会发生什么 |
|---|---|---|
| 新任务开工 | `--doc [--guard \| --init] [--target DIR]` | 默认 `guard` 维护已有文档；`--init` 只新增缺失 CONTEXT（README 仅 GitHub 项目或确认时生成）；布局、标记、迁移链接由 `--doc` 处理 |
| 接手别人的任务 | `接手` / `--resume` | 读 PROMPT → CONTEXT，核锚点；必跑 `git status`，其余验证按需 |
| 本轮收工 | `收工` / `--suspend [--local \| --commit \| --push]` | 按需压卡、写 CONTEXT、覆盖 PROMPT；源仓库末尾对齐副本；`--push` 推送当前仓库 |
| 热交接给另一个会话 | `--post "<内容>" [--new \| --next <ID \| 会话名>]` | 只投消息，不写卡、不动 git |
| 体检 / 修复 | `--check` / `--fix` | 按 `assets/CHECK.md` 的 C01–C16 只读检查；`--fix` 只修可修项，文档整理交给 `--doc` |
| 摸底宿主能力 | `--probe [--static \| --live]` | 按 `assets/PROBE.md` 实测并更新能力表；`--live` 先出计划、确认一次后跑完 L1+L2，测后清理 |
| 路径诊断 | `--printpath [--host NAME \| --target DIR]` | 只读输出配置、工作区、能力表、源仓库、宿主与全部副本的状态 |
| 改默认挡位 | `--gear <key>=<值>` / `--gear list` | 读写 `config.toml` 的 `[defaults]`，非法值不改文件 |

一次只用一个命令；`--suspend` / `--probe` / `--post` / `--doc` 的默认值读 `[defaults]`，`--gear` 可改，显式参数覆盖。语法、默认值、副作用与错误见 [docs/COMMANDS.md](docs/COMMANDS.md)，协议正文见 [SKILL.md](SKILL.md)。

## 交接卡长什么样

```text
<项目目录>/
├─ README.md          # 项目说明；scope=root
├─ docs/              # 设计/方案/指导类；scope=docs
├─ plan/              # 计划产出；scope=plan（宿主 plan mode / agent 手写）
└─ handoff/           # 交接文档；scope=handoff
   ├─ CONTEXT.md      # 交接卡：状态、下一步、记忆提炼、坑、记录
   ├─ PROMPT.md       # 交接指针，自动生成，默认 gitignore
   └─ COMPACT_BACKUP.md  # 压卡搬出的历史
```

交接卡节选：

```markdown
## 现在在哪
- 已完成：登录接口与单测
- 进行中：刷新 token 的并发处理
- 在飞文件：src/auth/refresh.ts

## 下一步
1. 补 refresh 并发测试
2. 跑 `npm test` 后提交
```

| 产物 | 位置 | 用途 |
|---|---|---|
| 交接卡 | `handoff/CONTEXT.md` | 下一位 agent 的入口 |
| 交接指针 | `handoff/PROMPT.md` | 发送给接手 agent 的短消息源 |
| 历史归档 | `handoff/COMPACT_BACKUP.md` | 卡超限时把日志搬出 |
| 计划产出 | `plan/` | 宿主计划模式或 agent 手写的可执行计划；受 `--doc` 布局/标记/迁移约束（scope=plan） |
| 能力缓存 | `$AGENT_CONFIG/AGENT_CAPABILITIES.md` | 宿主差异与实测结论 |
| 机器配置 | `$AGENT_CONFIG/config.toml` | 工作区根等偏好 |
| 安装注册表 | `$AGENT_CONFIG/sync-paths` | 本机已安装的宿主副本；从源仓库收工时同步，安装副本跳过 |
| 观察记录 | `$AGENT_CONFIG/OBSERVATIONS.md` | 本机 skill 异常与交接返工信号；默认开启 |
| 副本备份 | `$AGENT_CONFIG/backups/` | 安装副本重装前的本地改动备份；不自动清理 |

统一布局：GitHub 项目 README 固定在根（非 GitHub 项目按需），设计/方案/指导类在 `docs/`，计划产出在 `plan/`，交接文档在 `handoff/`。旧布局由 `--doc` 迁移，只移动、不复制；宿主默认计划库中能归属本项目的计划文件也由 `--doc` 迁入 `plan/`（跳过最近 10 分钟修改的文件，目标同名冲突停）。

## 边界与注意事项

> [!WARNING]
> 一个项目同一时间一个写者；交接后旧 agent 停写，冲突时停，不覆盖。

- 不后台捕获 agent 上下文；必须显式触发一次，忘记收工就等于没交接。
- 不装钩子、不写宿主全局规则、不起后台服务；机械动作由显式命令执行。
- 活会话不搬运；换 agent 用“新会话 + PROMPT 指针”，同 agent 热交接用 `--post`。
- `PROMPT.md` 含本机路径，默认 gitignore；敏感信息不提交，提交与推送前有密钥门禁。
- memory 只读提升，不复制、不写回。

<details>
<summary>更多边界</summary>

- stopped/completed 会话不会因收到消息自动唤醒；`--post --next` 需先打开/继续目标会话。
- 观察记录默认开启：协议命令出现 L2/L3 异常或 R 返工信号时追加到 `$AGENT_CONFIG/OBSERVATIONS.md`；`--gear observe=off` 关闭，不装钩子、不自动采集。
- 更新/同步安装副本前按 `.skill-manifest` 检测本地改动，有改动先备份到 `$AGENT_CONFIG/backups/`（不自动清理）；副本内手工改动重装后会被覆盖，只保留在备份里。
- `PROMPT.md` 由 `--doc` 加入项目 `.gitignore`，`--check` 报未忽略/已跟踪，`--fix` 确认后补规则或取消跟踪。
- 旧项目迁移逐个 `--doc`；不默认扫描全盘。
- `--post --new` 建出的会话必须绑定当前项目目录；落 worktree 视为失败，改用主项目 UI 新建 + `--next`。

</details>

<details>
<summary>换机要带什么？</summary>

协议本体随仓库走；机器上另有几样东西要分清带不带：

| 内容 | 位置 | 带不带 |
|---|---|---|
| 能力表 | `$AGENT_CONFIG/AGENT_CAPABILITIES.md` | ✅ 整表带走，覆盖模板；只重填「本机环境」块 |
| 工作区规则 | `<工作区根>/AGENTS.md`、`PROJECT_RULES.md` | ✅ 复制过去；「本机环境」小节重填 |
| 机器偏好 | `$AGENT_CONFIG/config.toml` | 🟡 改掉 `[paths].workspace` 再带 |
| 安装注册表 | `$AGENT_CONFIG/sync-paths` | ❌ 不带，新机器 `install.sh` 自动重建 |
| 观察记录 | `$AGENT_CONFIG/OBSERVATIONS.md` | ❌ 不带，本机使用数据 |
| 副本备份 | `$AGENT_CONFIG/backups/` | ❌ 不带，本机数据，需要时手工保留 |
| 宿主 memory | 宿主自己的目录 | ❌ 不搬；有价值的事实已在 `handoff/` |
| 任务状态 | 项目内 `handoff/` | 随项目仓库 clone 即带 |

新机器步骤：`git clone` 本仓库并执行 `install.sh`（创建模板 `config.toml` 和能力表）→ 用旧机器的能力表覆盖模板（`install.sh` 只在文件不存在时创建）→ 复制 `AGENTS.md` / `PROJECT_RULES.md` 到新工作区根并改 `config.toml` 的 workspace → 重填能力表「本机环境」块，跑 `--printpath`、`--check`、`--probe --live` 复验（L1+L2）。

`PROMPT.md` 不带走：默认 gitignore，含本机路径和会话 ID。

</details>

## 常见问题

<details>
<summary>会自动记录 agent 干了什么吗？</summary>

不会。协议禁止常驻捕获，必须显式“收工 / `--suspend`”才写卡；忘记收工就等于没交接。
</details>

<details>
<summary>必须用 git 吗？</summary>

不必须。有 git 用 commit 作锚点，没有就用时间戳；GitHub 项目 README 固定在根目录，首页直接显示。
</details>

<details>
<summary>接手会读 README / DESIGN 吗？</summary>

不会。接手只读 `handoff/PROMPT.md` 和 `handoff/CONTEXT.md`；产品文档在根 README（若有）与 `docs/`，任务需要时按 CONTEXT 的文档表打开。
</details>

<details>
<summary>可以多个 agent 同时写吗？</summary>

不可以。一个项目同一时间一个写者；交接后旧 agent 停写，冲突时停，不覆盖。
</details>

<details>
<summary>换机要带走什么？</summary>

能力表和工作区规则复制过去；任务状态随项目仓库 clone；`sync-paths` 和 `PROMPT.md` 不带。完整清单见上方「换机要带什么？」折叠块。
</details>

<details>
<summary>推送失败了怎么办？</summary>

`--push` 只对网络错误重试 3 次 / 间隔 3 秒，Windows 再加 HTTP/1.1 + OpenSSL 回退 3 次；认证失败、非快进立即失败，提交留在本地，卡与指针记“已提交，待推送”。
</details>

<details>
<summary>命令太多记不住？</summary>

只记四个：`--doc [--guard | --init]` 建档、`接手`、`收工`、`--check` 体检。其余按需查 `--help`。
</details>

## 进一步阅读

| 文档 | 阅读对象 | 内容 |
|---|---|---|
| [README.md](README.md) | 使用者 | 这是什么、怎么跑、限制（本文） |
| [docs/DESIGN.md](docs/DESIGN.md) | 评审 / 开发 | 摘要、方案、备选、风险、决策 |
| [docs/COMMANDS.md](docs/COMMANDS.md) | 使用者 | 命令参考：语法、默认值、副作用、错误 |
| [handoff/CONTEXT.md](handoff/CONTEXT.md) | 接手 agent | 完整文档表、当前状态、下一步、记忆提炼、坑 |

协议正文是 [SKILL.md](SKILL.md)，完整 `--help` 见 `assets/HELP.txt`；完整文档表（含 PROMPT、SKILL、HELP、压卡备份）见 [handoff/CONTEXT.md](handoff/CONTEXT.md)。

## 参与

问题、想法、宿主适配的实测结论都欢迎开 issue；改动协议或命令前先看 [docs/DESIGN.md](docs/DESIGN.md) 的工程约束。

## 许可

[MIT](LICENSE) © 2026 Lizardon386

<!-- multi-agent-task-handoff: scope=root -->
