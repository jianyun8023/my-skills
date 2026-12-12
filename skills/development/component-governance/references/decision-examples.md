# 组件复用决策示例

这些条件用于比对当前项目。具体层次、依赖方向和接口以所在仓库为准。

## 异步筛选与查询

两个筛选框都需要按需加载、防抖和重试。控件可接收 `loadOptions(search, signal)`，由各业务提供端点、时间范围和鉴权上下文。静态枚举只复用展示。核对查询身份是否包含影响结果的参数和连接，切换身份时旧候选是否会提交到新视图。

判断轮询与手动刷新是否冲突时，先看父级是否按身份重新挂载、请求能否重叠、提交前是否检查版本。可以在测试里先挂起轮询，等待手动刷新完成，再让旧请求返回。若旧响应能覆盖新结果，就有了具体的复现路径。已有提交保护时，不凭多个订阅判定缺陷。

共享读取逻辑还要匹配刷新完成时点、旧结果保留、编辑时冻结更新等约定。查询取消不能替代写入幂等或结果未知时的恢复策略。

## 状态搬迁与生命周期

列表、网格、详情都通过表格适配器访问同一模型。先检查写入点、订阅和销毁时机。如果三者生命周期相同，收窄访问接口可能就够了。如果表格销毁导致详情丢失草稿，可将草稿交给现有领域所有者，并验证切换与返回。新建独立状态对象也会带来通知和同步成本。

虚拟列表可以共享布局和可见范围事件。领域层保留分页游标、去重、缓存键与重试。只有状态需要独立消费或生命周期独立时，再拆出控制器。

## 控件变体和业务差异

可选日期编辑有设置、清除和未设置三种语义，适合统一。普通按钮可直接沿用已有组件和主题。多个互斥业务模式让调用方能传出无效组合时，考虑显式变体或可组合区域。单个 `disabled` 状态就能表达的行为保留原样。检查键盘、焦点、可访问名称和保存顺序。

两个状态卡片都显示错误，一个允许重试，另一个表示上一次提交结果未知。可以复用布局，重试授权仍由业务决定。若需要增加许多互斥开关才能共用，比较拆回局部实现后的调用成本。

## 包与公共入口

独立包需要实际消费或构建、隔离、维护收益。同一工作区的应用也可以是消费者。先看公开入口、允许的子路径和类型导出。明确公开的子路径应能正常使用，内部源码路径不能仅凭本地别名解析成功就当成公开接口。

用宿主依赖版本和锁定制品做一次实际消费，检查类型和运行时入口。能在开发目录里构建、能用打包后的制品、已正式发布是三种不同结论。

## 后端能力与写入顺序

协议适配器处理输入和输出，用例拥有写入顺序和事务边界。公共错误映射可以很薄。提取写入流程时要保留事务、幂等、失败恢复和快照发布顺序，避免由每个调用方重新拼装。内存替身适合验证决策，真实事务和重启恢复需要相应集成验证。

## 设计参考

沿用原技能对[接口设计](https://github.com/mattpocock/skills/blob/main/skills/engineering/codebase-design/SKILL.md)、[架构评审](https://github.com/mattpocock/skills/blob/main/skills/engineering/improve-codebase-architecture/SKILL.md)、[组件组合](https://github.com/vercel-labs/agent-skills/blob/main/skills/composition-patterns/SKILL.md)、[提取与迁移](https://github.com/pbakaus/impeccable/blob/main/.agents/skills/impeccable/reference/extract.md)、[架构模式](https://github.com/wshobson/agents/blob/master/plugins/backend-development/skills/architecture-patterns/SKILL.md)和[决策记录](https://github.com/wshobson/agents/blob/main/plugins/documentation-generation/skills/architecture-decision-records/SKILL.md)的归纳。使用本技能无需安装或加载这些资料。
