# MoonHashKit 公开开发追踪

本文件用于记录比赛阶段的公开开发线索，便于后续在 GitHub / GitLink 上对应提交、工单和合并请求。

## 已完成

- 初始化 MoonBit 包结构和项目元信息。
- 建立 Checksum、Hash32、ChunkFingerprint、ContentSummary、CompareResult 模型。
- 实现字节校验和、多项式哈希、ASCII 文本指纹和滚动窗口指纹。
- 实现内容分片、重复分片检测、内容摘要和内容比较。
- 建立 CLI、CI、Issue 模板、PR 模板和变更记录。
- 补充与 `gmlewis/hash@0.20.9`、`gmlewis/moonbit-hash` 的差异说明。
- 增加 HashIndex 与 DuplicateGroup，强化内容索引和去重方向。

## 建议创建的工单

- `feature: 增加 Adler-32 风格校验和`
- `feature: 增加 Rabin-Karp 搜索示例`
- `bench: 增加分片大小性能基准`
- `docs: 增加缓存键和内容去重示例`
- `example: 增加同步前内容指纹预检示例`

## 建议维护节奏

- 每次新增公开 API 后同步补测试。
- 每个阶段至少更新一次 `CHANGELOG.md`。
- 比赛报名或阶段检查前，手动同步 GitHub 与 GitLink。
