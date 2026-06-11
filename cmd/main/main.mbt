///|
fn main {
  let bytes = @hash.ascii_bytes("moonbit cache key")
  let summary = @hash.summarize_content(bytes, chunk_size=4)
  let windows = @hash.window_hashes(bytes, 4)
  let same = @hash.compare_content(
    bytes,
    @hash.ascii_bytes("moonbit cache key"),
  )
  println(summary.to_json())
  println("windows=\{windows.length()}")
  println("first_window=\{windows[0].value}")
  println("probable_match=\{same.is_probable_match()}")
}
