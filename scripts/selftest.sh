#!/bin/sh
# 机械回归自测：不写仓库、不碰真实 $AGENT_CONFIG、不联网。
# 用法：sh scripts/selftest.sh
# 退出码：0 全部通过；1 有 FAIL。SKIP 不算失败，但会列出原因。

set -u

# 自测运行期间标记「自测已在进行」，避免 --save 的 precommit 自测再次递归
# （安装副本不含 handoff/PROMPT.md，嵌套 --save 不会因 PROMPT 过期提前退出）
HANDOFF_SELFTEST_DONE=1
export HANDOFF_SELFTEST_DONE

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P) || exit 1
repo=$(CDPATH= cd -- "$script_dir/.." && pwd -P) || exit 1
[ -f "$repo/SKILL.md" ] || { echo "错误: 找不到仓库根（上层缺少 SKILL.md）" >&2; exit 1; }

pass=0
fail=0
skip=0
ok() { pass=$((pass + 1)); printf 'PASS  %s\n' "$*"; }
bad() { fail=$((fail + 1)); printf 'FAIL  %s\n' "$*"; }
sk() { skip=$((skip + 1)); printf 'SKIP  %s\n' "$*"; }

tmp=$(mktemp -d) || { echo "错误: mktemp 失败" >&2; exit 1; }
trap 'rm -rf "$tmp"' EXIT INT TERM

cd "$repo" || exit 1

# 真实观察文件长度基线（selftest 不得改动它）
real_cfg=$(AGENT_CONFIG= sh -c '. "$1/scripts/lib.sh"; agent_config_dir' sh "$repo" 2>/dev/null || true)
if [ -n "$real_cfg" ] && [ -f "$real_cfg/OBSERVATIONS.md" ]; then
  real_obs_before=$(awk 'END{print NR+0}' "$real_cfg/OBSERVATIONS.md")
else
  real_obs_before=
fi

# 1. 语法
if sh -n scripts/handoff.sh scripts/lib.sh scripts/release.sh install.sh scripts/selftest.sh 2>/dev/null; then
  ok "语法: handoff / lib / release / install / selftest"
else
  bad "语法: sh -n 失败"
fi
if grep -q 'HANDOFF_SELFTEST_DONE' scripts/handoff.sh && grep -q 'export HANDOFF_SELFTEST_DONE' scripts/selftest.sh; then
  ok "守卫: --save 在自测内不递归"
else
  bad "守卫: --save 自测递归守卫缺失"
fi

# 2. 必需文件
for f in SKILL.md scripts/release.sh assets/CHECK.md assets/PROBE.md assets/AGENTS.md.tpl assets/PROJECT_RULES.md.tpl handoff/CONTEXT.md; do
  if [ -f "$f" ]; then ok "文件: $f"; else bad "文件缺失: $f"; fi
done
# PROMPT 由 --suspend 生成且默认 gitignore，安装副本/新克隆没有属正常（同 CHECK C16）
if [ -f handoff/PROMPT.md ]; then
  ok "文件: handoff/PROMPT.md"
else
  sk "文件: handoff/PROMPT.md 缺失（安装副本 / 新克隆可接受）"
fi

# 3. 限额
n=$(awk 'END{print NR+0}' SKILL.md)
if [ "$n" -le 150 ]; then ok "SKILL 行数: $n"; else bad "SKILL 行数: $n > 150"; fi
n=$(awk 'END{print NR+0}' handoff/CONTEXT.md)
if [ "$n" -le 100 ]; then ok "CONTEXT 行数: $n"; else bad "CONTEXT 行数: $n > 100"; fi
n=$(awk '/^## 交接记录/{f=1;next}/^## /{f=0}f&&/^- /{n++}END{print n+0}' handoff/CONTEXT.md)
if [ "$n" -le 10 ]; then ok "交接记录: $n"; else bad "交接记录: $n > 10"; fi
n=$(awk '/^## 坑与约束/{f=1;next}/^## /{f=0}f&&(/^- /||/^[0-9]+\. /){n++}END{print n+0}' handoff/CONTEXT.md)
if [ "$n" -le 10 ]; then ok "坑与约束: $n"; else bad "坑与约束: $n > 10"; fi
n=$(awk '/^## 下一步/{f=1;next}/^## /{f=0}f&&/^[0-9]+\. /{n++}END{print n+0}' handoff/CONTEXT.md)
if [ "$n" -le 3 ]; then ok "下一步: $n"; else bad "下一步: $n > 3"; fi

# 4. 引用一致性
help_flags=$(grep -oE -- '--[a-z][a-z0-9-]*' assets/HELP.txt | sort -u)
doc_flags=$(grep -oE -- '--[a-z][a-z0-9-]*' docs/COMMANDS.md | sort -u)
help_cmds=$(grep -E '脚本直接支持' assets/HELP.txt | grep -oE -- '--[a-z][a-z0-9-]*' | sort -u)
doc_cmds=$(grep -E '脚本层直接支持' docs/COMMANDS.md | sed 's/；.*//' | grep -oE -- '--[a-z][a-z0-9-]*' | sort -u)
script_cmds=$(grep -oE 'mode=[a-z]+' scripts/handoff.sh | sed 's/^mode=/--/' | sort -u)
if [ -n "$help_flags" ] && [ "$help_flags" = "$doc_flags" ] && [ "$help_cmds" = "$doc_cmds" ] && [ "$help_cmds" = "$script_cmds" ]; then
  ok "引用: HELP 旗标与脚本一致"
else
  bad "引用: HELP / COMMANDS / 脚本旗标面不一致"
fi
if [ -n "$help_cmds" ]; then
  sub_ok=1
  for f in --guard --init --target --host --dryrun --all --retries --delay --help; do
    if ! grep -q -- "$f" assets/HELP.txt || ! grep -q -- "$f" scripts/handoff.sh; then sub_ok=0; fi
  done
  if [ "$sub_ok" = 1 ]; then ok "引用: HELP 子参数与脚本一致"; else bad "引用: HELP 子参数与脚本不一致"; fi
else
  bad "引用: 未解析到 HELP 脚本命令"
fi
check_ids=$(grep -oE '^[|] C[0-9][0-9] ' assets/CHECK.md | grep -oE 'C[0-9][0-9]')
check_exp=$(awk 'BEGIN{for(i=1;i<=16;i++) printf "C%02d\n", i}')
if [ "$check_ids" = "$check_exp" ] && grep -q 'C01–C16' SKILL.md && grep -q 'C01–C16' docs/COMMANDS.md && grep -q 'C01–C16' README.md && grep -q 'C01–C16' docs/DESIGN.md; then
  ok "引用: CHECK 项 C01–C16 连续且一致"
else
  bad "引用: CHECK 项与文档叙述不一致"
