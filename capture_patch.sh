#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if [ "$#" -lt 1 ]; then
  echo "用法: $0 <prompt_number>" >&2
  exit 2
fi

PROMPT="$1"
PREFIX="project69-swagger_ui-env"
ENV_ROOT=".assignment_state/env_worktrees"
PATCH_DIR="rollout_artifacts/prompt_${PROMPT}/patches"
LOG_DIR="rollout_artifacts/prompt_${PROMPT}/verify_logs"
VERIFY_CMD_DEFAULT='npm run lint'
VERIFY_CMD="${VERIFY_CMD:-$VERIFY_CMD_DEFAULT}"

mkdir -p "$PATCH_DIR" "$LOG_DIR" "model_outputs/prompt_${PROMPT}"

for i in 1 2 3 4 5; do
  name="$PREFIX-$i"
  env_dir="$ENV_ROOT/env-$i"
  patch="$PATCH_DIR/env-${i}.patch"
  log="$LOG_DIR/env-${i}.log"

  if [ ! -d "$env_dir/.git" ]; then
    printf '环境 worktree 不存在：%s\n' "$env_dir" > "$patch"
    printf '环境 worktree 不存在：%s\n' "$env_dir" > "$log"
    continue
  fi

  git -C "$env_dir" add -N . >/dev/null 2>&1 || true
  git -C "$env_dir" diff --binary -- . \
    ':(exclude).trae-cn-server/**' \
    ':(exclude).trae-cn/**' \
    ':(exclude).cache/**' \
    ':(exclude).ai_completion/**' \
    ':(exclude).pki/**' \
    ':(exclude).gitconfig' > "$patch" || true
  git -C "$env_dir" reset --mixed >/dev/null 2>&1 || true

  if [ ! -s "$patch" ]; then
    if [ "$PROMPT" = "1" ]; then
      printf '只分析，无代码变更\n' > "$patch"
    else
      printf '无代码变更\n' > "$patch"
    fi
  fi

  {
    echo "container=$name"
    echo "worktree=$env_dir"
    echo "verify_cmd=$VERIFY_CMD"
    echo "--- git status ---"
    git -C "$env_dir" status --short || true
    echo "--- verify ---"
    if docker ps --format '{{.Names}}' | grep -qx "$name"; then
      docker exec "$name" bash -lc "cd /app && $VERIFY_CMD"
    else
      echo "容器未启动，跳过容器内验证。"
    fi
  } > "$log" 2>&1 || true
done
