///|
test "rolling hashes equal independent window hashes" {
  let bytes = [1, 9, 2, 8, 3, 7, 4, 6]
  let rolling = @MoonHashKit.window_hashes(bytes, 4, base=31, modulo=1009)
  assert_eq(rolling.length(), 5)
  for start = 0; start < rolling.length(); start = start + 1 {
    let window : Array[Int] = []
    for i = start; i < start + 4; i = i + 1 {
      window.push(bytes[i])
    }
    assert_eq(
      rolling[start].value,
      @MoonHashKit.polynomial_hash_value(window, base=31, modulo=1009),
    )
  }
}

///|
test "polynomial hash avoids 32 bit intermediate overflow" {
  let bytes = Array::make(1000, 255)
  let first = @MoonHashKit.polynomial_hash_value(bytes)
  let second = @MoonHashKit.polynomial_hash_value(bytes)
  assert_eq(first, second)
  assert_true(first >= 0)
}

///|
test "content defined chunks cover every input byte" {
  let bytes : Array[Int] = []
  for i = 0; i < 200; i = i + 1 {
    bytes.push((i * 17 + i / 7) % 256)
  }
  let config = @MoonHashKit.CdcConfig::new(16, 32, 64, 8)
  let chunks = @MoonHashKit.content_defined_chunks(bytes, config)
  let summary = @MoonHashKit.summarize_cdc(chunks)
  assert_eq(summary.bytes, bytes.length())
  assert_eq(summary.chunks, chunks.length())
  assert_true(summary.min_chunk > 0)
  assert_true(summary.max_chunk <= 64)
  assert_true(summary.to_json().contains("\"bytes\":200"))
}

///|
test "content defined chunks are deterministic" {
  let bytes = @MoonHashKit.ascii_bytes(
    "alpha-beta-gamma-alpha-beta-gamma-alpha-beta-gamma",
  )
  let config = @MoonHashKit.CdcConfig::new(8, 16, 32, 4)
  let first = @MoonHashKit.content_defined_chunks(bytes, config)
  let second = @MoonHashKit.content_defined_chunks(bytes, config)
  assert_eq(first.length(), second.length())
  for i = 0; i < first.length(); i = i + 1 {
    assert_eq(first[i].start, second[i].start)
    assert_eq(first[i].length, second[i].length)
    assert_eq(first[i].hash, second[i].hash)
  }
}

///|
test "content defined chunking preserves matches after local insertion" {
  let base : Array[Int] = []
  for i = 0; i < 512; i = i + 1 {
    base.push((i * 37 + i / 11) % 251)
  }
  let edited : Array[Int] = []
  for i = 0; i < base.length(); i = i + 1 {
    if i == 60 {
      edited.push(99)
    }
    edited.push(base[i])
  }
  let config = @MoonHashKit.CdcConfig::new(16, 32, 64, 8)
  let original = @MoonHashKit.content_defined_chunks(base, config)
  let changed = @MoonHashKit.content_defined_chunks(edited, config)
  let mut matching = 0
  for left in original {
    for right in changed {
      if left.hash == right.hash && left.length == right.length {
        matching = matching + 1
        break
      }
    }
  }
  assert_true(original.length() > 4)
  assert_true(matching >= original.length() - 3)
}
