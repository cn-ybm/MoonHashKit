# MoonHashKit

MoonHashKit 是一个面向 MoonBit 的确定性哈希、校验和与滚动指纹基础库。

项目聚焦字节序列校验、非加密哈希、ASCII 文本指纹、滚动窗口摘要、分片去重和内容比较，适合缓存键、内容索引、数据去重、轻量完整性校验和教学算法示例。

> MoonHashKit 当前定位为非加密哈希基础库，不用于密码学签名、口令存储或安全认证。

## 当前能力

- 字节归一化与 `checksum8` 校验和。
- 可配置 base / modulo 的多项式 32 位指纹。
- ASCII 文本转字节与文本哈希。
- 固定窗口滚动指纹。
- 内容分片指纹，保留分片起点、长度和 hash。
- 重复分片检测与重复对数量统计。
- 内容摘要报告，组合长度、checksum、hash、分片数和重复分片数。
- 内容比较结果，判断两组字节是否为可能匹配。
- CLI 演示、CI、Issue 模板和 PR 模板。

## 快速示例

```moonbit nocheck
let bytes = @MoonHashKit.ascii_bytes("moonbit cache key")
let summary = @MoonHashKit.summarize_content(bytes, chunk_size=4)
let windows = @MoonHashKit.window_hashes(bytes, 4)

println(summary.to_json())
println(windows.length())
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

## 仓库

- GitHub: <https://github.com/cn-ybm/MoonHashKit>
- GitLink: 待从 GitHub 导入后填写
