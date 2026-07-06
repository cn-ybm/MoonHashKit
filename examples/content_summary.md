# Content Fingerprint Example

固定分块适合内容位置稳定的场景：

```moonbit
let bytes = ascii_bytes("moonbit cache key")
let summary = summarize_content(bytes, chunk_size=4)
let windows = window_hashes(bytes, 4)

println(summary.to_json())
println(windows.length())
```

增量同步和备份建议使用内容定义分块：

```moonbit
let config = CdcConfig::new(128, 256, 512, 32)
let chunks = content_defined_chunks(bytes, config)
println(summarize_cdc(chunks).to_json())
```

所有指纹均为非密码学用途。重要数据仍需使用强哈希验证候选匹配。