fi
gear_ok=1
gear_list_out=$(sh scripts/handoff.sh --gear list 2>/dev/null || true)
for k in $(printf '%s\n' "$gear_list_out" | awk 'NF{print $1}'); do
  line=$(printf '%s\n' "$gear_list_out" | awk -v k="$k" '$1==k')
  gdef=$(printf '%s\n' "$line" | sed -n 's/.*default=\([^ ]*\).*/\1/p')
  gallow=$(printf '%s\n' "$line" | sed -n 's/.*allowed=//p' | tr ' ' '|')
  tdef=$(sed -n "s/^$k[[:space:]]*=[[:space:]]*\"\([^\"]*\)\".*/\1/p" assets/config.toml.tpl | head -n 1)
  if [ -z "$gdef" ] || [ "$gdef" != "$tdef" ] || [ -z "$gallow" ] || ! grep -qF "$k=$gallow" docs/COMMANDS.md; then
    gear_ok=0
  fi
done
if [ "$gear_ok" = 1 ] && [ -n "$gear_list_out" ]; then
  ok "引用: gear 默认值与允许值与文档一致"
else
  bad "引用: gear 默认值/允许值与 config.toml.tpl 或 COMMANDS 不一致"
fi
tpl_ok=1
for pair in README.md.tpl:root DESIGN.md.tpl:docs COMMANDS.md.tpl:docs CONTEXT.md.tpl:handoff PROMPT.md.tpl:handoff; do
  f=assets/${pair%:*}; sc=${pair#*:}
  case "$(tail -n 1 "$f")" in
    *"multi-agent-task-handoff: scope=$sc"*) ;;
    *) tpl_ok=0 ;;
  esac
done
if [ "$tpl_ok" = 1 ]; then ok "引用: 模板 scope 末行一致"; else bad "引用: 模板 scope 末行不一致"; fi
if grep -q 'S08' SKILL.md && grep -q 'S08' assets/PROBE.md && grep -q 'L110' SKILL.md && grep -q 'L110' assets/PROBE.md; then
  ok "引用: S08 / L110 在 PROBE"
else
  bad "引用: SKILL 的 S08 / L110 与 PROBE 不一致"
fi
if grep -q -- '--observe' SKILL.md && grep -q -- '--observe' assets/HELP.txt && grep -q -- '--observe' docs/COMMANDS.md; then
  ok "引用: --observe 三处一致"
else
  bad "引用: --observe 在 SKILL / HELP / COMMANDS 不一致"
fi
if grep -q 'plan/' SKILL.md && grep -q 'plan/' README.md && grep -q 'plan/' docs/COMMANDS.md; then
  ok "引用: plan/ 三处一致"
else
  bad "引用: plan/ 在 SKILL / README / COMMANDS 不一致"
fi
if grep -q '计划产出' assets/AGENT_CAPABILITIES.md.tpl; then
  ok "引用: 能力表模板含计划产出"
else
  bad "引用: 能力表模板缺计划产出"
fi

# 5. gear
mkdir -p "$tmp/gcfg"
cp assets/config.toml.tpl "$tmp/gcfg/config.toml"
gear_list=$(sh scripts/handoff.sh --gear list 2>/dev/null || true)
for k in suspend probe post doc observe; do
  if printf '%s\n' "$gear_list" | grep -q "^$k "; then ok "gear: $k"; else bad "gear 缺少: $k"; fi
done
v=$(AGENT_CONFIG="$tmp/gcfg" sh scripts/handoff.sh --gear observe 2>/dev/null || true)
if [ "$v" = on ]; then ok "gear: observe 默认 on"; else bad "gear: observe 默认值异常（$v）"; fi
AGENT_CONFIG="$tmp/gcfg" sh scripts/handoff.sh --gear nope >/dev/null 2>&1; rc=$?
if [ "$rc" -eq 1 ]; then ok "gear: 非法键退出 1"; else bad "gear: 非法键退出码 $rc"; fi

# 6. --observe 边界（全部用临时 AGENT_CONFIG）
obs_cfg=$tmp/ocfg
mkdir -p "$obs_cfg"
if AGENT_CONFIG="$obs_cfg" sh scripts/handoff.sh --observe L2 "selftest 正常" >/dev/null 2>&1 \
  && grep -q '写入要求' "$obs_cfg/OBSERVATIONS.md" \
  && grep -q 'selftest 正常' "$obs_cfg/OBSERVATIONS.md"; then
  ok "observe: 正常写入"
else
  bad "observe: 正常写入"
fi
printf '[defaults]\nobserve = "off"\n' > "$obs_cfg/config.toml"
if AGENT_CONFIG="$obs_cfg" sh scripts/handoff.sh --observe L2 "应跳过" 2>/dev/null | grep -q '已关闭'; then
  ok "observe: off 跳过"
else
  bad "observe: off 未跳过"
fi
AGENT_CONFIG="$obs_cfg" sh scripts/handoff.sh --observe L9 x >/dev/null 2>&1; rc=$?
if [ "$rc" -eq 1 ]; then ok "observe: 非法等级退出 1"; else bad "observe: 非法等级退出码 $rc"; fi
AGENT_CONFIG="$obs_cfg" sh scripts/handoff.sh --observe L2 >/dev/null 2>&1; rc=$?
if [ "$rc" -eq 1 ]; then ok "observe: 缺事件退出 1"; else bad "observe: 缺事件退出码 $rc"; fi
printf '[defaults]\nobserve = "on"\n' > "$obs_cfg/config.toml"
: > "$obs_cfg/OBSERVATIONS.md"
AGENT_CONFIG="$obs_cfg" sh scripts/handoff.sh --observe L2 "空文件" >/dev/null 2>&1
if grep -q '写入要求' "$obs_cfg/OBSERVATIONS.md"; then ok "observe: 空文件重建表头"; else bad "observe: 空文件未重建表头"; fi
AGENT_CONFIG="$obs_cfg" sh scripts/handoff.sh --observe L2 "$(printf 'A\r\nB\tC')" >/dev/null 2>&1
if tail -1 "$obs_cfg/OBSERVATIONS.md" | grep -q "$(printf '\r')"; then bad "observe: CRLF 未归一化"; else ok "observe: CRLF/tab 归一化"; fi
long=$(awk 'BEGIN{s="";for(i=0;i<250;i++)s=s"x";print s}')
AGENT_CONFIG="$obs_cfg" sh scripts/handoff.sh --observe L2 "$long" >/dev/null 2>&1
if tail -1 "$obs_cfg/OBSERVATIONS.md" | grep -q 'x\{201\}'; then bad "observe: 未截断到 200"; else ok "observe: 截断到 200"; fi
AGENT_CONFIG="$obs_cfg" sh scripts/handoff.sh --observe R "probe 返工" >/dev/null 2>&1
if grep -q '\*\*R\*\*' "$obs_cfg/OBSERVATIONS.md" && tail -n 1 "$obs_cfg/OBSERVATIONS.md" | grep -q '| R | probe 返工 |'; then
  ok "observe: R 接受并写入"
else
  bad "observe: R 未写入或表头缺 R"
fi

# 7. 只读命令回归
if sh scripts/handoff.sh --printpath >/dev/null 2>&1; then ok "命令: --printpath"; else bad "命令: --printpath"; fi
if [ -d .git ]; then
  if sh scripts/handoff.sh --syncall --dryrun >/dev/null 2>&1; then ok "命令: --syncall --dryrun"; else bad "命令: --syncall --dryrun"; fi
