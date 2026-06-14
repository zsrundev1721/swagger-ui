# project69/swagger-ui Rollout Guide

当前状态：深度 prep 已完成，未启动容器。

## 未来启动

```bash
cd /Users/qiaotengteng/Desktop/work/project69/swagger-ui
./start_assignment_envs.sh
```

`start_assignment_envs.sh` 会选择空闲端口组，构建/复用 `Dockerfile.env` 镜像，创建 5 个独立 worktree，并启动 5 个 SSH 容器。

## 模型映射

| 环境 | 模型 |
| --- | --- |
| `env-1` | `GPT5.4` |
| `env-2` | `Gemini 3.1 pro` |
| `env-3` | `DeepSeek-v4` |
| `env-4` | `Doubao-Seed-2.0-Code` |
| `env-5` | `GLM-5.1` |

## 每轮收尾

```bash
cd /Users/qiaotengteng/Desktop/work/project69/swagger-ui
./close_prompt_round.sh <prompt_number>
```

该命令会调用 `capture_patch.sh` 捕获 5 个环境的 patch 和 verify log，然后调用 `reset_assignment_envs.sh` 重置 5 个 worktree/容器。

## Baseline 验证命令

```bash
npm ci
npm run lint
npm test
npm run test:unit
npm run build
```

## 交付包

- `final_submission/Dockerfile`
- `final_submission/repo.zip`
- `final_submission/README_PREP_CHECKLIST.md`

`repo.zip` 的顶层目录固定为 `repo/`，内置 `repo/Dockerfile` 与外层 Dockerfile 保持一致。
