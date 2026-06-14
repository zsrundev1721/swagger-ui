# project69/swagger-ui Deep Prep Status

- repo_url: `https://github.com/swagger-api/swagger-ui`
- code_dir: `/Users/qiaotengteng/Desktop/work/project69/swagger-ui`
- baseline_commit: `b436350cb901`
- language: `JavaScript`
- package_manager: `npm`
- framework_or_stack: `React、Express、Webpack、Jest、ESLint`
- key_dirs: `src`
- ready_to_start: `true`
- containers_started: `false`
- container_app_dir: `/app`
- passwordless_ssh: `true`

## 启动准备

已准备：

- `Dockerfile.env`
- `start_assignment_envs.sh`
- `reset_assignment_envs.sh`
- `capture_patch.sh`
- `close_prompt_round.sh`
- `.assignment_state/container_map.json`
- `prompt_set.md`
- `rollout_guide.md`
- `final_submission/Dockerfile`
- `final_submission/repo.zip`

未来启动命令：

```bash
cd /Users/qiaotengteng/Desktop/work/project69/swagger-ui
./start_assignment_envs.sh
```

启动后免密 SSH 示例：

```bash
ssh -F /Users/qiaotengteng/Desktop/work/project69/swagger-ui/.assignment_state/ssh/config project69-env-1
```

## Baseline 验证命令

```bash
npm ci
npm run lint
npm test
npm run test:unit
npm run build
```

## 风险点

- `src/index.js` 是后续 prompt 的主要改动锚点，改动时要避免改变公开 API 或导出形状。
- `src/core/plugins/spec/actions.js` 是首选回归测试锚点；如果该仓库测试依赖较重，优先补聚焦单测或语法检查。
- `React、Express、Webpack、Jest、ESLint` 相关依赖/工作区可能让完整 CI 较慢，后续每轮先跑 rollout guide 中的轻量命令。
