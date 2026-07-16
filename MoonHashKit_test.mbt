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

///|
test "polynomial hash is deterministic and configurable" {
  let value = @MoonHashKit.polynomial_hash_value(
    [1, 2, 3],
    base=31,
    modulo=1009,
  )
  let hash = @MoonHashKit.polynomial_hash([1, 2, 3], base=31, modulo=1009)
  assert_eq(value, 1)
  assert_eq(hash.value, value)
  assert_eq(hash.algorithm, "poly32")
  assert_true(hash.to_json().contains("\"algorithm\":\"poly32\""))
}

///|
test "ascii text converts into byte fingerprints" {
  let bytes = @MoonHashKit.ascii_bytes("Moon-1")
  assert_eq(bytes.length(), 6)
  assert_eq(bytes[0], 77)
  assert_eq(bytes[5], 49)
  assert_eq(@MoonHashKit.ascii_code('!'), 63)
  assert_eq(@MoonHashKit.hash_ascii("Moon-1").bytes, 6)
}

///|
test "rolling window hashes cover fixed size slices" {
  let hashes = @MoonHashKit.window_hashes([1, 2, 3, 4], 2, base=31, modulo=1009)
  assert_eq(hashes.length(), 3)
  assert_eq(hashes[0].bytes, 2)
  assert_eq(
    hashes[0].value,
    @MoonHashKit.polynomial_hash_value([1, 2], base=31, modulo=1009),
  )
  assert_eq(@MoonHashKit.ascii_window_hashes("abcd", 3).length(), 2)
}

///|
test "chunk fingerprints keep offsets and lengths" {
  let chunks = @MoonHashKit.chunk_fingerprints([10, 20, 30, 40, 50], 2)
  assert_eq(chunks.length(), 3)
  assert_eq(chunks[0].start, 0)
  assert_eq(chunks[1].start, 2)
  assert_eq(chunks[2].length, 1)
  assert_true(chunks[0].to_json().contains("\"start\":0"))
}

///|
test "duplicate hash helpers detect repeated chunks" {
  let chunks = @MoonHashKit.chunk_fingerprints([1, 2, 1, 2, 3, 4], 2)
  assert_true(@MoonHashKit.has_duplicate_hashes(chunks))
  assert_eq(@MoonHashKit.duplicate_hash_count(chunks), 1)
  assert_false(
    @MoonHashKit.has_duplicate_hashes(
      @MoonHashKit.chunk_fingerprints([1, 2, 3, 4], 2),
    ),
  )
}

///|
test "hash index groups repeated chunk fingerprints" {
  let index = @MoonHashKit.build_hash_index([1, 2, 1, 2, 3, 4], 2)
  assert_eq(index.chunk_size, 2)
  assert_eq(index.total_chunks(), 3)
  assert_eq(index.bucket_count(), 2)
  assert_eq(index.duplicate_group_count(), 1)
  assert_true(index.to_json().contains("\"duplicate_groups\":1"))
  let groups = index.duplicate_groups()
  assert_eq(groups.length(), 1)
  assert_eq(groups[0].occurrences, 2)
  assert_eq(groups[0].first_start, 0)
  assert_true(groups[0].to_json().contains("\"occurrences\":2"))
}

///|
test "hash index exposes candidate starts for matching chunks" {
  let chunks = @MoonHashKit.chunk_fingerprints([7, 8, 7, 8, 9, 9], 2)
  let index = @MoonHashKit.build_hash_index([7, 8, 7, 8, 9, 9], 2)
  let starts = index.candidate_starts(chunks[0].hash, chunks[0].length)
  assert_eq(starts.length(), 2)
  assert_eq(starts[0], 0)
  assert_eq(starts[1], 2)
  assert_eq(index.candidate_starts(404, 2).length(), 0)
  assert_true(index.buckets[0].to_json().contains("\"occurrences\":2"))
}

///|
test "content summary combines checksum hash and chunks" {
  let summary = @MoonHashKit.summarize_content([1, 2, 1, 2], chunk_size=2)
  assert_eq(summary.bytes, 4)
  assert_eq(summary.checksum8, 6)
  assert_eq(summary.chunks, 2)
  assert_eq(summary.duplicate_pairs, 1)
  assert_true(summary.to_json().contains("\"checksum8\":6"))
}

