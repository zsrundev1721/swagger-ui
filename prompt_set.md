# project69/swagger-ui 中文 Prompt Set

仓库：`https://github.com/swagger-api/swagger-ui`
代码目录：`/Users/qiaotengteng/Desktop/work/project69/swagger-ui`
主要语言/框架判断：`JavaScript`，`React、Express、Webpack、Jest、ESLint`
基线提交：`b436350cb901`
关键目录：`src`
关键配置：`package.json`、`composer.json`、`Dockerfile`
模型顺序：`GPT5.4`、`Gemini 3.1 pro`、`DeepSeek-v4`、`Doubao-Seed-2.0-Code`、`GLM-5.1`

## Prompt 1 - 架构梳理（只分析，不改代码）

请基于真实代码阅读 `src/index.js`、`src/core/index.js`、`src/core/plugins/spec/actions.js` 和 `package.json`、`composer.json`、`Dockerfile`，输出一份中文技术分析报告。

要求：

- 说明 `src/index.js` 与 `src/core/index.js` 在仓库中的职责，以及它们和 `src/core/plugins/spec/actions.js` 的验证关系。
- 结合 `React、Express、Webpack、Jest、ESLint` 判断后续改动最容易影响的 3 个风险点，每个风险点必须引用真实文件或目录。
- 给出 Prompt 2 到 Prompt 7 的轻量验证建议，优先使用下面的 baseline 命令。
- 不要修改任何文件；本轮 patch 产物必须写明“只分析，无代码变更”。

Baseline 命令：

```bash
npm ci
npm run lint
npm test
npm run test:unit
npm run build
```

## Prompt 2 - 输入/配置边界校验

请围绕 `src/index.js` 中的一个公开入口、解析入口或核心函数，补强输入、配置或参数边界校验。

要求：

- 改动范围控制在 `src/index.js` 及其直接相关测试 `src/core/plugins/spec/actions.js` 附近。
- 至少覆盖一个异常输入，例如空值、非法类型、特殊字符、缺失配置或越界参数。
- 错误处理要保持当前公开 API 兼容，不能随意改变返回结构或导出名称。
- 在 `src/core/plugins/spec/actions.js` 或同级测试文件中增加聚焦回归测试。

验证命令：

```bash
npm run lint
```

## Prompt 3 - 错误信息和诊断线索增强

请检查 `src/core/system.js` 中已有的异常、断言或错误分支，让失败信息更容易定位到具体字段、资源名或执行阶段。

要求：

- 只增强一个错误路径，不要大范围改写错误处理体系。
- 新错误信息必须包含可操作上下文，但不要暴露敏感信息或内部临时路径。
- 在 `src/core/plugins/spec/actions.js` 中增加一条失败路径测试，断言新增诊断信息。
- 保留原有成功路径行为。

验证命令：

```bash
npm run lint
```

## Prompt 4 - 边界行为回归测试

请基于 `src/core/plugins/spec/actions.js` 和 `src/core/plugins/spec/index.js` 现有测试风格，补充一个真实边界行为的回归测试，并在必要时做最小实现修正。

可选边界：

- 空集合、空字符串或空配置。
- 重复键、重复注册、重复调用。
- 包含特殊字符的路径、名称或表达式。
- 异步取消、清理顺序或默认值回退。

要求：

- 测试断言要精确，避免只增加大快照。
- 若需要改实现，优先改 `src/index.js` 或 `src/core/index.js`，不要牵动无关模块。
- 说明该边界为什么和 `React、Express、Webpack、Jest、ESLint` 的实际使用有关。

验证命令：

```bash
npm run lint
```

## Prompt 5 - 文档、示例或开发者体验修正

请对 `README.md` 或 `README.md` 做一个和当前代码行为一致的小型改进，让新贡献者更容易正确使用本仓库。

要求：

- 文档或示例必须引用真实 API、命令或文件名，不能写未实现的功能。
- 如果示例依赖 `src/index.js` 或 `src/core/index.js`，请确认示例和源码行为一致。
- 如能轻量验证示例，请在 `src/core/plugins/spec/actions.js` 或现有示例检查中补一条测试。
- 避免大段重写，只修最容易误解的一处。

验证命令：

```bash
npm run lint
```

## Prompt 6 - 局部实现整理

请在 `src/core/index.js` 中选择一个局部条件分支、转换流程或 helper，做小范围可读性/稳定性整理。

要求：

- 行为保持不变，必须用 `src/core/plugins/spec/actions.js` 或新增聚焦测试证明。
- 可以提取一个小 helper，但不要新增跨目录抽象层。
- 改动说明要写清楚整理前的风险和整理后的收益。
- 不要同时处理多个无关 warning 或格式化整个文件。

验证命令：

```bash
npm run lint
```

## Prompt 7 - DevOps / 工程化：轻量作业验证入口

请基于 `package.json`、`composer.json`、`Dockerfile` 为本仓库增加一个轻量作业验证入口，用于后续每轮 prompt 后快速自检。

要求：

- 命令命名为 `verify:assignment`，如果当前生态不支持该名称，则使用最接近的等价入口并在说明中写清。
- 验证流程优先串联 `npm run lint`，并可补充语法检查、聚焦单测或轻量构建。
- 不启动长期服务、浏览器、外部数据库或大型集成环境。
- 失败输出要能看出具体失败步骤。

期望验证：

```bash
npm run lint
```
