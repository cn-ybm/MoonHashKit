///|
/// Parameters for finite-window content-defined chunking.
pub(all) struct CdcConfig {
  min_size : Int
  average_size : Int
  max_size : Int
  window_size : Int
} derive(Debug, Eq)

///|
pub(all) struct CdcSummary {
  bytes : Int
  chunks : Int
  min_chunk : Int
  max_chunk : Int
  average_chunk : Double
} derive(Debug)

///|
pub fn CdcConfig::new(
  min_size : Int,
  average_size : Int,
  max_size : Int,
  window_size : Int,
) -> CdcConfig {
  let safe_min = max_int(1, min_size)
  let safe_average = max_int(safe_min, average_size)
  let safe_max = max_int(safe_average, max_size)
  {
    min_size: safe_min,
    average_size: safe_average,
    max_size: safe_max,
    window_size: max_int(1, min_int(window_size, safe_min)),
  }
}

///|
/// Splits data at content-derived boundaries.
///
/// Boundary decisions use a finite rolling window, allowing chunk boundaries
/// to resynchronize after local insertions or deletions.
pub fn content_defined_chunks(
  bytes : Array[Int],
  config : CdcConfig,
) -> Array[ChunkFingerprint] {
  let result : Array[ChunkFingerprint] = []
  if bytes.length() == 0 {
    return result
  }
  let rolling = window_hashes(bytes, config.window_size)
  let mut start = 0
  for end = 1; end <= bytes.length(); end = end + 1 {
    let length = end - start
    let enough_context = end >= config.window_size
    let fingerprint = if enough_context {
      rolling[end - config.window_size].value
    } else {
      0
    }
    let content_boundary = length >= config.min_size &&
      enough_context &&
      fingerprint % config.average_size == 0
    let forced_boundary = length >= config.max_size
    if content_boundary || forced_boundary || end == bytes.length() {
      result.push(
        fingerprint_range(bytes, start, end),
      )
      start = end
    }
  }
  result
}

///|
fn fingerprint_range(
  bytes : Array[Int],
  start : Int,
  end : Int,
) -> ChunkFingerprint {
  let chunk : Array[Int] = []
  for i = start; i < end; i = i + 1 {
    chunk.push(bytes[i])
  }
  { start, length: end - start, hash: polynomial_hash_value(chunk) }
}

///|
pub fn summarize_cdc(chunks : Array[ChunkFingerprint]) -> CdcSummary {
  if chunks.length() == 0 {
    return {
      bytes: 0,
      chunks: 0,
      min_chunk: 0,
      max_chunk: 0,
      average_chunk: 0.0,
    }
  }
  let mut bytes = 0
  let mut min_chunk = chunks[0].length
  let mut max_chunk = chunks[0].length
  for chunk in chunks {
    bytes = bytes + chunk.length
    min_chunk = min_int(min_chunk, chunk.length)
    max_chunk = max_int(max_chunk, chunk.length)
  }
  {
    bytes,
    chunks: chunks.length(),
    min_chunk,
    max_chunk,
    average_chunk: bytes.to_double() / chunks.length().to_double(),
  }
}

///|
pub fn CdcSummary::to_json(self : CdcSummary) -> String {
  "{\"bytes\":\{self.bytes},\"chunks\":\{self.chunks},\"min_chunk\":\{self.min_chunk},\"max_chunk\":\{self.max_chunk},\"average_chunk\":\{self.average_chunk}}"
}

///|
fn min_int(a : Int, b : Int) -> Int {
  if a < b { a } else { b }
}

///|
fn max_int(a : Int, b : Int) -> Int {
  if a > b { a } else { b }
}
