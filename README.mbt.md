# MoonHashKit

MoonHashKit 是面向 MoonBit 的内容定义分块、滚动指纹与轻量去重基础库。它不与社区
底层 hash 函数库竞争，而是解决增量同步、备份、缓存和重复内容发现中的工程问题。

> 本项目只提供非密码学指纹，不用于签名、口令存储或安全认证。

## 核心价值

- **真正 O(n) 滚动哈希**：窗口移动时移出旧字节、移入新字节，不再重复复制窗口。
- **内容定义分块（CDC）**：边界由有限窗口内容决定，局部编辑后可重新同步。
- **溢出安全**：使用 `Int64` 中间算术，避免 32 位乘法先溢出再取模。
- **分块去重**：固定分块、重复组、候选位置和内容摘要。
- **流式 CDC**：`CdcStream` 支持把网络包或文件块分批喂入，边界结果与一次性
  处理保持一致，不必保留完整输入。
- **双指纹与验证匹配**：双多项式指纹用于低成本候选筛选；同步计划会再逐字节
  验证，避免把非密码学哈希碰撞误判为可复用内容。
- **清单与同步计划**：固定分块和 CDC 都能生成确定性清单，并计算目标端缺失的
  固定分块，便于上层备份、缓存或传输系统接入。
- **后端中立**：核心算法不依赖文件系统、浏览器、网络或平台 FFI。

## 内容定义分块

```mbt nocheck
///|
test {
  let bytes = ascii_bytes("alpha-beta-gamma-alpha-beta-gamma-alpha-beta-gamma")
  let config = CdcConfig::new(
    8, // 最小分块
     16, // 目标平均分块
     32, // 最大分块
     4, // 滚动窗口
  )
  let chunks = content_defined_chunks(bytes, config)
  let summary = summarize_cdc(chunks)

  assert_eq(summary.bytes, bytes.length())
  assert_true(summary.chunks > 0)
}
```

与固定大小分块相比，CDC 在文件前部插入或删除少量内容后，后续边界能够重新对齐，
从而复用更多未变化分块。

## 滚动窗口指纹

```mbt nocheck
///|
test {
  let hashes = window_hashes([1, 2, 3, 4, 5], 3, base=31, modulo=1009)
  assert_eq(hashes.length(), 3)
}
```

每个滚动结果均与对应窗口独立计算的多项式哈希一致。

## 流式分块与缺失块计划

```mbt nocheck
///|
let config = CdcConfig::new(8, 16, 32, 4)

///|
let stream = CdcStream::new(config)

///|
let completed = stream.push(ascii_bytes("first network packet"))

///|
let final_chunks = stream.finish()

///|
let missing = missing_fixed_chunks(
  ascii_bytes("alpha-beta-gamma"),
  ascii_bytes("alpha-beta"),
  4,
)
```

`CdcStream` 的 `push` 只返回已经确定边界的块；`finish` 返回最后的残留块。
`missing_fixed_chunks` 先用索引筛选候选，再做逐字节验证；它返回传输计划，
不会复制或持久化数据。

## 运行与验收

```bash
moon check --target all
moon test --target wasm
moon run cmd/main
moon run cmd/bench
```

CI 采用当前 MoonBit 工具链可执行的等价验收门禁：`moon fmt --check`、
`moon check --deny-warn --target all`、`moon info` 后 `.mbti` 无差异，以及
`moon test --deny-warn --target all`。当前 `moon fmt` 与 `moon info` 不接受
`--deny-warn` 参数，因此不会在 CI 中加入必然失败的伪检查。

详见 [验收证据](docs/ACCEPTANCE.md)、
[相关工作](docs/RELATED_WORK.md) 和 [路线图](ROADMAP.md)。

## 仓库

- GitHub: <https://github.com/cn-ybm/MoonHashKit>
- GitLink: <https://www.gitlink.org.cn/YY190307/MoonHashKit>
