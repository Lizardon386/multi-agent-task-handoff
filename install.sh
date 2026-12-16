#!/bin/sh
# 只负责安装：把当前 HEAD 装到“当前宿主”的 skill 目录。
# 运行时诊断/同步见 handoff.sh。宿主靠环境变量识别，识别不出就退出，不猜目录。

set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P) || { echo "错误: 找不到脚本所在目录" >&2; exit 1; }
repo=$script_dir
[ -f "$repo/SKILL.md" ] || { echo "错误: 脚本必须放在仓库根目录（找不到 SKILL.md）" >&2; exit 1; }
[ -f "$repo/scripts/lib.sh" ] || { echo "错误: 缺少 scripts/lib.sh" >&2; exit 1; }
. "$repo/scripts/lib.sh"

dry=0
force=0
register=1
host_arg=
target_arg=

usage() {
  cat <<'EOF'
用法: bash install.sh [选项]

只安装，不做诊断或副本同步；诊断/同步用 handoff.sh。

按环境变量识别当前宿主，只给它安装：
  Qoder        QODER_CONFIG_DIR / QODERCN_CONFIG_DIR
  Claude Code  CLAUDECODE / CLAUDE_CONFIG_DIR
  Codex        CODEX_HOME
  OpenCode     OPENCODE / OPENCODE_CONFIG_DIR
  ZCode        ZCODE_CONFIG_DIR / ZCODE_APP_VERSION
  Trae CN      TRAE_USER_DATA_DIR / TRAE_CONFIG_DIR
  WorkBuddy    CODEBUDDY_HOST=workbuddy* / WORKBUDDY_CONFIG_DIR / CODEBUDDY_CONFIG_DIR

安装目录 = <宿主配置目录>/skills/multi-agent-task-handoff
源可以是 git 克隆、带 .skill-release 的发布包解压目录，或普通非 git 副本（后两种装工作树）；
发布包源会记录 version，并允许登记 sync-paths。

选项:
  --dryrun        只打印将要做什么，不写文件
  --host NAME      qoder | claude | codex | opencode | zcode | workbuddy | trae（识别不出时显式指定）
  --target DIR     直接指定安装目录（与 --host 二选一）
  --force          覆盖没有 .skill-version 的非空目录
  --noregister    不把目标写进 $AGENT_CONFIG/sync-paths
  -h, --help       显示本表

退出码: 0 成功 / 1 用法或环境错误 / 2 识别不出宿主
EOF
}

die() { printf '%s\n' "错误: $*" >&2; exit 1; }
usage_die() { printf '%s\n' "错误: $*" >&2; usage >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --dryrun) dry=1 ;;
    --force) force=1 ;;
    --noregister) register=0 ;;
    --host) [ $# -ge 2 ] || usage_die "--host 需要一个值"; host_arg=$2; shift ;;
    --host=*) host_arg=${1#*=} ;;
    --target) [ $# -ge 2 ] || usage_die "--target 需要一个值"; target_arg=$2; shift ;;
    --target=*) target_arg=${1#*=} ;;
    -h|--help) usage; exit 0 ;;
    *) usage_die "未知参数 $1" ;;
  esac
  shift
done

if [ -n "$target_arg" ] && [ -n "$host_arg" ]; then
  usage_die "--host 与 --target 只能用一个"
fi

repo_real=$(CDPATH= cd -- "$repo" && pwd -P)

name=$(sed -n 's/^name:[[:space:]]*//p' "$repo/SKILL.md" | head -1 | tr -d '\r')
[ "$name" = "$skill_id" ] || die "SKILL.md 的 name 应为 $skill_id（实际: ${name:-空}）"

resolve_paths

