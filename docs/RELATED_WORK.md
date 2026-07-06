# 相关工作与项目边界

检索日期：2026-07-06。

- [`gmlewis/hash`](https://mooncakes.io/docs/gmlewis/hash) 提供基于 Go 实现的
  Adler-32、CRC 和通用 hash 接口，定位是底层哈希函数库。
- [`DzmingLi/rapidhash`](https://mooncakes.io/docs/DzmingLi/rapidhash) 提供高性能
  非密码学散列函数，重点是单次哈希质量和速度。

MoonHashKit 的边界是底层 hash 之上的内容工程层：滚动窗口、内容定义分块、重复块
发现、分块清单和增量同步预处理。它不会重复移植大量 hash 算法，也不宣称密码学安全。

`window_hashes` 和 CDC 当前使用项目自带多项式指纹，后续可增加 trait 以接入社区
高性能哈希实现。