else
  sync_out=$(sh scripts/handoff.sh --syncall --dryrun 2>&1); sync_rc=$?
  if [ "$sync_rc" -eq 1 ] && printf '%s' "$sync_out" | grep -q '源仓库'; then
    ok "命令: --syncall 非源仓库拒绝"
  else
    bad "命令: --syncall 非源仓库 rc=$sync_rc $sync_out"
  fi
fi
sk "命令: --doc --guard 未跑（会写文档，交 --check 人工核对）"

# 8. 模板
if grep -nE 'D:\\|C:\\|Users/TS|Qoder|ZCode|OpenCode|WorkBuddy|Claude' \
  assets/AGENTS.md.tpl assets/PROJECT_RULES.md.tpl assets/README.md.tpl assets/DESIGN.md.tpl \
  assets/COMMANDS.md.tpl assets/CONTEXT.md.tpl assets/PROMPT.md.tpl assets/examples/* >/dev/null 2>&1; then
  bad "模板: 项目模板含本机路径或宿主名"
else
  ok "模板: 项目模板通用"
fi
if grep -nE 'scripts/handoff\.sh|(^|[^a-z-])--doc|--probe|--post|--gear' \
  assets/README.md.tpl assets/DESIGN.md.tpl assets/COMMANDS.md.tpl assets/CONTEXT.md.tpl assets/PROMPT.md.tpl >/dev/null 2>&1; then
  bad "模板: 项目文档模板含 skill 专属命令"
else
  ok "模板: 项目文档模板通用"
fi
mkdir -p "$tmp/ws"
cp assets/AGENTS.md.tpl "$tmp/ws/AGENTS.md"
cp assets/PROJECT_RULES.md.tpl "$tmp/ws/PROJECT_RULES.md"
n=$(awk 'END{print NR+0}' "$tmp/ws/AGENTS.md")
if [ "$n" -le 10 ] && grep -q '同一问题连续两次' "$tmp/ws/PROJECT_RULES.md"; then
  ok "模板: 播种结果符合预期"
else
  bad "模板: 播种结果不符合预期"
fi
if grep -qx 'plan/' .gitignore 2>/dev/null; then
  ok "配置: plan/ 已忽略"
else
  bad "配置: plan/ 未忽略"
fi

# 8.5 宿主识别（Trae）
mkdir -p "$tmp/trae-cn" "$tmp/hostcfg"
cp assets/config.toml.tpl "$tmp/hostcfg/config.toml"
if out=$(TRAE_USER_DATA_DIR="$tmp/trae-cn" sh -c '. "$1/scripts/lib.sh"; detect_host && printf "%s|%s|%s" "$host" "$cfg" "$cfg_src"' sh "$repo" 2>/dev/null) \
  && [ "$out" = "trae|$tmp/trae-cn|TRAE_USER_DATA_DIR" ]; then
  ok "宿主: TRAE_USER_DATA_DIR 识别为 trae"
else
  bad "宿主: Trae 识别异常（$out）"
fi
if TRAE_USER_DATA_DIR="$tmp/trae-cn" AGENT_CONFIG="$tmp/hostcfg" sh install.sh --host trae --dryrun 2>/dev/null \
  | grep -q "$tmp/trae-cn/skills/multi-agent-task-handoff"; then
  ok "宿主: --host trae 安装目标"
else
  bad "宿主: --host trae 安装目标异常"
fi
if TRAE_USER_DATA_DIR="$tmp/trae-cn" AGENT_CONFIG="$tmp/hostcfg" sh scripts/handoff.sh --printpath --host trae 2>/dev/null \
  | grep -q 'trae (--host)'; then
  ok "宿主: --printpath 接受 trae"
else
  bad "宿主: --printpath 未接受 trae"
fi
if TRAE_USER_DATA_DIR="$tmp/trae-cn" AGENT_CONFIG="$tmp/hostcfg" sh install.sh --host nope --dryrun >/dev/null 2>&1; then
  bad "宿主: 非法 --host 未退出"
else
  ok "宿主: 非法 --host 退出 1"
fi

# 9. 安装副本（从工作树拷贝，避免 install.sh 只装 HEAD）
if command -v tar >/dev/null 2>&1; then
  mkdir -p "$tmp/src"
  if (cd "$repo" && tar -cf - --exclude=.git --exclude=.skill-version --exclude=.skill-sync-paths .) | (cd "$tmp/src" && tar -xf -) 2>/dev/null; then
    if AGENT_CONFIG="$tmp/icfg" sh "$tmp/src/install.sh" --target "$tmp/skills/multi-agent-task-handoff" --noregister >/dev/null 2>&1; then
      dst=$tmp/skills/multi-agent-task-handoff
      if [ -f "$dst/scripts/selftest.sh" ] && grep -q 'C16' "$dst/assets/CHECK.md" && grep -q 'L110' "$dst/assets/PROBE.md"; then
        ok "副本: 文件与清单同步"
      else
        bad "副本: 文件或清单不同步"
      fi
      if AGENT_CONFIG="$tmp/icfg" sh "$dst/scripts/handoff.sh" --observe L2 "副本" >/dev/null 2>&1 \
        && grep -q '写入要求' "$tmp/icfg/OBSERVATIONS.md"; then
        ok "副本: --observe 可用"
      else
        bad "副本: --observe 不可用"
      fi
    else
      bad "副本: install.sh 安装失败"
    fi
  else
    bad "副本: 工作树复制失败"
  fi
else
  sk "副本: 无 tar，跳过"
fi

# 9.5 安装副本覆盖前备份（.skill-manifest / backups）
if [ -d "$tmp/src" ] && command -v tar >/dev/null 2>&1; then
  bkcfg=$tmp/bkcfg
  mkdir -p "$bkcfg"
  bktarget=$tmp/bkskills/multi-agent-task-handoff
  bk_install() {
    AGENT_CONFIG="$bkcfg" sh "$tmp/src/install.sh" --target "$bktarget" --noregister "$@" 2>&1
  }
  bk_install >/dev/null 2>&1
  bk_out=$(bk_install); bk_rc=$?
  if [ "$bk_rc" -eq 0 ] && [ ! -d "$bkcfg/backups" ] && ! printf '%s' "$bk_out" | grep -q '已备份本地改动'; then
    ok "副本备份: 未改动重装不备份"
  else
    bad "副本备份: 未改动重装产生备份或失败 rc=$bk_rc"
  fi
  printf '\n<!-- local edit -->\n' >> "$bktarget/SKILL.md"
  bk_out=$(bk_install); bk_rc=$?
  bk_dir=$(printf '%s\n' "$bk_out" | sed -n 's/^备份: 已备份本地改动 -> //p' | head -n 1)
  if [ "$bk_rc" -eq 0 ] && [ -n "$bk_dir" ] && [ -f "$bk_dir/SKILL.md" ] \
    && grep -q 'local edit' "$bk_dir/SKILL.md" && ! grep -q 'local edit' "$bktarget/SKILL.md"; then
    ok "副本备份: 改动文件重装前备份"
  else
    bad "副本备份: 改动文件重装未备份 rc=$bk_rc"
  fi
  printf 'note\n' > "$bktarget/local-note.txt"
  bk_out=$(bk_install); bk_rc=$?
  bk_dir=$(printf '%s\n' "$bk_out" | sed -n 's/^备份: 已备份本地改动 -> //p' | tail -n 1)
  if [ "$bk_rc" -eq 0 ] && [ -n "$bk_dir" ] && [ -f "$bk_dir/local-note.txt" ] && [ ! -e "$bktarget/local-note.txt" ]; then
    ok "副本备份: 多余文件触发备份"
  else
    bad "副本备份: 多余文件未备份 rc=$bk_rc"
  fi
  bk_before=$(ls -1 "$bkcfg/backups" 2>/dev/null | wc -l | tr -d ' ')
  printf 'note2\n' > "$bktarget/local-note2.txt"
  bk_out=$(bk_install --dryrun); bk_rc=$?
  bk_after=$(ls -1 "$bkcfg/backups" 2>/dev/null | wc -l | tr -d ' ')
  if [ "$bk_rc" -eq 0 ] && [ "$bk_before" = "$bk_after" ] && printf '%s' "$bk_out" | grep -q '本地改动: 有'; then
    ok "副本备份: dryrun 不写备份"
  else
    bad "副本备份: dryrun 异常 rc=$bk_rc before=$bk_before after=$bk_after"
  fi
else
  sk "副本备份: 无 tar 或副本源，跳过"
fi

# 9.6 发布包（release.sh / 发布源安装 / 发布源同步）
if command -v git >/dev/null 2>&1 && command -v tar >/dev/null 2>&1 && command -v gzip >/dev/null 2>&1 \
  && { command -v sha256sum >/dev/null 2>&1 || command -v shasum >/dev/null 2>&1; }; then
  rel=$tmp/relrepo
  relout=$tmp/relout
  relx=$tmp/relx
  mkdir -p "$rel" "$relx"
  if (cd "$repo" && tar -cf - --exclude=.git --exclude=.skill-version --exclude=.skill-sync-paths --exclude=.skill-release --exclude=dist .) | (cd "$rel" && tar -xf -) 2>/dev/null \
    && ( cd "$rel" && git init -q -b main && git config user.email test@example.com && git config user.name test && git add -A && git commit -qm init && git tag -a v9.9.9 -m v9.9.9 ) >/dev/null 2>&1; then
    rel_full=$(git -C "$rel" rev-parse HEAD)
    rel_out=$( cd "$rel" && sh scripts/release.sh --out "$relout" 2>&1 ); rel_rc=$?
    if [ "$rel_rc" -eq 0 ] && [ -f "$relout/multi-agent-task-handoff-9.9.9.tar.gz" ] \
      && [ -f "$relout/multi-agent-task-handoff-9.9.9.zip" ] && [ -f "$relout/SHA256SUMS" ]; then
      ok "发布包: release.sh 从 tag 构建 tar.gz / zip / SHA256SUMS"
    else
      bad "发布包: 构建失败 rc=$rel_rc $rel_out"
    fi
    if ( cd "$relout" && if command -v sha256sum >/dev/null 2>&1; then sha256sum -c SHA256SUMS >/dev/null 2>&1; else shasum -a 256 -c SHA256SUMS >/dev/null 2>&1; fi ); then
      ok "发布包: SHA256SUMS 校验通过"
    else
      bad "发布包: SHA256SUMS 校验失败"
    fi
    if tar -xzf "$relout/multi-agent-task-handoff-9.9.9.tar.gz" -C "$relx" 2>/dev/null \
      && [ -f "$relx/multi-agent-task-handoff/SKILL.md" ] \
      && grep -qx 'version=9.9.9' "$relx/multi-agent-task-handoff/.skill-release" \
      && grep -qx "commit=$rel_full" "$relx/multi-agent-task-handoff/.skill-release" \
      && grep -qx 'tag=v9.9.9' "$relx/multi-agent-task-handoff/.skill-release" \
      && [ ! -e "$relx/multi-agent-task-handoff/.git" ]; then
      ok "发布包: tar.gz 含 .skill-release 且无 .git"
    else
      bad "发布包: tar.gz 内容异常"
    fi
    if command -v unzip >/dev/null 2>&1; then
      if unzip -Z1 "$relout/multi-agent-task-handoff-9.9.9.zip" 2>/dev/null | grep -qx 'multi-agent-task-handoff/.skill-release' \
        && unzip -Z1 "$relout/multi-agent-task-handoff-9.9.9.zip" 2>/dev/null | grep -qx 'multi-agent-task-handoff/SKILL.md'; then
        ok "发布包: zip 含 .skill-release 与 SKILL.md"
      else
        bad "发布包: zip 内容异常"
      fi
    else
      sk "发布包: 无 unzip，zip 内容未验"
    fi
  else
    bad "发布包: 临时 git 仓构建失败"
  fi
  if [ -d "$relx/multi-agent-task-handoff" ]; then
    rel_src=$relx/multi-agent-task-handoff
    rcfg=$tmp/relcfg
    rskills=$tmp/relskills/multi-agent-task-handoff
    mkdir -p "$rcfg"
    rel_inst_out=$(AGENT_CONFIG="$rcfg" sh "$rel_src/install.sh" --target "$rskills" 2>&1); rel_inst_rc=$?
    if [ "$rel_inst_rc" -eq 0 ] && grep -qx 'version=9.9.9' "$rskills/.skill-version" \
      && grep -qx "commit=$rel_full" "$rskills/.skill-version" \
      && [ ! -e "$rskills/.skill-release" ] && [ -s "$rcfg/sync-paths" ] \
      && grep -q 'multi-agent-task-handoff' "$rcfg/sync-paths"; then
      ok "发布源: install 记录 version/commit 并可登记 sync-paths"
    else
      bad "发布源: install 异常 rc=$rel_inst_rc $rel_inst_out"
    fi
    rel_pp=$(AGENT_CONFIG="$rcfg" sh "$rel_src/scripts/handoff.sh" --printpath --target "$rskills" 2>&1)
    if printf '%s\n' "$rel_pp" | grep -q 'v9.9.9' && printf '%s\n' "$rel_pp" | grep -q '1 份全部当前'; then
      ok "发布源: --printpath 显示版本且副本当前"
    else
      bad "发布源: --printpath 异常"
    fi
    printf 'commit=0000000000000000000000000000000000000000\nsource=%s\nversion=9.9.8\n' "$rel_src" > "$rskills/.skill-version"
    rel_dry=$(AGENT_CONFIG="$rcfg" sh "$rel_src/scripts/handoff.sh" --syncall --dryrun 2>&1)
    if printf '%s\n' "$rel_dry" | grep -q '需更新'; then
      ok "发布源: --syncall --dryrun 识别落后副本"
    else
      bad "发布源: --syncall --dryrun 未识别落后副本"
    fi
    if AGENT_CONFIG="$rcfg" sh "$rel_src/scripts/handoff.sh" --syncall >/dev/null 2>&1 \
      && grep -qx "commit=$rel_full" "$rskills/.skill-version" && grep -qx 'version=9.9.9' "$rskills/.skill-version"; then
      ok "发布源: --syncall 从发布包对齐副本"
    else
      bad "发布源: --syncall 同步失败"
    fi
  fi
else
  sk "发布包: 无 git / tar / gzip / sha256sum，跳过"
fi

# 10. 真实观察文件未被污染
if [ -n "$real_obs_before" ]; then
  real_obs_after=$(awk 'END{print NR+0}' "$real_cfg/OBSERVATIONS.md")
  if [ "$real_obs_before" = "$real_obs_after" ]; then
    ok "观察文件: 真实文件未变（$real_obs_after 行）"
  else
    bad "观察文件: 真实文件被改动（$real_obs_before -> $real_obs_after）"
  fi
else
  sk "观察文件: 真实文件不存在，跳过"
fi

# 11. 密钥门禁（临时 git 仓 + 本地 bare remote）
if command -v git >/dev/null 2>&1 && command -v tar >/dev/null 2>&1; then
  sec=$tmp/sec
  mkdir -p "$sec"
  if (cd "$repo" && tar -cf - --exclude=.git --exclude=.skill-version --exclude=.skill-sync-paths .) | (cd "$sec" && tar -xf -) 2>/dev/null \
    && ( cd "$sec" && git init -q -b main && git config user.email test@example.com && git config user.name test && git add -A && git commit -qm init ) >/dev/null 2>&1; then
    git init -q --bare "$tmp/sec-remote.git"
    ( cd "$sec" && git remote add origin "$tmp/sec-remote.git" && git push -qu origin main ) >/dev/null 2>&1
    before=$(git -C "$sec" rev-list --count HEAD 2>/dev/null || echo 0)
    printf '\n- api_key = "sk-abcdefghijklmnopqrstuvwx"\n- password = "supersecret123"\n' >> "$sec/handoff/CONTEXT.md"
    sleep 1
    touch "$sec/handoff/PROMPT.md"
    sec_out=$( cd "$sec" && sh scripts/handoff.sh --save 2>&1 ); sec_rc=$?
    if [ "$sec_rc" -eq 0 ]; then
      bad "密钥门禁: --save 未阻断"
    else
      after=$(git -C "$sec" rev-list --count HEAD 2>/dev/null || echo 0)
      if [ "$before" = "$after" ]; then ok "密钥门禁: --save 阻断且未提交"; else bad "密钥门禁: --save 阻断但发生提交"; fi
      if printf '%s' "$sec_out" | grep -q 'secret:api_key' \
        && printf '%s' "$sec_out" | grep -q 'secret:credential' \
        && ! printf '%s' "$sec_out" | grep -q 'sk-abcdefghijklmnopqrstuvwx' \
        && ! printf '%s' "$sec_out" | grep -q 'supersecret123'; then
        ok "密钥门禁: 只报类型不泄露内容"
      else
        bad "密钥门禁: 输出包含内容或缺少类型"
      fi
    fi
    ( cd "$sec" && git add handoff/CONTEXT.md && git commit -qm secret ) >/dev/null 2>&1
    sleep 1
    touch "$sec/handoff/PROMPT.md"
    rbefore=$(git -C "$tmp/sec-remote.git" rev-list --count HEAD 2>/dev/null || echo 0)
    if ( cd "$sec" && sh scripts/handoff.sh --push >/dev/null 2>&1 ); then
      bad "密钥门禁: --push 未阻断"
    else
      rafter=$(git -C "$tmp/sec-remote.git" rev-list --count HEAD 2>/dev/null || echo 0)
      if [ "$rbefore" = "$rafter" ]; then ok "密钥门禁: --push 阻断且远端未变"; else bad "密钥门禁: --push 阻断但远端变化"; fi
    fi
    nl=$(awk 'END{print NR+0}' "$sec/handoff/CONTEXT.md")
    awk -v n="$nl" 'NR <= n - 2' "$sec/handoff/CONTEXT.md" > "$sec/handoff/CONTEXT.md.tmp" \
      && mv "$sec/handoff/CONTEXT.md.tmp" "$sec/handoff/CONTEXT.md"
    printf '\n- token: <TOKEN>\n' >> "$sec/handoff/CONTEXT.md"
    ( cd "$sec" && git add handoff/CONTEXT.md && git commit -qm placeholder ) >/dev/null 2>&1
    sleep 1
    touch "$sec/handoff/PROMPT.md"
    if ( cd "$sec" && sh scripts/handoff.sh --push --dryrun >/dev/null 2>&1 ); then
      ok "密钥门禁: 占位符不误报"
    else
      bad "密钥门禁: 占位符被误报"
    fi
    mkdir -p "$sec/docs" "$sec/plan"
    printf 'secret = "sk-abcdefghijklmnopqrstuvwx"\n\n<!-- multi-agent-task-handoff: scope=docs -->\n' > "$sec/docs/zz-sec-doc.md"
    sec_doc_out=$( cd "$sec" && sh scripts/handoff.sh --push --dryrun 2>&1 ); sec_doc_rc=$?
    if [ "$sec_doc_rc" -eq 1 ] && printf '%s' "$sec_doc_out" | grep -q 'docs/zz-sec-doc.md:' \
      && printf '%s' "$sec_doc_out" | grep -q 'secret:api_key' \
      && ! printf '%s' "$sec_doc_out" | grep -q 'sk-abcdefghijklmnopqrstuvwx'; then
      ok "密钥门禁: 带标记 docs 阻断不泄露"
    else
      bad "密钥门禁: 带标记 docs 未阻断或泄露 rc=$sec_doc_rc"
    fi
    rm -f "$sec/docs/zz-sec-doc.md"
    printf 'token: ghp_abcdefghijklmnopqrstuvwxyz0123456789\n<!-- multi-agent-task-handoff: scope=plan -->\n' > "$sec/plan/zz-sec-plan.md"
    sec_plan_out=$( cd "$sec" && sh scripts/handoff.sh --push --dryrun 2>&1 ); sec_plan_rc=$?
    if [ "$sec_plan_rc" -eq 1 ] && printf '%s' "$sec_plan_out" | grep -q 'plan/zz-sec-plan.md:' \
      && printf '%s' "$sec_plan_out" | grep -q 'secret:github_token'; then
      ok "密钥门禁: 带标记 plan 阻断"
    else
      bad "密钥门禁: 带标记 plan 未阻断 rc=$sec_plan_rc"
    fi
    rm -f "$sec/plan/zz-sec-plan.md"
    cp "$sec/README.md" "$tmp/sec-readme.bak"
    printf 'token: sk-abcdefghijklmnopqrstuvwx\n<!-- multi-agent-task-handoff: scope=root -->\n' >> "$sec/README.md"
    sec_readme_out=$( cd "$sec" && sh scripts/handoff.sh --push --dryrun 2>&1 ); sec_readme_rc=$?
    if [ "$sec_readme_rc" -eq 1 ] && printf '%s' "$sec_readme_out" | grep -q 'README.md:' \
      && printf '%s' "$sec_readme_out" | grep -q 'secret:api_key'; then
      ok "密钥门禁: 带标记 README 阻断"
    else
      bad "密钥门禁: 带标记 README 未阻断 rc=$sec_readme_rc"
    fi
    cp "$tmp/sec-readme.bak" "$sec/README.md"
    printf 'secret = "sk-abcdefghijklmnopqrstuvwx"\n' > "$sec/docs/zz-plain.md"
    if ( cd "$sec" && sh scripts/handoff.sh --push --dryrun >/dev/null 2>&1 ); then
      ok "密钥门禁: 无标记 docs 不扫"
    else
      bad "密钥门禁: 无标记 docs 被误扫"
    fi
    rm -f "$sec/docs/zz-plain.md"
    printf 'token: <TOKEN>\ntoken: [REDACTED:github_token]\n<!-- multi-agent-task-handoff: scope=docs -->\n' > "$sec/docs/zz-sec-red.md"
    if ( cd "$sec" && sh scripts/handoff.sh --push --dryrun >/dev/null 2>&1 ); then
      ok "密钥门禁: 带标记 REDACTED 占位放行"
    else
      bad "密钥门禁: 带标记占位被误报"
    fi
    rm -f "$sec/docs/zz-sec-red.md"
    sec_reg_fail() {
      printf '%s\n' "$2" > "$sec/handoff/zz-sec-$1.md"
      if ( cd "$sec" && sh scripts/handoff.sh --push --dryrun >/dev/null 2>&1 ); then
        bad "密钥模式: $1 未阻断"
      else
        ok "密钥模式: $1 阻断"
      fi
      rm -f "$sec/handoff/zz-sec-$1.md"
    }
    sec_reg_pass() {
      printf '%s\n' "$2" > "$sec/handoff/zz-sec-$1.md"
      if ( cd "$sec" && sh scripts/handoff.sh --push --dryrun >/dev/null 2>&1 ); then
        ok "密钥抑制: $1 放行"
      else
        bad "密钥抑制: $1 误报"
      fi
      rm -f "$sec/handoff/zz-sec-$1.md"
    }
    sec_reg_fail_type() {
      printf '%s\n' "$3" > "$sec/handoff/zz-sec-$1.md"
      sec_type_out=$( cd "$sec" && sh scripts/handoff.sh --push --dryrun 2>&1 ); sec_type_rc=$?
      if [ "$sec_type_rc" -eq 1 ] \
        && printf '%s' "$sec_type_out" | grep -q "secret:$2" \
        && ! printf '%s' "$sec_type_out" | grep -q 'sk-abcdefghijklmnopqrstuvwx'; then
        ok "密钥模式: $1 阻断且仅报类型"
      else
        bad "密钥模式: $1 未阻断/类型不符/泄露 rc=$sec_type_rc"
      fi
      rm -f "$sec/handoff/zz-sec-$1.md"
    }
    sec_reg_fail ghp 'token: ghp_abcdefghijklmnopqrstuvwxyz0123456789'
    sec_reg_fail akia 'aws = AKIAIOSFODNN7EXAMPLE'
    sec_reg_fail privkey '-----BEGIN RSA PRIVATE KEY-----'
    sec_reg_fail access 'access_key = "abcdefgh12345678"'
    sec_reg_fail_type sk_bol api_key 'sk-abcdefghijklmnopqrstuvwx'
    sec_reg_fail_type sk_quote api_key '"sk-abcdefghijklmnopqrstuvwx"'
    sec_reg_fail_type sk_space api_key 'token: sk-abcdefghijklmnopqrstuvwx'
    sec_reg_fail_type sk_eq api_key 'token=sk-abcdefghijklmnopqrstuvwx'
    sec_reg_fail_type sk_colon api_key 'token:sk-abcdefghijklmnopqrstuvwx'
    sec_reg_pass templ 'token: ${TOKEN}'
    sec_reg_pass redacted 'token: REDACTED_VALUE'
    sec_reg_pass commitref 'token: commit:abc123def456'
    sec_reg_pass cssclass '取样：.ask-doubao-entry-onboarding'
    sec_reg_pass skprefix_letter 'mask-sk-abcdefghijklmnopqrstuvwx'
    sk_pre='sk-'
    sec_reg_pass skprefix_digit "1${sk_pre}jvloyhilqoneqmcjvcfzcxvr"
    sec_reg_pass skprefix_underscore '_sk-abcdefghijklmnopqrstuvwx'
    sec_reg_pass skprefix_hyphen '-sk-abcdefghijklmnopqrstuvwx'
  else
    bad "密钥门禁: 临时仓初始化失败"
  fi
else
  sk "密钥门禁: 无 git/tar，跳过"
fi

# 12. 交接状态门禁（安装副本无 .git，push_dir=临时项目）
installed_handoff=$tmp/skills/multi-agent-task-handoff/scripts/handoff.sh
if [ -f "$installed_handoff" ] && command -v git >/dev/null 2>&1; then
  hcfg=$tmp/hscfg
  mkdir -p "$hcfg"
  hs_setup() {
    hp=$tmp/hs-$1
    rm -rf "$hp"
    mkdir -p "$hp/handoff"
    ( cd "$hp" && git init -q -b main && git config user.email test@example.com && git config user.name test ) >/dev/null 2>&1
    printf '# card\n\n## 现在在哪\n- ok\n' > "$hp/handoff/CONTEXT.md"
    printf '# prompt\n' > "$hp/handoff/PROMPT.md"
    ( cd "$hp" && git add -A && git commit -qm init ) >/dev/null 2>&1
  }
  hs_run() { ( cd "$hp" && AGENT_CONFIG="$hcfg" sh "$installed_handoff" "$@" 2>&1 ); }

  hs_setup fresh
  out=$(hs_run --push --dryrun); rc=$?
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'result: OK'; then ok "handoff: 干净卡片 OK"; else bad "handoff: 干净卡片 rc=$rc $out"; fi

  hs_setup nohand
  ( cd "$hp" && rm -rf handoff && git add -A && git commit -qm nohand ) >/dev/null 2>&1
  out=$(hs_run --push --dryrun); rc=$?
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'result: OK' && ! printf '%s' "$out" | grep -q 'FAIL'; then ok "handoff: 无卡片不误报"; else bad "handoff: 无卡片误报 rc=$rc $out"; fi

  hs_setup stale
  sleep 1
  printf '\n- new\n' >> "$hp/handoff/CONTEXT.md"
  out=$(hs_run --push --dryrun); rc=$?
  if [ "$rc" -eq 1 ] && printf '%s' "$out" | grep -q 'prompt-stale'; then ok "handoff: PROMPT 旧阻断"; else bad "handoff: PROMPT 旧未阻断 rc=$rc $out"; fi

  hs_setup dirty
  printf '\n- new\n' >> "$hp/handoff/CONTEXT.md"
  sleep 1
  touch "$hp/handoff/PROMPT.md"
  out=$(hs_run --push --dryrun); rc=$?
  if [ "$rc" -eq 1 ] && printf '%s' "$out" | grep -q 'context-dirty'; then ok "handoff: CONTEXT 未提交阻断"; else bad "handoff: CONTEXT 未提交未阻断 rc=$rc $out"; fi

  hs_setup limit
  { printf '# card\n\n## 坑与约束\n'; i=1; while [ "$i" -le 11 ]; do printf '%s\n' "- pit $i"; i=$((i+1)); done; i=1; while [ "$i" -le 87 ]; do printf 'line %s\n' "$i"; i=$((i+1)); done; } > "$hp/handoff/CONTEXT.md"
  ( cd "$hp" && git add -A && git commit -qm limit ) >/dev/null 2>&1
  touch "$hp/handoff/PROMPT.md"
  out=$(hs_run --push --dryrun); rc=$?
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'context-lines' && printf '%s' "$out" | grep -q 'context-pits'; then ok "handoff: 限额 WARN"; else bad "handoff: 限额未报 rc=$rc $out"; fi

  hs_setup limitnum11
  { printf '# card\n\n## 坑与约束\n'; i=1; while [ "$i" -le 11 ]; do printf '%s\n' "$i. pit $i"; i=$((i+1)); done; } > "$hp/handoff/CONTEXT.md"
  ( cd "$hp" && git add -A && git commit -qm limitnum11 ) >/dev/null 2>&1
  touch "$hp/handoff/PROMPT.md"
  out=$(hs_run --push --dryrun); rc=$?
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'context-pits'; then ok "handoff: 编号坑限额 WARN"; else bad "handoff: 编号坑未报 rc=$rc $out"; fi

  hs_setup limitnum10
  { printf '# card\n\n## 坑与约束\n'; i=1; while [ "$i" -le 10 ]; do printf '%s\n' "$i. pit $i"; i=$((i+1)); done; } > "$hp/handoff/CONTEXT.md"
  ( cd "$hp" && git add -A && git commit -qm limitnum10 ) >/dev/null 2>&1
  touch "$hp/handoff/PROMPT.md"
  out=$(hs_run --push --dryrun); rc=$?
  if [ "$rc" -eq 0 ] && ! printf '%s' "$out" | grep -q 'context-pits'; then ok "handoff: 编号坑 10 不误报"; else bad "handoff: 编号坑 10 误报 rc=$rc $out"; fi

  hs_setup behind
  if touch -d '2026-01-01 00:00:00' "$hp/handoff/CONTEXT.md" 2>/dev/null \
    && touch -d '2026-01-01 00:01:00' "$hp/handoff/PROMPT.md" 2>/dev/null \
    && ( cd "$hp" && GIT_AUTHOR_DATE='2026-01-01T00:00:00' GIT_COMMITTER_DATE='2026-01-01T00:00:00' git commit -q --amend --no-edit ) >/dev/null 2>&1 \
    && mkdir -p "$hp/docs" && printf 'd\n' > "$hp/docs/d.md" \
    && ( cd "$hp" && git add docs/d.md && GIT_AUTHOR_DATE='2026-01-02T00:00:00' GIT_COMMITTER_DATE='2026-01-02T00:00:00' git commit -qm docs ) >/dev/null 2>&1; then
    out=$(hs_run --push --dryrun); rc=$?
    if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'card-behind-repo'; then ok "handoff: 仓库领先卡片 WARN"; else bad "handoff: 仓库领先未报 rc=$rc $out"; fi
  else
    sk "handoff: behind 需要 touch -d，跳过"
  fi

  hs_setup ignored
  printf 'handoff/\n' > "$hp/.gitignore"
  ( cd "$hp" && git rm -rq --cached handoff && git add .gitignore && git commit -qm ignore ) >/dev/null 2>&1
  printf '\n- new\n' >> "$hp/handoff/CONTEXT.md"
  sleep 1
  touch "$hp/handoff/PROMPT.md"
  out=$(hs_run --push --dryrun); rc=$?
  if [ "$rc" -eq 0 ] && ! printf '%s' "$out" | grep -q 'context-dirty'; then ok "handoff: ignore 跳过 dirty"; else bad "handoff: ignore 误报 rc=$rc $out"; fi

  nongit=$tmp/hs-nongit
  rm -rf "$nongit"
  mkdir -p "$nongit/handoff"
  printf '# card\n' > "$nongit/handoff/CONTEXT.md"
  printf '# prompt\n' > "$nongit/handoff/PROMPT.md"
  out=$( cd "$nongit" && AGENT_CONFIG="$hcfg" sh "$installed_handoff" --push --dryrun 2>&1 ); rc=$?
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q '非 git'; then ok "handoff: 非 git dryrun"; else bad "handoff: 非 git dryrun rc=$rc $out"; fi

  hs_setup pushnoh
  ( cd "$hp" && rm -rf handoff && git add -A && git commit -qm nohand ) >/dev/null 2>&1
  git init -q --bare "$tmp/hs-remote-noh.git"
  ( cd "$hp" && git remote add origin "$tmp/hs-remote-noh.git" && git push -qu origin main ) >/dev/null 2>&1
  out=$(hs_run --push); rc=$?
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q '已推送'; then ok "handoff: 无卡片 push 不误伤"; else bad "handoff: 无卡片 push rc=$rc $out"; fi

  hs_setup pushstale
  git init -q --bare "$tmp/hs-remote-stale.git"
  ( cd "$hp" && git remote add origin "$tmp/hs-remote-stale.git" && git push -qu origin main ) >/dev/null 2>&1
  before=$(git -C "$tmp/hs-remote-stale.git" rev-list --count HEAD 2>/dev/null || echo 0)
  sleep 1
  printf '\n- new\n' >> "$hp/handoff/CONTEXT.md"
  out=$(hs_run --push); rc=$?
  after=$(git -C "$tmp/hs-remote-stale.git" rev-list --count HEAD 2>/dev/null || echo 0)
  if [ "$rc" -eq 1 ] && [ "$before" = "$after" ]; then ok "handoff: 旧卡 push 阻断"; else bad "handoff: 旧卡 push rc=$rc before=$before after=$after"; fi

  hs_setup pushok
  git init -q --bare "$tmp/hs-remote-ok.git"
  ( cd "$hp" && git remote add origin "$tmp/hs-remote-ok.git" && git push -qu origin main ) >/dev/null 2>&1
  out=$(hs_run --push); rc=$?
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q '已推送'; then ok "handoff: 干净卡片 push"; else bad "handoff: 干净卡片 push rc=$rc $out"; fi
else
  sk "handoff 门禁: 无安装副本或 git，跳过"
fi

# 13. 交接状态门禁的边界与回归（仅补测试，不改门禁逻辑）
hskill=$tmp/skills/multi-agent-task-handoff/scripts/handoff.sh
if [ -f "$hskill" ] && command -v git >/dev/null 2>&1; then
  hxcfg=$tmp/hxcfg
  mkdir -p "$hxcfg"
  hx_setup() {
    hx=$tmp/hx-$1
    rm -rf "$hx"
    mkdir -p "$hx/handoff"
    ( cd "$hx" && git init -q -b main && git config user.email test@example.com && git config user.name test ) >/dev/null 2>&1
    printf '# card\n\n## 现在在哪\n- ok\n' > "$hx/handoff/CONTEXT.md"
    printf '# prompt\n' > "$hx/handoff/PROMPT.md"
    printf 'r\n' > "$hx/README.md"
  }
  hx_run() { ( cd "$hx" && AGENT_CONFIG="$hxcfg" sh "$hskill" "$@" 2>&1 ); }

  hx_setup rec11
  { printf '# card\n\n## 交接记录\n'; i=1; while [ "$i" -le 11 ]; do printf '%s\n' "- 2026-01-01 r$i"; i=$((i+1)); done; } > "$hx/handoff/CONTEXT.md"
  sleep 1
  touch "$hx/handoff/PROMPT.md"
  ( cd "$hx" && git add -A && git commit -qm rec11 ) >/dev/null 2>&1
  out=$(hx_run --push --dryrun); rc=$?
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'context-records'; then ok "边界: 11 条记录 WARN"; else bad "边界: 11 条记录 rc=$rc $out"; fi

  hx_nop=$tmp/hx-nop
  rm -rf "$hx_nop"
  mkdir -p "$hx_nop/handoff"
  ( cd "$hx_nop" && git init -q -b main && git config user.email test@example.com && git config user.name test ) >/dev/null 2>&1
  printf '# card\n' > "$hx_nop/handoff/CONTEXT.md"
  printf 'r\n' > "$hx_nop/README.md"
  ( cd "$hx_nop" && git add -A && git commit -qm init ) >/dev/null 2>&1
  git init -q --bare "$tmp/hx-nop-remote.git"
  ( cd "$hx_nop" && git remote add origin "$tmp/hx-nop-remote.git" && git push -qu origin main ) >/dev/null 2>&1
  printf 'more\n' >> "$hx_nop/README.md"
  ( cd "$hx_nop" && git add README.md && git commit -qm more ) >/dev/null 2>&1
  hx=$hx_nop
  out=$(hx_run --push); rc=$?
  nop_after=$(git -C "$tmp/hx-nop-remote.git" rev-list --count refs/heads/main 2>/dev/null || echo 0)
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'prompt-missing' && [ "$nop_after" -eq 2 ]; then
    ok "边界: PROMPT 缺失只 WARN 且 push 成功"
  else
    bad "边界: PROMPT 缺失 rc=$rc remote=$nop_after $out"
  fi

  if command -v tar >/dev/null 2>&1; then
    if [ -f handoff/PROMPT.md ]; then
      hx_save=$tmp/hx-save
      rm -rf "$hx_save"
      mkdir -p "$hx_save"
      if (cd "$repo" && tar -cf - --exclude=.git --exclude=.skill-version --exclude=.skill-sync-paths .) | (cd "$hx_save" && tar -xf -) 2>/dev/null \
        && ( cd "$hx_save" && git init -q -b main && git config user.email test@example.com && git config user.name test && git add -A && git commit -qm init ) >/dev/null 2>&1; then
        printf '\n- new\n' >> "$hx_save/handoff/CONTEXT.md"
        before=$(git -C "$hx_save" rev-list --count HEAD 2>/dev/null || echo 0)
        save_out=$( cd "$hx_save" && sh scripts/handoff.sh --save 2>&1 ); save_rc=$?
        after=$(git -C "$hx_save" rev-list --count HEAD 2>/dev/null || echo 0)
        if [ "$save_rc" -eq 1 ] \
          && printf '%s' "$save_out" | grep -q 'prompt-stale' \
          && printf '%s' "$save_out" | grep -q '交接状态未就绪，未暂存、未提交' \
          && [ "$before" = "$after" ]; then
          ok "边界: --save precommit 旧 PROMPT 阻断且未提交"
        else
          bad "边界: --save precommit rc=$save_rc before=$before after=$after $save_out"
        fi
      else
        bad "边界: --save precommit 临时仓初始化失败"
      fi
    else
      sk "边界: --save precommit 需 PROMPT，安装副本跳过"
    fi
  else
    sk "边界: --save precommit 无 tar，跳过"
  fi

  hx_setup same
  ( cd "$hx" && git add -A && git commit -qm all ) >/dev/null 2>&1
  out=$(hx_run --push --dryrun); rc=$?
  if [ "$rc" -eq 0 ] && ! printf '%s' "$out" | grep -q 'card-behind-repo'; then
    ok "边界: 同提交代码+CONTEXT 不报 behind"
  else
    bad "边界: 同提交误报 behind rc=$rc $out"
  fi

  hx_setup tol
  if ( cd "$hx" && GIT_AUTHOR_DATE='2026-01-01T00:00:00' GIT_COMMITTER_DATE='2026-01-01T00:00:00' git add -A && GIT_AUTHOR_DATE='2026-01-01T00:00:00' GIT_COMMITTER_DATE='2026-01-01T00:00:00' git commit -qm init ) >/dev/null 2>&1 \
    && touch -d '2026-01-01 00:00:00' "$hx/handoff/CONTEXT.md" 2>/dev/null \
    && touch -d '2026-01-01 00:00:01' "$hx/handoff/PROMPT.md" 2>/dev/null; then
    mkdir -p "$hx/docs"
    printf 'a\n' > "$hx/docs/a.md"
    ( cd "$hx" && git add docs/a.md && GIT_AUTHOR_DATE='2026-01-01T00:00:30' GIT_COMMITTER_DATE='2026-01-01T00:00:30' git commit -qm a ) >/dev/null 2>&1
    out=$(hx_run --push --dryrun); rc=$?
    if [ "$rc" -eq 0 ] && ! printf '%s' "$out" | grep -q 'card-behind-repo'; then
      ok "边界: 60s 容差内不报 behind"
    else
      bad "边界: 60s 容差内误报 rc=$rc $out"
    fi
    printf 'b\n' > "$hx/docs/b.md"
    ( cd "$hx" && git add docs/b.md && GIT_AUTHOR_DATE='2026-01-01T00:02:00' GIT_COMMITTER_DATE='2026-01-01T00:02:00' git commit -qm b ) >/dev/null 2>&1
    out=$(hx_run --push --dryrun); rc=$?
    if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'card-behind-repo'; then
      ok "边界: 超过 60s 报 behind"
    else
      bad "边界: 超过 60s 未报 rc=$rc $out"
    fi
  else
    sk "边界: 60s 容差需要 touch -d / 固定提交时间，跳过"
  fi

  hx_setup b100
  { printf '# card\n\n## 交接记录\n'; i=1; while [ "$i" -le 10 ]; do printf '%s\n' "- 2026-01-01 r$i"; i=$((i+1)); done; printf '\n## 坑与约束\n'; i=1; while [ "$i" -le 10 ]; do printf '%s\n' "- p$i"; i=$((i+1)); done; i=1; while [ "$i" -le 75 ]; do printf 'line %s\n' "$i"; i=$((i+1)); done; } > "$hx/handoff/CONTEXT.md"
  sleep 1
  touch "$hx/handoff/PROMPT.md"
  ( cd "$hx" && git add -A && git commit -qm b100 ) >/dev/null 2>&1
  out=$(hx_run --push --dryrun); rc=$?
  if [ "$rc" -eq 0 ] && ! printf '%s' "$out" | grep -qE 'context-lines|context-records|context-pits'; then
    ok "边界: 100 行/10 记录/10 坑不报限额"
  else
    bad "边界: 100/10/10 误报 rc=$rc $out"
  fi
else
  sk "边界: 无安装副本或 git，跳过"
fi

# 汇总
if [ "$fail" -eq 0 ]; then
  printf 'result: PASS（PASS=%s FAIL=0 SKIP=%s）\n' "$pass" "$skip"
  exit 0
fi
printf 'result: FAIL（PASS=%s FAIL=%s SKIP=%s）\n' "$pass" "$fail" "$skip"
exit 1