target_abs() {
  d=$(dirname -- "$1")
  b=$(basename -- "$1")
  case "$d" in
    /*) ;;
    *) d=$PWD/$d ;;
  esac
  if [ -d "$d" ]; then
    d=$(CDPATH= cd -- "$d" && pwd -P)
  fi
  printf '%s/%s\n' "${d%/}" "$b"
}

if [ -n "$target_arg" ]; then
  host=manual
  target_in=$(to_unix "$target_arg")
elif [ -n "$host_arg" ]; then
  case "$host_arg" in
    qoder|claude|codex|opencode|zcode|workbuddy|trae) ;;
    *) usage_die "--host 只支持 qoder/claude/codex/opencode/zcode/workbuddy/trae" ;;
  esac
  host=$host_arg
  cfg=$(default_cfg "$host") || die "无法确定 $host 的配置目录"
  cfg_src=--host
  target_in=$cfg/skills/$skill_id
elif detect_host; then
  target_in=$cfg/skills/$skill_id
else
  cat >&2 <<'EOF'
识别不出当前宿主。已检查: CODEBUDDY_HOST, WORKBUDDY_CONFIG_DIR, CODEBUDDY_CONFIG_DIR, QODER_CONFIG_DIR, QODERCN_CONFIG_DIR, CLAUDE_CONFIG_DIR, CLAUDECODE, CODEX_HOME, OPENCODE, OPENCODE_CONFIG_DIR, ZCODE_CONFIG_DIR, ZCODE_APP_VERSION, TRAE_CONFIG_DIR, TRAE_USER_DATA_DIR, TRAE_CHAT_SESSION_ID。
请用 --host qoder|claude|codex|opencode|zcode|workbuddy|trae 或 --target DIR 指定。
EOF
  exit 2
fi

if [ "$host" != manual ]; then
  cfg=$(to_unix "$cfg")
  [ -d "$cfg" ] || die "宿主配置目录不存在: $cfg（可用 --target 指定）"
  target_in=$cfg/skills/$skill_id
fi

target=$(target_abs "$target_in")
base=$(basename -- "$target")
[ "$base" = "$skill_id" ] || die "目标目录名必须是 $skill_id: $target"
case "$target" in
  "$repo_real"|"$repo_real"/*) die "拒绝安装到源仓库内: $target" ;;
  /|"$HOME"|"$HOME"/) die "目标不安全: $target" ;;
esac

is_git=1
if ! git -C "$repo" rev-parse --git-dir >/dev/null 2>&1; then
  is_git=0
fi
release=0
rel_version=
rel_commit=
if [ "$is_git" = 1 ]; then
  full_commit=$(git -C "$repo" rev-parse HEAD) || die "读不到 HEAD"
  commit=$(printf '%s' "$full_commit" | cut -c1-7)
  dirty=$(git -C "$repo" status --porcelain)
  rel_version=$(git -C "$repo" describe --tags --exact-match HEAD 2>/dev/null || true)
  case "$rel_version" in
    v[0-9]*.[0-9]*.[0-9]*) rel_version=${rel_version#v} ;;
    *) rel_version= ;;
  esac
  case "$rel_version" in
    *[!0-9.]*) rel_version= ;;
  esac
elif [ -f "$repo/.skill-release" ]; then
  release=1
  while IFS= read -r kv; do
    case "$kv" in
      version=*) rel_version=${kv#version=} ;;
      commit=*) rel_commit=${kv#commit=} ;;
    esac
  done < "$repo/.skill-release"
  [ -n "$rel_version" ] || die ".skill-release 缺少 version: $repo/.skill-release"
  case "$rel_commit" in
    ''|*[!0-9a-f]*) die ".skill-release 的 commit 不是十六进制: $repo/.skill-release" ;;
  esac
  full_commit=$rel_commit
  commit=$(printf '%.7s' "$full_commit")
  dirty=
else
  full_commit=unknown
  commit=unknown
  dirty=
fi

state=安装
if [ -e "$target" ] && [ ! -d "$target" ]; then
  die "目标已存在且不是目录: $target"
fi
if [ -d "$target" ]; then
  if [ -f "$target/.skill-version" ]; then
    state=更新
  elif [ -z "$(ls -A "$target" 2>/dev/null)" ]; then
    state=安装
  else
    [ "$force" = 1 ] || die "非托管目录且非空: $target（确认后加 --force）"
    state=覆盖
  fi
fi

# 本地改动判定：有 .skill-manifest 按它校验；无 manifest 的旧副本/覆盖目录保守备份一次。
m_drift=0
if [ -d "$target" ] && [ "$state" != 安装 ]; then
  if [ "$state" = 覆盖 ] || [ ! -f "$target/.skill-manifest" ]; then
    m_drift=1
  else
    while IFS= read -r mline; do
      [ -n "$mline" ] || continue
      msum=$(printf '%s\n' "$mline" | cut -f1)
      mrel=$(printf '%s\n' "$mline" | cut -f2-)
      if [ ! -f "$target/$mrel" ]; then m_drift=1; break; fi
      mcur=$(cksum < "$target/$mrel" 2>/dev/null | awk '{print $1" "$2}')
      if [ "$mcur" != "$msum" ]; then m_drift=1; break; fi
    done < "$target/.skill-manifest"
    if [ "$m_drift" = 0 ]; then
      mt1=$(mktemp) || die "mktemp 失败"
      mt2=$(mktemp) || die "mktemp 失败"
      ( cd "$target" && find . -type f ! -name .skill-version ! -name .skill-manifest | sed 's|^\./||' | sort ) > "$mt1"
      cut -f2- "$target/.skill-manifest" | sort > "$mt2"
      if ! diff -u "$mt2" "$mt1" >/dev/null; then m_drift=1; fi
      rm -f "$mt1" "$mt2"
    fi
  fi
fi

reg=$(to_reg "$target")
if [ "$register" != 1 ]; then
  reg_line="跳过（--noregister）"
elif [ "$is_git" = 0 ] && [ "$release" = 0 ]; then
  reg_line="跳过（非 git 源）"
elif [ -f "$paths_file" ] && grep -Fqx "$reg" "$paths_file"; then
  reg_line="已在 sync-paths"
else
  reg_line="会追加到 sync-paths -> $reg"
fi
cfg_file=$config_dir/config.toml
caps_file=$config_dir/AGENT_CAPABILITIES.md
if [ "$is_git" = 1 ]; then
  src_line="$commit${rel_version:+（v$rel_version）}${dirty:+（工作树有未提交改动，只装 HEAD）}"
elif [ "$release" = 1 ]; then
  src_line="v$rel_version（发布包，commit $commit）"
else
  src_line="unknown（非 git 副本，装工作树）"
fi

if [ "$dry" = 1 ]; then
  printf '宿主: %s%s；目标: %s；动作: %s\n' "$host" "${cfg_src:+ ($cfg_src)}" "$target" "$state"
  printf '源: %s；登记: %s\n' "$src_line" "$reg_line"
  if [ -f "$cfg_file" ]; then cfg_txt="配置已存在"; else cfg_txt="配置会创建"; fi
  if [ -f "$caps_file" ]; then caps_txt="能力表已存在"; else caps_txt="能力表会创建"; fi
  printf '%s；%s\n' "$cfg_txt" "$caps_txt"
  if [ "$m_drift" = 1 ]; then
    echo "本地改动: 有（安装时会先备份到 $config_dir/backups/）"
  else
    echo "本地改动: 无"
  fi
  echo "（dry-run，未写文件）"
  exit 0
fi

printf '宿主: %s%s\n' "$host" "${cfg_src:+ ($cfg_src)}"
printf '目标: %s\n' "$target"
printf '源:   %s\n' "$src_line"
printf '动作: %s\n' "$state"
printf '登记: %s\n' "$reg_line"
if [ -f "$cfg_file" ]; then
  echo "配置: 已存在 $cfg_file（不覆盖）"
else
  echo "配置: 会创建 $cfg_file"
fi
if [ -f "$caps_file" ]; then
  echo "能力表: 已存在 $caps_file（不覆盖）"
else
  echo "能力表: 会创建 $caps_file（模板，待 --probe 填充）"
fi

if [ "$host" != manual ]; then
  mkdir -p "$cfg/skills" || die "无法创建 $cfg/skills"
fi

if [ "$m_drift" = 1 ]; then
  backup_root=$config_dir/backups
  bname=$skill_id-$(date '+%Y%m%d-%H%M%S')
  bdest=$backup_root/$bname
  bn=1
  while [ -e "$bdest" ]; do bdest=$backup_root/$bname-$bn; bn=$((bn + 1)); done
  mkdir -p "$backup_root" || die "无法创建备份目录: $backup_root"
  cp -R "$target" "$bdest" || die "备份旧副本失败: $target"
  echo "备份: 已备份本地改动 -> $bdest"
fi

rm -rf "$target" || die "删除旧目录失败: $target"
mkdir -p "$target" || die "创建目录失败: $target"
if [ "$is_git" = 1 ]; then
  git -C "$repo" archive HEAD | tar -x -C "$target" || die "解包失败: $target"
else
  ( cd "$repo" && tar -cf - --exclude=.git --exclude=.skill-release --exclude=.skill-sync-paths --exclude=.skill-version --exclude=.skill-manifest . ) | tar -xf - -C "$target" || die "复制失败: $target"
fi
[ -f "$target/SKILL.md" ] || die "安装后缺少 SKILL.md: $target"

exp=$(mktemp) || die "mktemp 失败"
act=$(mktemp) || die "mktemp 失败"
trap 'rm -f "$exp" "$act"' EXIT
if [ "$is_git" = 1 ]; then
  git -C "$repo" -c core.quotePath=false ls-tree -r --name-only HEAD | sort > "$exp"
else
  ( cd "$repo" && find . -type f ! -path './.git/*' ! -name '.git' ! -name '.skill-release' ! -name '.skill-sync-paths' ! -name '.skill-version' ! -name '.skill-manifest' | sed 's|^\./||' | sort ) > "$exp"
fi
( cd "$target" && find . -type f ! -name .skill-version ! -name .skill-manifest | sed 's|^\./||' | sort ) > "$act"
if ! diff -u "$exp" "$act" >/dev/null; then
  diff -u "$exp" "$act" | sed -n '1,20p' >&2
  die "安装校验失败：文件清单与 HEAD 不一致"
fi

if [ -n "$rel_version" ]; then
  printf 'commit=%s\nsource=%s\nversion=%s\n' "$full_commit" "$repo_real" "$rel_version" > "$target/.skill-version" || die "写 .skill-version 失败"
else
  printf 'commit=%s\nsource=%s\n' "$full_commit" "$repo_real" > "$target/.skill-version" || die "写 .skill-version 失败"
fi

mf_tmp=$(mktemp) || die "mktemp 失败"
( cd "$target" && find . -type f ! -name .skill-version ! -name .skill-manifest | sed 's|^\./||' | sort | while IFS= read -r rel; do
    printf '%s\t%s\n' "$(cksum < "$rel" | awk '{print $1" "$2}')" "$rel"
  done ) > "$mf_tmp" || { rm -f "$mf_tmp"; die "生成文件清单失败: $target"; }
mv "$mf_tmp" "$target/.skill-manifest" || { rm -f "$mf_tmp"; die "写 .skill-manifest 失败: $target"; }

if [ ! -f "$cfg_file" ]; then
  if mkdir -p "$config_dir" 2>/dev/null; then
    if [ -f "$repo/assets/config.toml.tpl" ]; then
      cp "$repo/assets/config.toml.tpl" "$cfg_file" || echo "警告: 写配置失败 $cfg_file" >&2
      echo "配置: 已创建 $cfg_file"
    else
      echo "警告: 缺少 assets/config.toml.tpl" >&2
    fi
  else
    echo "警告: 无法创建配置目录 $config_dir" >&2
  fi
fi

if [ ! -f "$caps_file" ]; then
  if mkdir -p "$config_dir" 2>/dev/null; then
    if [ -f "$repo/assets/AGENT_CAPABILITIES.md.tpl" ]; then
      cp "$repo/assets/AGENT_CAPABILITIES.md.tpl" "$caps_file" || echo "警告: 写能力表失败 $caps_file" >&2
      echo "能力表: 已创建 $caps_file（模板，待 --probe 填充）"
    else
      echo "警告: 缺少 assets/AGENT_CAPABILITIES.md.tpl" >&2
    fi
  else
    echo "警告: 无法创建配置目录 $config_dir" >&2
  fi
fi

if [ "$register" = 1 ] && { [ "$is_git" = 1 ] || [ "$release" = 1 ]; }; then
  migrate_paths_file
  mkdir -p "$config_dir" 2>/dev/null || true
  [ -f "$paths_file" ] || : > "$paths_file"
  if grep -Fqx "$reg" "$paths_file"; then
    echo "已在 sync-paths: $reg"
  else
    if [ -s "$paths_file" ] && [ "$(tail -c1 "$paths_file" | wc -l)" -eq 0 ]; then
      printf '\n' >> "$paths_file"
    fi
    printf '%s\n' "$reg" >> "$paths_file" || die "写 sync-paths 失败"
    echo "已登记到 sync-paths: $reg"
  fi
fi

echo "完成: $skill_id $commit -> $target"
