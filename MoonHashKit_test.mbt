///|
test "bytes are normalized into unsigned byte range" {
  assert_eq(@MoonHashKit.normalize_byte(-1), 0)
  assert_eq(@MoonHashKit.normalize_byte(42), 42)
  assert_eq(@MoonHashKit.normalize_byte(999), 255)
}

///|
test "checksum8 uses deterministic byte sum" {
  let result = @MoonHashKit.checksum8([1, 2, 3, 255])
  assert_eq(result.algorithm, "checksum8")
  assert_eq(result.value, 5)
  assert_eq(result.bytes, 4)
  assert_true(result.to_json().contains("\"value\":5"))
}
