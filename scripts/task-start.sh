#!/usr/bin/env bash
# Tạo worktrees/<name>/<repo> cho mỗi repo cần cho task, checkout từ
# origin/master mới nhất, chạy `make mod` trong từng worktree, rồi sinh
# worktrees/<name>/go.work để các repo của task thấy code local của nhau.
#
#   scripts/task-start.sh <name> <repo>...
#
# gopkg và gm-core luôn được thêm vào, để sửa thư viện và service cùng lúc mà
# không cần release. `make mod` chạy với GOWORK=off: go.mod của mỗi repo phải
# đúng với các version đã release, không phải với code local.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [ $# -lt 2 ]; then
  echo "usage: $0 <name> <repo>..." >&2
  exit 1
fi

name="$1"
shift
if ! [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "tên task chỉ gồm a-z, 0-9, '-': $name" >&2
  exit 1
fi

repos=(gopkg gm-core)
for r in "$@"; do
  [[ " ${repos[*]} " == *" $r "* ]] || repos+=("$r")
done

task_dir="$ROOT/worktrees/$name"

# Kiểm tra và fetch hết trước khi tạo gì, để không bỏ dở giữa chừng.
for r in "${repos[@]}"; do
  [ -e "$ROOT/$r/.git" ] || { echo "$r: không phải repo trong workspace" >&2; exit 1; }
  [ -e "$task_dir/$r" ] && continue
  if git -C "$ROOT/$r" show-ref --verify --quiet "refs/heads/$name"; then
    echo "$r: nhánh '$name' đã tồn tại" >&2
    exit 1
  fi
  git -C "$ROOT/$r" fetch --quiet origin master 2>/dev/null \
    || { echo "$r: origin chưa có nhánh master" >&2; exit 1; }
done

for r in "${repos[@]}"; do
  if [ -e "$task_dir/$r" ]; then
    echo "$r: đã có $task_dir/$r, bỏ qua"
    continue
  fi
  git -C "$ROOT/$r" worktree add --quiet --no-track -b "$name" "$task_dir/$r" origin/master
  echo "$r: tạo worktree từ origin/master"
done

for r in "${repos[@]}"; do
  if grep -q '^mod:' "$task_dir/$r/Makefile" 2>/dev/null; then
    echo "$r: make mod"
    GOWORK=off make -C "$task_dir/$r" --no-print-directory mod
  fi
done

# Sinh lại từ mọi repo đang có trong task, không chỉ repo của lần gọi này. Ghi tay
# thay cho `go work init`, vì lệnh đó lấy version của Go trên host.
{
  printf 'go 1.24.0\n\nuse (\n'
  for mod in "$task_dir"/*/go.mod; do
    printf '\t./%s\n' "$(basename "$(dirname "$mod")")"
  done
  printf ')\n'
} >"$task_dir/go.work"
echo "go.work: $(grep -c '^[[:space:]]\./' "$task_dir/go.work") module"

echo "xong: $task_dir"
