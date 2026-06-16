# Changelog

## 0.1.1 - 2026-06-16

- 补充与 `gmlewis/hash@0.20.9` 和 `gmlewis/moonbit-hash` 的关系说明。
- 将项目定位进一步明确为内容指纹、分块索引与轻量去重基础库。
- 增加 `FingerprintBucket`、`HashIndex` 和 `DuplicateGroup`，支持按分块指纹聚合候选位置。
- 更新 CLI 演示和测试，覆盖哈希索引、重复块分组和候选位置查询。

## 0.1.0 - 2026-06-11

- 初始化 MoonHashKit 项目结构和元信息。
- 增加 checksum8、Hash32、ChunkFingerprint、ContentSummary 和 CompareResult。
- 增加多项式哈希、ASCII 文本指纹、滚动窗口指纹和内容分片指纹。
- 增加重复分片检测、内容摘要报告和内容比较。
- 增加 CLI 演示、CI 配置、Issue 模板和 PR 模板。
- 增加 README、路线图、公开开发追踪和示例文档。
