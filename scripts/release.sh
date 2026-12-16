#!/bin/sh
# 维护者发布脚本：从 git tag 构建发布包（tar.gz / zip / SHA256SUMS）。
# 版本号唯一来源是 tag（vX.Y.Z）；包内注入 .skill-release（version / commit / tag）。

set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P) || { echo "错误: 找不到脚本所在目录" >&2; exit 1; }
repo=$(CDPATH= cd -- "$script_dir/.." && pwd -P) || { echo "错误: 找不到仓库根" >&2; exit 1; }
[ -f "$repo/SKILL.md" ] || { echo "错误: 脚本必须放在仓库 scripts/ 下（上层缺少 SKILL.md）" >&2; exit 1; }
. "$repo/scripts/lib.sh"

usage() {
  cat <<'EOF'
用法: sh scripts/release.sh [--tag vX.Y.Z] [--out DIR]

从已存在的 git tag 构建发布包（tag 必须指向 HEAD，工作树必须干净）：
  multi-agent-task-handoff-<version>.tar.gz
  multi-agent-task-handoff-<version>.zip
  SHA256SUMS

输出目录默认 dist/；version 取 tag 去掉前缀 v。包内根为 multi-agent-task-handoff/，
内容为 git archive <tag> 加上注入的 .skill-release（version / commit / tag）。
省略 --tag 时取 HEAD 上的 tag（git describe --tags --exact-match HEAD）。
EOF
}

die() { printf '%s\n' "错误: $*" >&2; exit 1; }

tag=
out=
while [ $# -gt 0 ]; do
  case "$1" in
    --tag) [ $# -ge 2 ] || die "--tag 需要一个值"; tag=$2; shift ;;
    --tag=*) tag=${1#*=} ;;
    --out) [ $# -ge 2 ] || die "--out 需要一个值"; out=$2; shift ;;
    --out=*) out=${1#*=} ;;
    -h|--help) usage; exit 0 ;;
    *) die "未知参数 $1（--help 查看用法）" ;;
  esac
  shift
done

for c in git tar gzip; do
  command -v "$c" >/dev/null 2>&1 || die "需要 $c"
done
if ! command -v sha256sum >/dev/null 2>&1 && ! command -v shasum >/dev/null 2>&1; then
  die "需要 sha256sum 或 shasum"
fi
git -C "$repo" rev-parse --git-dir >/dev/null 2>&1 || die "必须在 git 源仓库运行"

if [ -n "$(git -C "$repo" status --porcelain)" ]; then
  die "工作树有未提交改动；先提交再发布"
fi

if [ -z "$tag" ]; then
  tag=$(git -C "$repo" describe --tags --exact-match HEAD 2>/dev/null) \
    || die "HEAD 没有 tag；先打 tag（git tag -a vX.Y.Z -m vX.Y.Z）或传 --tag"
fi
git -C "$repo" rev-parse -q --verify "refs/tags/$tag" >/dev/null 2>&1 || die "tag 不存在: $tag"
head_full=$(git -C "$repo" rev-parse HEAD) || die "读不到 HEAD"
tag_full=$(git -C "$repo" rev-parse "$tag^{commit}") || die "读不到 tag 指向的 commit: $tag"
if [ "$tag_full" != "$head_full" ]; then
  die "tag $tag 不指向 HEAD（$tag_full != $head_full）"
fi

case "$tag" in
  v*) version=${tag#v} ;;
  *) die "tag 必须形如 vX.Y.Z: $tag" ;;
esac
if ! printf '%s\n' "$version" | grep -qE '^[0-9]+\.[0-9]+\.[0-9]+$'; then
  die "tag 版本号必须形如 vX.Y.Z（数字.数字.数字）: $tag"
fi

if [ -n "$out" ]; then
  out=$(to_unix "$out")
else
  out=$repo/dist
fi
mkdir -p "$out" || die "无法创建输出目录: $out"
out=$(CDPATH= cd -- "$out" && pwd -P) || die "无法进入输出目录: $out"

tmp=$(mktemp -d) || die "mktemp 失败"
trap 'rm -rf "$tmp"' EXIT INT TERM

printf 'version=%s\ncommit=%s\ntag=%s\n' "$version" "$tag_full" "$tag" > "$tmp/.skill-release" || die "写 .skill-release 失败"

name="$skill_id-$version"
prefix="$skill_id"
# tar.gz：git archive 的 tar 流加 --add-file 注入 .skill-release，再 gzip
git -C "$repo" archive --format=tar --prefix="$prefix/" --add-file="$tmp/.skill-release" "$tag" | gzip -9 > "$out/$name.tar.gz" || die "构建 $name.tar.gz 失败"
# zip：git archive 原生 zip，不依赖外部 zip 命令
git -C "$repo" archive --format=zip --prefix="$prefix/" --add-file="$tmp/.skill-release" "$tag" -o "$out/$name.zip" || die "构建 $name.zip 失败"

[ -s "$out/$name.tar.gz" ] || die "输出为空: $name.tar.gz"
[ -s "$out/$name.zip" ] || die "输出为空: $name.zip"
tar -tzf "$out/$name.tar.gz" | grep -qx "$prefix/.skill-release" || die "tar.gz 缺少 $prefix/.skill-release"
if command -v unzip >/dev/null 2>&1; then
  unzip -Z1 "$out/$name.zip" | grep -qx "$prefix/.skill-release" || die "zip 缺少 $prefix/.skill-release"
fi

if command -v sha256sum >/dev/null 2>&1; then
  ( cd "$out" && sha256sum "$name.tar.gz" "$name.zip" > SHA256SUMS ) || die "生成 SHA256SUMS 失败"
else
  ( cd "$out" && shasum -a 256 "$name.tar.gz" "$name.zip" > SHA256SUMS ) || die "生成 SHA256SUMS 失败"
fi

printf '发布包: %s（tag %s，commit %s）\n' "$version" "$tag" "$tag_full"
printf '输出目录: %s\n' "$out"
printf '  %s\n  %s\n  %s\n' "$name.tar.gz" "$name.zip" "SHA256SUMS"
( cd "$out" && cat SHA256SUMS )
