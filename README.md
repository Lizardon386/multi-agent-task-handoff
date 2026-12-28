<p align="center">
  <img src="assets/readme-banner.svg" alt="multi-agent-task-handoff：换 agent、换宿主、换个会话，不用从头讲，接着干。轻：仅依赖 shell，无服务无钩子，仅显式运行，接手只读两张卡；稳：模板规范、结构稳定，单写者，冲突就停不覆盖，带密钥就拦；准：16 项体检能查，可修项能修，收工提炼宿主记忆，踩过的坑不再犯。右侧卡片列出交接卡四节：现在在哪、下一步、MEMORY 提炼、坑与约束。" width="100%">
</p>

# multi-agent-task-handoff（多 agent 任务接力）

<p align="center">
  <img src="https://img.shields.io/badge/license-MIT-blue?style=flat-square" alt="License: MIT">
  <img src="https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-blue?style=flat-square" alt="Platform: Windows, macOS, Linux">
  <img src="https://img.shields.io/badge/runtime-POSIX%20shell%20%C2%B7%20git%20%E5%8F%AF%E9%80%89-lightgrey?style=flat-square" alt="Runtime: POSIX shell, git optional">
</p>

[这是什么](#这是什么) · [快速开始](#快速开始) · [常用场景](#常用场景) · [仓库结构](#仓库结构与模块) · [边界与注意事项](#边界与注意事项) · [常见问题](#常见问题)

> 本文件是项目根 `README.md`；GitHub 首页直接显示它，不生成副本。最近更新：2026-12-28。

## 这是什么

agent 的上下文是易失的。换一个 agent、换一个宿主、隔一天回来，上一个 agent 想过什么、试过什么、卡在哪，全都没了；通常只能翻聊天记录，或者靠人复述。

这个 skill 只做一件事：**把“现在到哪了”写成一份任何 agent 都能读的文件**，放在项目目录的 `handoff/` 里。下一位进来，读它，就能接着干。

- **零运行时**：不装钩子、不起后台服务、不内嵌模型调用；git 可选。
- **文件即协议**：状态写在项目目录里，任何 agent 读文件即可接手，不复制聊天历史。
- **一个目录**：README 在根、`docs/` 放设计与方案、`plan/` 放计划产出、`handoff/` 放交接文档；旧布局由 `--doc` 迁移，冲突就停。
- **跨宿主**：装到各宿主的 skills 目录；宿主差异由能力表和 `--probe` 实测驱动，协议正文不写宿主分支。
- **可检查**：接手先核锚点（目录、HEAD、工作树、副本）；`--check` 按 C01–C16 体检；提交与推送前有密钥扫描、卡片新鲜度门禁和自测，不过就提交不上去。

写一份 Markdown 交接卡本身并不新鲜；这里多做的是把**项目文档布局与旧项目迁移**、**提交前检查**和**本机返工信号观察**一并纳入同一套协议。

```mermaid
flowchart LR
  root(["multi-agent-task-handoff"])
  root --> fit["适合"]
  root --> nf["不适合"]
  fit --> f1["一个任务跨多个 agent 实例，或在不同宿主之间转手"]
  fit --> f2["留下：为什么这么定、下一步做什么、哪些别动"]
  fit --> f3["交接可检查、可迁移，而不是靠记忆"]
  nf --> n1["纯问答、一次性脚本"]
  nf --> n2["已有完善工单/项目管理流程，且不需 agent 读上下文"]
  nf --> n3["只想保留一张交接卡，不愿被规定文档布局"]

  classDef hub fill:#0b6e5f,stroke:#0b6e5f,color:#ffffff
  classDef good fill:#e6f4f0,stroke:#0b6e5f,color:#0b3d35
  classDef warn fill:#fdf3e3,stroke:#c47d20,color:#7a4308
  class root hub
  class fit,f1,f2,f3 good
  class nf,n1,n2,n3 warn
  linkStyle default stroke:#8c9bab,stroke-width:1.5px
```

## 同类SKILL摸底对比（2026-12-16 核实）

2026-12-16 抽查了 GitHub 上 7 个同类仓库：[cross-agent-handoff](https://github.com/kristianrolando/cross-agent-handoff)、[claude-code-handoff-skill](https://github.com/ostikwhy-blip/claude-code-handoff-skill)、[agent-handoff](https://github.com/Camji55/agent-handoff)、[context-os](https://github.com/pokhrelboss/context-os)、[agenthandoff](https://github.com/srinixrao/agenthandoff)、[handoff](https://github.com/YourAKShaw/handoff)、[sync-context](https://github.com/yutaoshao/agent-skills)。共同点已经不少：一份 Markdown 交接文件、跨 agent 读取、靠项目工作树续接而不搬聊天记录；有的还带写入核对、CI、可选 pre-commit hook、密钥扫描或 hook 自动快照。下面只列这次抽查里本项目额外纳入协议的做法——是设计取舍，不是优劣判断；依据是各仓库的公开文档与文件树，未逐一部署实测。

```mermaid
flowchart LR
  root(["同类摸底对比"])
  root --> proj["本项目做法"]
  root --> other["7 个仓库（抽查）"]

  proj --> p1["固定整套布局：4 目录 + scope，--doc 迁移，冲突就停"]
  proj --> p2["门禁不装钩子：--save / --push 查密钥、新鲜度、自测"]
  proj --> p3["观察 --observe：记 L2/L3 与 R 信号到本机，可关"]

  other --> o1["布局各选各的（HANDOFF / .context 等），无整套迁移"]
  other --> o2["有写入核对、validate/CI、可选 hook 或密钥检查"]
  other --> o3["未见等价的本机返工信号观察机制"]

  classDef hub fill:#0d1726,stroke:#0d1726,color:#ffffff
  classDef ours fill:#e6f4f0,stroke:#0b6e5f,color:#0b3d35
  classDef oursHead fill:#cdebe4,stroke:#0b6e5f,color:#0b3d35
  classDef theirs fill:#f1f5f9,stroke:#64748b,color:#334155
  classDef theirsHead fill:#e2e8f0,stroke:#64748b,color:#1e293b
  class root hub
  class proj oursHead
  class other theirsHead
  class p1,p2,p3 ours
  class o1,o2,o3 theirs
  linkStyle default stroke:#8c9bab,stroke-width:1.5px
```

如果你已有自己的文档布局约定、偏好自适应现有文件的工具，这类项目可能更合适；本项目把整套布局一起纳入协议。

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

日常循环是 **建档 → 工作（状态、坑、下一步有变化时更新 `CONTEXT.md`）→ 收工 → 接手**：换会话或换 agent 时，卡留在项目里接着读；顶部封面图里的「Agent A → Agent B」就是其中一次收工与接手。

之后不用记命令，对 agent 说自然语言即可；`--check` 用于体检。排查「装到哪了、各宿主安装副本是否最新」可对 agent 说「路径诊断」（`--printpath`），也可自己在终端跑：

```bash
bash scripts/handoff.sh --printpath   # Windows 也可直接跑：scripts\运行时.bat --printpath
```

> [!NOTE]
> 旧项目先跑 `--doc`（默认 `--guard`）整理布局；默认 `--doc` 不会凭空生成 `CONTEXT.md`。只有显式 `--doc --init` 才在确认后新增缺失的 `CONTEXT.md` 等角色，不覆盖已有内容。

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

### 在终端直接跑脚本

上面的场景表是**发给 agent 的指令**。按执行位置分两层（与 `--help` 的「执行层」一致）：

- **agent 层**：`--resume` / `--suspend` / `--post` / `--check` / `--fix` / `--probe` / `--workspace` 由 agent 按 `SKILL.md` 执行，**不是** `scripts/handoff.sh` 的参数；在上表里输入 `--printpath`、`--gear`、`--doc`，也是由 agent 按协议流程处理。
- **脚本层**：终端、脚本或 CI 不经过 agent 时，入口是 `scripts/handoff.sh`，直接支持 `--printpath` / `--doc` / `--syncall` / `--push` / `--save` / `--gear` / `--observe`（脚本侧 `--doc` 只做 `--guard` 检查；`--doc --init` 只提示交给 agent，不写文件）。

常用终端命令：

```bash
bash scripts/handoff.sh --printpath          # 只读路径 / 宿主 / 各安装副本 commit 诊断
bash scripts/handoff.sh --syncall --dryrun   # 预演对齐各宿主安装副本（源仓库或发布包内运行；去掉 --dryrun 才实写）
bash scripts/handoff.sh --push --dryrun      # 只跑密钥与卡片新鲜度门禁，不推送
bash scripts/handoff.sh --save -m "说明"     # 自测与门禁通过后提交、同步副本并推送（默认只提交已跟踪文件）
```

Windows 终端也可写成 `scripts\运行时.bat --printpath`（自动定位 Git 自带的 bash）。常用体检 `--check` / `--fix` 属于 agent 层，请在对话里让 agent 跑，不要在 `handoff.sh` 后传 `--check`。

## 交接卡目录布局

交接卡指 `handoff/CONTEXT.md`（≤100 行）。它的「目录」就是卡内固定章节，按「锚点 → 目标 → 状态 → 行动 → 经验与坑 → 追溯」排好，接手 agent 顺着读完就能续干：

```text
handoff/CONTEXT.md（交接卡本体，≤100 行）
├─ 头部元信息           # 任务一句话/范围、更新时间、项目目录、git 锚点（不写死 SHA）、验证命令
├─ ## 文档              # 项目文档链接与阅读对象；只指路、不复制正文
├─ ## 目标与完成定义    # 目标一句话 + 可验证完成标准，不写过程
├─ ## 现在在哪          # 已完成（压成结果）、进行中、在飞文件（勿动）
├─ ## 下一步            # 只写 1–3 条可执行动作，不写愿望或背景
├─ ## MEMORY 提炼       # 只留影响下一任的规则/偏好，带证据锚点；不复制原文，没有写「无」
├─ ## 坑与约束          # 按类归并（≤10 类）、带证据锚点；不重复协议边界
├─ ## 交接记录          # 关键动作流水（≤10 条），超出先压入 COMPACT_BACKUP.md
├─ ## 相关仓（可选）    # 仅跨仓任务保留，列依赖仓路径与分支 / HEAD
└─ ## 参考 ID           # 只放可回读的 ID / 路径，不复制会话历史
```

其中「现在在哪、下一步、MEMORY 提炼、坑与约束」是交接主体的核心四节（封面图卡片里画的就是这四节），其余是锚点、目标与追溯用的辅助节；卡超限时把旧流水与已完成明细搬进 `COMPACT_BACKUP.md`，只留当前状态。

交接卡内容节选（以「现在在哪」「下一步」为例）：

```markdown
## 现在在哪
- 已完成：登录接口与单测
- 进行中：刷新 token 的并发处理
- 在飞文件：src/auth/refresh.ts

## 下一步
1. 补 refresh 并发测试
2. 跑 `npm test` 后提交
```

再看**磁盘上的文件位置**（目标项目的目录布局，交接文档集中在 `handoff/`）：

```text
<项目目录>/
├─ README.md              # 项目说明（使用者入口）；scope=root
├─ docs/                  # 设计 / 方案 / 指导类；scope=docs
├─ plan/                  # 计划产出（宿主计划模式 / agent 手写，受 --doc 约束）；scope=plan
└─ handoff/               # 交接文档目录；scope=handoff
   ├─ CONTEXT.md          # 交接卡：下一位 agent 的主入口，记录状态、下一步、记忆与坑
   ├─ PROMPT.md           # 交接指针：发给接手 agent 的短消息源，自动生成，默认 gitignore
   └─ COMPACT_BACKUP.md   # 历史归档：压卡时把超限流水与旧记录搬到这里
```

布局与迁移规则：GitHub 项目 README 固定在根（非 GitHub 项目按需），各目录与 `scope` 标记必须一致；旧布局由 `--doc` 迁移（只移动、不复制）；宿主默认计划库中归属明确、非近 10 分钟修改且非当前会话使用的计划直接迁入 `plan/` 并补 `scope=plan`，归属不明或同名冲突才停下确认。机器级状态（`$AGENT_CONFIG`）不属于项目目录，各文件用途与换机取舍见下文「边界与注意事项」中的「换机要带什么？」。

## 仓库结构与模块

本仓库自身既是 **skill 包**（安装进各宿主 `skills/multi-agent-task-handoff/` 的内容），也是**源仓库**（带 `.git`，在这里维护协议、跑自测、出发布包）。安装副本只装包文件、不带 `.git`，因此「对齐所有安装副本」的 `--syncall` 要从源仓库或发布包解压目录运行。

包文件固定在根，本仓库自身的目录与模块职责对应如下（注释为关键职责简写）：

```text
multi-agent-task-handoff/
├─ README.md                    # 项目说明（本文件，scope=root）
├─ SKILL.md                     # 协议正文：agent 操作规程与边界
├─ install.sh                   # 安装器：识别宿主装入 skills/、首装播种模板
├─ 安装.bat                     # Windows 双击安装入口
├─ .gitignore                   # 忽略 PROMPT.md、plan/、dist/ 等
├─ assets/                      # 模板与固定清单（模板只播种缺失文件）
│  ├─ *.tpl                     # 9 个配置 / 文档模板
│  ├─ HELP.txt                  # --help 帮助全文
│  ├─ CHECK.md                  # C01–C16 体检清单
│  └─ PROBE.md                  # --probe 能力实测清单
├─ scripts/                     # 运行时与维护脚本
│  ├─ handoff.sh                # 脚本层入口：诊断、guard、同步、保存/推送、挡位
│  ├─ lib.sh                    # 共享库：配置、工作区、宿主识别与路径转换
│  ├─ selftest.sh               # 机械回归自测（临时目录运行、不联网）
│  ├─ release.sh                # 发布打包：git tag → tar.gz / zip / SHA256SUMS
│  └─ 运行时.bat                # Windows 终端入口（转发参数给 handoff.sh）
├─ docs/                        # 设计与命令参考（DESIGN.md、COMMANDS.md）
├─ handoff/                     # 本仓库开发的交接卡（CONTEXT.md 等）
├─ plan/                        # 本地计划产出（是否 gitignore 由用户决定）
└─ dist/                        # 发布包本地输出（默认 gitignore）
```

机器级状态统一放在 `$AGENT_CONFIG`（`config.toml`、`AGENT_CAPABILITIES.md`、`sync-paths`、`backups/`、`OBSERVATIONS.md`），不随项目仓库走，用途见下文「换机要带什么？」。此处仓库树仅列关键文件；完整目录布局、模块接缝与维护流程见 [docs/DESIGN.md](docs/DESIGN.md) 附录 A「架构与目录」和附录 B「测试、发布与运维」。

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
| [docs/DESIGN.md](docs/DESIGN.md) | 评审 / 开发 | 摘要、方案、备选、风险、决策；附录 A 仓库布局与模块接缝，附录 B 维护流程 |
| [docs/COMMANDS.md](docs/COMMANDS.md) | 使用者 | 命令参考：语法、默认值、副作用、错误 |
| [handoff/CONTEXT.md](handoff/CONTEXT.md) | 接手 agent | 完整文档表、当前状态、下一步、记忆提炼、坑 |

协议正文是 [SKILL.md](SKILL.md)，完整 `--help` 见 `assets/HELP.txt`；完整文档表（含 PROMPT、SKILL、HELP、压卡备份）见 [handoff/CONTEXT.md](handoff/CONTEXT.md)。

## 参与

问题、想法、宿主适配的实测结论都欢迎开 issue；改动协议或命令前先看 [docs/DESIGN.md](docs/DESIGN.md) 的工程约束。

## 许可

[MIT](LICENSE) © 2026 Lizardon386

<!-- multi-agent-task-handoff: scope=root -->
