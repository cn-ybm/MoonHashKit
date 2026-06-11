# Content Summary Example

目标：对 ASCII 文本生成内容摘要，并计算滚动窗口指纹。

```moonbit nocheck
let bytes = @MoonHashKit.ascii_bytes("moonbit cache key")
let summary = @MoonHashKit.summarize_content(bytes, chunk_size=4)
let windows = @MoonHashKit.window_hashes(bytes, 4)

println(summary.to_json())
println(windows.length())
```

示例输出：

```text
{"bytes":17,"checksum8":117,"hash32":434636422,"chunks":5,"duplicate_pairs":0}
14
```
