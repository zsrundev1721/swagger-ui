#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

ASSIGNMENT="project69"
REPO_NAME="swagger-ui"
IMAGE="project69-swagger_ui-env:latest"
PREFIX="project69-swagger_ui-env"
ENV_ROOT=".assignment_state/env_worktrees"
SSH_DIR=".assignment_state/ssh"
SSH_KEY="$SSH_DIR/id_ed25519"
SSH_CONFIG="$SSH_DIR/config"
VERIFY_CMD_DEFAULT='npm run lint'
VERIFY_CMD="${VERIFY_CMD:-$VERIFY_CMD_DEFAULT}"

choose_group() {
  if [ "${1:-auto}" != "auto" ]; then
    echo "$1"
    return
  fi
  for group in 1 2 3; do
    case "$group" in
      1) base=2220 ;;
      2) base=2230 ;;
      3) base=2240 ;;
    esac
    occupied=0
    for i in 1 2 3 4 5; do
      port=$((base + i))
      if docker ps --format '{{.Ports}}' | grep -q "0.0.0.0:${port}->22/tcp"; then
        occupied=1
      fi
    done
    if [ "$occupied" = "0" ]; then
      echo "$group"
      return
    fi
  done
  echo "没有空闲的 5 容器端口组，请先停止一个旧作业组。" >&2
  exit 1
}

GROUP="$(choose_group "${1:-auto}")"
case "$GROUP" in
  1) SSH_BASE=2220; WEB_BASE=20180 ;;
  2) SSH_BASE=2230; WEB_BASE=20280 ;;
  3) SSH_BASE=2240; WEB_BASE=20380 ;;
  *) echo "GROUP 只能是 auto、1、2 或 3" >&2; exit 2 ;;
esac

if [ "${SKIP_BUILD:-0}" != "1" ] || ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  docker build -f Dockerfile.env -t "$IMAGE" .
fi

mkdir -p "$ENV_ROOT" "$SSH_DIR"
if [ ! -f "$SSH_KEY" ]; then
  ssh-keygen -t ed25519 -N "" -C "$ASSIGNMENT-$REPO_NAME" -f "$SSH_KEY" >/dev/null
fi
chmod 700 "$SSH_DIR"
chmod 600 "$SSH_KEY"
chmod 644 "$SSH_KEY.pub"
: > "$SSH_CONFIG"
chmod 600 "$SSH_CONFIG"

for i in 1 2 3 4 5; do
  env_dir="$ENV_ROOT/env-$i"
  rm -rf "$env_dir"
  git clone --shared "$PWD" "$env_dir" >/dev/null
  git -C "$env_dir" reset --hard HEAD >/dev/null
  git -C "$env_dir" clean -fdx >/dev/null

  name="$PREFIX-$i"
  ssh_port=$((SSH_BASE + i))
  docker rm -f "$name" >/dev/null 2>&1 || true
  docker run -d \
    --name "$name" \
    -p "$ssh_port:22" \
    -v "$PWD/$env_dir:/app" \
    -e ASSIGNMENT="$ASSIGNMENT" \
    -e ENV_INDEX="$i" \
    -e VERIFY_CMD="$VERIFY_CMD" \
    "$IMAGE" >/dev/null
  pub_key="$(cat "$SSH_KEY.pub")"
  printf '%s\n' "$pub_key" | docker exec -i "$name" bash -lc 'set -euo pipefail; mkdir -p /app /home/coder/.ssh; cat > /home/coder/.ssh/authorized_keys; chown -R coder:coder /home/coder/.ssh; chmod 700 /home/coder/.ssh; chmod 600 /home/coder/.ssh/authorized_keys'
  docker exec "$name" bash -lc 'test -d /app && command -v curl && command -v wget && command -v git && command -v unzip && command -v rsync && command -v bash && test -x /usr/sbin/sshd && sshd -T | grep -qi "^passwordauthentication no" && sshd -T | grep -qi "^pubkeyauthentication yes"' >/dev/null
  cat >> "$SSH_CONFIG" <<EOF
Host $ASSIGNMENT-env-$i
  HostName 127.0.0.1
  Port $ssh_port
  User coder
  IdentityFile $PWD/$SSH_KEY
  IdentitiesOnly yes
  PasswordAuthentication no
  PreferredAuthentications publickey
  StrictHostKeyChecking no
  UserKnownHostsFile /dev/null

EOF
  echo "$name ssh=$ssh_port worktree=$env_dir"
done

cat > .assignment_state/container_map.json <<EOF
{
  "assignment": "$ASSIGNMENT",
  "repo": "$REPO_NAME",
  "repo_url": "https://github.com/swagger-api/swagger-ui",
  "code_dir": "/Users/qiaotengteng/Desktop/work/project69/swagger-ui",
  "status": "containers_started",
  "ready_to_start": true,
  "containers_started": true,
  "app_dir": "/app",
  "passwordless_ssh": true,
  "ssh_config": "$SSH_CONFIG",
  "ssh_key": "$SSH_KEY",
  "image": "$IMAGE",
  "container_prefix": "$PREFIX",
  "ports": {
    "selected_group": $GROUP,
    "ssh": [$((SSH_BASE + 1)), $((SSH_BASE + 2)), $((SSH_BASE + 3)), $((SSH_BASE + 4)), $((SSH_BASE + 5))],
    "web": [$((WEB_BASE + 1)), $((WEB_BASE + 2)), $((WEB_BASE + 3)), $((WEB_BASE + 4)), $((WEB_BASE + 5))]
  },
  "models": [
    {
"env": "env-1",
"model": "GPT5.4"
    },
    {
"env": "env-2",
"model": "Gemini 3.1 pro"
    },
    {
"env": "env-3",
"model": "DeepSeek-v4"
    },
    {
"env": "env-4",
"model": "Doubao-Seed-2.0-Code"
    },
    {
"env": "env-5",
"model": "GLM-5.1"
    }
]
}
EOF
