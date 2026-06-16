# MoonHashKit

MoonHashKit 是一个面向 MoonBit 的内容指纹、分块索引与轻量去重基础库。

项目聚焦字节序列校验、非加密指纹、ASCII 文本指纹、滚动窗口摘要、分片去重、内容比较和哈希索引，适合缓存键、内容索引、数据去重、轻量完整性校验和教学算法示例。

> MoonHashKit 当前定位为非加密哈希基础库，不用于密码学签名、口令存储或安全认证。

## 与已有 MoonBit Hash 项目的关系

社区已有 `gmlewis/hash@0.20.9`，其公开仓库 `gmlewis/moonbit-hash` 说明为“Hash functions for MoonBit based on Go's implementation”，并包含 adler32、crc32 和通用 hash 接口等模块。MoonHashKit 不复制这类 Go 标准库风格 hash 函数移植，也不把目标放在补齐加密或校验算法集合。

MoonHashKit 的边界是“内容指纹工程层”：在基础指纹之上提供分块摘要、滚动窗口、重复分片检测、`HashIndex`、`DuplicateGroup` 和内容比较报告，服务于缓存索引、重复内容发现、轻量同步预检和教学可视化。也就是说，`gmlewis/hash` 更像底层 hash 函数库，MoonHashKit 更像围绕内容索引和去重工作流的算法工具包。

## 当前能力

- 字节归一化与 `checksum8` 校验和。
- 可配置 base / modulo 的多项式 32 位指纹。
- ASCII 文本转字节与文本哈希。
- 固定窗口滚动指纹。
- 内容分片指纹，保留分片起点、长度和 hash。
- 重复分片检测与重复对数量统计。
- `HashIndex` 分块索引，按 hash 和长度聚合候选位置。
- `DuplicateGroup` 重复块分组，输出重复次数和首个位置。
- 内容摘要报告，组合长度、checksum、hash、分片数和重复分片数。
- 内容比较结果，判断两组字节是否为可能匹配。
- CLI 演示、CI、Issue 模板和 PR 模板。

## 快速示例

```moonbit nocheck
let bytes = @MoonHashKit.ascii_bytes("moonbit cache key")
let summary = @MoonHashKit.summarize_content(bytes, chunk_size=4)
let windows = @MoonHashKit.window_hashes(bytes, 4)
let index = @MoonHashKit.build_hash_index(bytes, 4)

println(summary.to_json())
println(windows.length())
println(index.to_json())
```

运行演示：

```bash
moon run cmd/main
```

运行测试：

```bash
moon test
```

## 设计原则

1. 只承诺确定性和可复现，不把非加密哈希包装成安全哈希。
2. 核心库不依赖文件系统、浏览器、外部服务或平台 API。
3. 以 `Array[Int]` 表达字节序列，便于测试、CLI 和后续二进制输入扩展。
4. 不重复已有 hash 函数移植项目，优先沉淀内容索引、分块去重和同步预检能力。

## 仓库

- GitHub: <https://github.com/cn-ybm/MoonHashKit>
- GitLink: <https://www.gitlink.org.cn/YY190307/MoonHashKit>

更完整的关系说明见 [docs/RELATED_WORK.md](docs/RELATED_WORK.md)。