///|
test "content comparison combines length checksum and hash" {
  let same = @MoonHashKit.compare_content([1, 2, 3], [1, 2, 3])
  let different = @MoonHashKit.compare_content([1, 2, 3], [1, 2, 4])
  assert_true(same.is_probable_match())
  assert_false(different.is_probable_match())
  assert_true(different.same_length)
}

///|
test "range validation rejects invalid ranges and accepts normalized bytes" {
  assert_true(@MoonHashKit.byte_ranges_equal([1, 2, 3], 1, [9, 2, 8], 1, 1))
  assert_true(@MoonHashKit.byte_ranges_equal([-2], 0, [0], 0, 1))
  assert_false(@MoonHashKit.byte_ranges_equal([1, 2], 1, [2], 0, 2))
  assert_false(@MoonHashKit.byte_ranges_equal([1], -1, [1], 0, 1))
}

///|
test "verified matching checks content after fingerprint lookup" {
  let matches = @MoonHashKit.verified_fixed_chunk_matches(
    [1, 2, 3, 4, 1, 2],
    [9, 1, 2, 7, 3, 4, 1, 2],
    2,
  )
  assert_eq(matches.length(), 3)
  assert_eq(matches[0].left_start, 0)
  assert_eq(matches[0].right_start, 6)
  assert_eq(matches[0].length, 2)
  assert_eq(matches[1].left_start, 2)
  assert_eq(matches[1].right_start, 4)
  assert_eq(matches[1].length, 2)
  assert_true(matches[2].to_json().contains("\"left_start\":4"))
  assert_eq(@MoonHashKit.verified_fixed_chunk_matches([1], [1], 0).length(), 0)
}

///|
test "dual fingerprints and manifests are deterministic" {
  let bytes = [1, 2, 3, 4, 5]
  let dual = @MoonHashKit.dual_fingerprint(bytes)
  assert_eq(dual.bytes, 5)
  assert_eq(dual.primary, @MoonHashKit.polynomial_hash_value(bytes))
  assert_true(dual.to_json().contains("\"secondary\":"))
  let fixed = @MoonHashKit.fixed_chunk_manifest(bytes, 2)
  assert_eq(fixed.bytes, 5)
  assert_eq(fixed.entry_count(), 3)
  assert_eq(fixed.entries[2].length, 1)
  assert_true(fixed.to_json().contains("\"entries\":3"))
  let cdc = @MoonHashKit.cdc_chunk_manifest(
    bytes,
    @MoonHashKit.CdcConfig::new(2, 3, 4, 2),
  )
  assert_eq(cdc.bytes, 5)
  assert_true(cdc.entry_count() > 0)
}

///|
test "missing chunk plan only contains content absent from destination" {
  let missing = @MoonHashKit.missing_fixed_chunks(
    [1, 2, 3, 4, 5, 6],
    [8, 8, 1, 2, 5, 6],
    2,
  )
  assert_eq(missing.length(), 1)
  assert_eq(missing[0].start, 2)
  assert_eq(missing[0].length, 2)
  assert_eq(@MoonHashKit.missing_fixed_chunks([1], [1], 0).length(), 0)
}

///|
test "arbitrary chunk layouts are verified before reuse" {
  let left = [1, 2, 3, 4]
  let right = [0, 1, 2, 3, 4]
  let left_chunks = @MoonHashKit.chunk_fingerprints(left, 2)
  let right_chunks = @MoonHashKit.chunk_fingerprints(right, 1)
  assert_eq(
    @MoonHashKit.verified_chunk_matches(left, left_chunks, right, right_chunks).length(),
    0,
  )
  let right_fixed = @MoonHashKit.chunk_fingerprints([9, 9, 1, 2, 3, 4], 2)
  let matches = @MoonHashKit.verified_chunk_matches(
    left,
    left_chunks,
    [9, 9, 1, 2, 3, 4],
    right_fixed,
  )
  assert_eq(matches.length(), 2)
  assert_eq(matches[0].right_start, 2)
}
