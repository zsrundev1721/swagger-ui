#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PREFIX="project69-swagger_ui-env"
ENV_ROOT=".assignment_state/env_worktrees"

for i in 1 2 3 4 5; do
  name="$PREFIX-$i"
  env_dir="$ENV_ROOT/env-$i"
  if [ -d "$env_dir/.git" ]; then
    git -C "$env_dir" reset --hard HEAD >/dev/null
    git -C "$env_dir" clean -fdx >/dev/null
    echo "$env_dir reset"
  fi
  if docker ps --format '{{.Names}}' | grep -qx "$name"; then
    docker exec "$name" bash -lc 'cd /app && git reset --hard HEAD >/dev/null && git clean -fdx >/dev/null' || true
  fi
done
