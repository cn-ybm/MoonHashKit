# MoonHashKit 与已有 MoonBit Hash 项目的关系

## 背景

本项目初审未通过的主要原因是申报书没有说明 MoonHashKit 与 MoonBit 社区已有 Hash 项目的关系，尤其是：

- `gmlewis/hash@0.20.9`
- GitHub 仓库 `gmlewis/moonbit-hash`

## 与 gmlewis/hash 的关系

`gmlewis/moonbit-hash` 的公开说明是 “Hash functions for MoonBit based on Go's implementation”。仓库中包含 adler32、crc32、hash.mbt 等模块，定位接近 Go 标准库 hash 能力在 MoonBit 中的实现与适配。

MoonHashKit 不做这类底层 hash 函数集合的重复移植。它不追求覆盖 Go 标准库 hash 接口，也不提供密码学安全哈希、签名、口令存储或安全认证能力。

## MoonHashKit 的独立定位

MoonHashKit 定位为内容指纹、分块索引与轻量去重基础库。它在基础非加密指纹之上提供面向工程场景的组合能力：

- 固定窗口滚动指纹
- 内容分块指纹
- 重复分片检测
- 内容摘要报告
- 内容比较结果
- HashIndex 分块索引
- DuplicateGroup 重复块分组

这些能力面向缓存键生成、内容索引、重复内容发现、轻量同步预检和教学可视化，而不是单纯提供 hash 函数。

## 差异总结

| 维度 | gmlewis/hash | MoonHashKit |
| --- | --- | --- |
| 主要目标 | Go 风格 hash 函数实现 | 内容指纹、分块索引、去重辅助 |
| 能力重点 | adler32、crc32、hash 接口 | chunk fingerprint、HashIndex、DuplicateGroup、summary、compare |
| 安全定位 | 非密码学 hash 函数 | 明确非加密，不用于认证和签名 |
| 使用场景 | 底层算法函数调用 | 缓存索引、内容去重、同步预检、教学演示 |
| 项目边界 | 算法函数库 | 算法工作流基础组件 |

## 后续整改方向

- 在申报书中补充本文件的差异说明。
- 保持 README 中的项目边界说明。
- 后续优先补充 Rabin-Karp 搜索、文件清单摘要、去重索引 benchmark 和同步预检示例。
