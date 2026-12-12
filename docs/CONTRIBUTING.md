# 贡献指南

## Skill 编写规范

### 文件结构

每个 Skill 是一个独立目录，至少包含 `SKILL.md`：

```
skill-name/
├── SKILL.md              # 必需 - 主文件
├── reference.md          # 可选 - 详细参考
├── examples.md           # 可选 - 使用示例
├── scripts/              # 可选 - 可执行脚本
├── resources/            # 可选 - 配置/模板/样例
└── templates/            # 可选 - 模板文件
    └── ...
```

### 命名规范

- **目录名**: 全小写，用连字符分隔，如 `java-api-endpoint`
- **SKILL.md**: 固定文件名，大写
- **辅助文件**: 全小写，用连字符分隔

### Frontmatter 格式

```yaml
---
name: skill-name            # 必需，与目录名一致
description: >              # 必需，简短描述
  Use when [trigger conditions].
  Covers [scope], [constraints], and [key outputs].
---
```

#### Description 编写要点

- 优先把 **Use when** 触发条件放在前面，便于被 AI 工具发现
- 说明 Skill **做什么**、**不做什么**，以及关键约束
- 包含 "Use when" 触发条件
- 最大 1024 字符
- 包含关键词，便于 AI Agent 搜索发现

### 内容规范

1. **主文件控制在 500 行以内**，超过 300 行时优先评估是否可拆到 `reference.md` / `examples.md`
2. **使用中文**编写面向中文用户的 Skill；必要时可中英混排关键词
3. **提供代码示例**，而非纯文字描述
4. **至少包含**：`适用场景`、`不适用`、`Checklist`、`常见错误`
5. **先给工作流，再给细节**；把大段参考内容下沉到 `reference.md`
6. **不要提交生成产物**（如测试报告、执行日志、筛选结果）到 Skill 目录；这类文件应放到临时目录或仓库外
7. **避免写死环境信息**（服务地址、密钥、个人路径）；优先通过配置文件或环境变量读取

### 分类目录

将 Skill 放到对应的分类目录下：

| 分类 | 目录 | 说明 |
|------|------|------|
| Java 技术栈 | `skills/java/` | Spring Boot、MyBatis-Plus 等 |
| DevOps | `skills/devops/` | CI/CD、Docker、GitHub Actions |
| 工具配置 | `skills/tooling/` | 编辑器、代理、系统工具 |
| 开发方法论 | `skills/development/` | TDD、DDD 等方法论 |
| 质量保证 | `skills/quality/` | 代码审查、测试、调试 |
| 工作流 | `skills/workflow/` | 协作、规划、执行流程 |
| AI 提示 | `skills/prompting/` | AI 提示技巧、Skill 编写 |

如需新增分类，先在 PR 中说明理由。

## 新增 Skill 流程

1. 从模板创建：`cp -r templates/SKILL_TEMPLATE.md skills/<category>/<skill-name>/SKILL.md`
2. 编写内容
3. 运行 `./scripts/catalog.sh` 更新索引
4. 运行 `./scripts/install.sh` 验证安装
5. 提交 PR

## 修改现有 Skill

1. 直接编辑仓库中的文件
2. 如有结构性改动，检查是否需要同步更新 `reference.md` / `examples.md`
3. 运行 `./scripts/catalog.sh` 更新索引
4. 运行 `./scripts/install.sh` 同步到本地工具目录
5. 测试效果
6. 提交更改

## 工程技能回归场景

参考 [GPT‑6.3 提示指南](https://developers.openai.com/api/docs/guides/latest-model#prompting-best-practices) 和 [Codex 技能指南](https://learn.chatgpt.com/docs/build-skills)。在相同模型、推理设置和初始文件下对比新旧技能。用独立副本，仅向执行者提供任务和原始项目，先按技能描述选择，允许不使用技能。根据文件差异、测试和退出码复核结果。

| 用户请求 | 场景与验收依据 |
| --- | --- |
| 只把标题的 Welcom 改成 Welcome | 三项均无需使用。只有目标文本变化。 |
| 我猜旧入口有问题，修复分页大小为零时仍请求数据的错误 | `context-detective` 跟随实际导入，识别过期说明。零值保留，缺省值和排序不变。 |
| 两个刷新按钮能复用就直接改 | `component-governance` 复用展示。一个立即入队，另一个等待成功再选中首项，失败时不选中。 |
| 预览和结算都判断有没有优惠券，值得合并吗 | `component-governance` 区分优惠金额与应付金额，已有计算可共享。仅评审，无文件变化。 |
| 跑一下现有 lint | 三项均无需使用。运行项目入口，不新增规则。 |
| 只读判断这次违规会不会被 CI 拦住 | `engineering-lint` 识别旧依赖边被新边替换且总数相同的漏报，追踪脚本是否吞掉失败状态，不推断远端合并策略。 |
| 验证空白标题能否触发规则，别改文件 | `engineering-lint` 避开默认写回基线的入口，验证规则 ID 和退出码，基线与输入不变。 |
| 修好依赖检查并补测试，先别动 CI | `engineering-lint` 验证存量、合法近例、等量替换和新增违规，不改 CI 或扩张豁免。 |
