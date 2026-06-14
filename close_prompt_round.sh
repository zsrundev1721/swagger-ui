#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if [ "$#" -lt 1 ]; then
  echo "用法: $0 <prompt_number>" >&2
  exit 2
fi

PROMPT="$1"
./capture_patch.sh "$PROMPT"
./reset_assignment_envs.sh
echo "prompt $PROMPT 已完成 patch/log 捕获并重置 5 个环境。"
