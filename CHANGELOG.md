# Changelog

## 0.2.0 - 2026-07-06

### Added

- 新增有限窗口内容定义分块 `content_defined_chunks`。
- 新增 `CdcConfig`、`CdcSummary` 及 JSON 摘要。
- 新增局部插入后的分块复用回归测试。
- 新增固定分块与 CDC 的确定性对比基准。
- 新增四后端 CI、相关工作与验收证据。

### Changed

- `window_hashes` 从 O(n × window) 优化为 O(n)。
- 多项式哈希改用 `Int64` 中间算术，避免 32 位乘法溢出。
- 修复 README、路线图和跟踪文档中文乱码。

## 0.1.1 - 2026-06-16

- 增加 `HashIndex`、重复组和社区差异说明。

## 0.1.0 - 2026-06-11

- 初始化校验和、多项式哈希、固定分块、摘要和 CLI。
