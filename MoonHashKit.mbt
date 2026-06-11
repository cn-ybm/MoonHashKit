///|
pub(all) struct Checksum {
  algorithm : String
  value : Int
  bytes : Int
} derive(Debug, Eq)

///|
pub(all) struct Hash32 {
  algorithm : String
  value : Int
  bytes : Int
} derive(Debug, Eq)

///|
pub(all) struct ChunkFingerprint {
  start : Int
  length : Int
  hash : Int
} derive(Debug, Eq)

///|
pub(all) struct ContentSummary {
  bytes : Int
  checksum8 : Int
  hash32 : Int
  chunks : Int
  duplicate_pairs : Int
} derive(Debug, Eq)

///|
pub(all) struct CompareResult {
  same_length : Bool
  same_checksum : Bool
  same_hash : Bool
} derive(Debug, Eq)

///|
pub fn normalize_byte(value : Int) -> Int {
  if value < 0 {
    0
  } else if value > 255 {
    255
  } else {
    value
  }
}

///|
pub fn checksum8_value(bytes : Array[Int]) -> Int {
  let mut sum = 0
  for byte in bytes {
    sum = (sum + normalize_byte(byte)) % 256
  }
  sum
}

///|
pub fn checksum8(bytes : Array[Int]) -> Checksum {
  {
    algorithm: "checksum8",
    value: checksum8_value(bytes),
    bytes: bytes.length(),
  }
}

///|
pub fn Checksum::to_json(self : Checksum) -> String {
  "{\"algorithm\":\"\{self.algorithm}\",\"value\":\{self.value},\"bytes\":\{self.bytes}}"
}

///|
fn normalize_modulo(value : Int) -> Int {
  if value <= 1 {
    1000000007
  } else {
    value
  }
}

///|
pub fn polynomial_hash_value(
  bytes : Array[Int],
  base? : Int = 257,
  modulo? : Int = 1000000007,
) -> Int {
  let m = normalize_modulo(modulo)
  let mut value = 0
  for byte in bytes {
    value = (value * base + normalize_byte(byte) + 1) % m
  }
  value
}

///|
pub fn polynomial_hash(
  bytes : Array[Int],
  base? : Int = 257,
  modulo? : Int = 1000000007,
) -> Hash32 {
  {
    algorithm: "poly32",
    value: polynomial_hash_value(bytes, base~, modulo~),
    bytes: bytes.length(),
  }
}

///|
pub fn Hash32::to_json(self : Hash32) -> String {
  "{\"algorithm\":\"\{self.algorithm}\",\"value\":\{self.value},\"bytes\":\{self.bytes}}"
}

///|
pub fn ascii_code(ch : Char) -> Int {
  match ch {
    '0' => 48
    '1' => 49
    '2' => 50
    '3' => 51
    '4' => 52
    '5' => 53
    '6' => 54
    '7' => 55
    '8' => 56
    '9' => 57
    'A' => 65
    'B' => 66
    'C' => 67
    'D' => 68
    'E' => 69
    'F' => 70
    'G' => 71
    'H' => 72
    'I' => 73
    'J' => 74
    'K' => 75
    'L' => 76
    'M' => 77
    'N' => 78
    'O' => 79
    'P' => 80
    'Q' => 81
    'R' => 82
    'S' => 83
    'T' => 84
    'U' => 85
    'V' => 86
    'W' => 87
    'X' => 88
    'Y' => 89
    'Z' => 90
    'a' => 97
    'b' => 98
    'c' => 99
    'd' => 100
    'e' => 101
    'f' => 102
    'g' => 103
    'h' => 104
    'i' => 105
    'j' => 106
    'k' => 107
    'l' => 108
    'm' => 109
    'n' => 110
    'o' => 111
    'p' => 112
    'q' => 113
    'r' => 114
    's' => 115
    't' => 116
    'u' => 117
    'v' => 118
    'w' => 119
    'x' => 120
    'y' => 121
    'z' => 122
    ' ' => 32
    '-' => 45
    '_' => 95
    '.' => 46
    '/' => 47
    ':' => 58
    _ => 63
  }
}

///|
pub fn ascii_bytes(text : String) -> Array[Int] {
  let bytes : Array[Int] = []
  for i = 0; i < text.length(); i = i + 1 {
    match text.get_char(i) {
      Some(ch) => bytes.push(ascii_code(ch))
      None => ()
    }
  }
  bytes
}

///|
pub fn hash_ascii(text : String) -> Hash32 {
  polynomial_hash(ascii_bytes(text))
}

///|
pub fn window_hashes(
  bytes : Array[Int],
  window_size : Int,
  base? : Int = 257,
  modulo? : Int = 1000000007,
) -> Array[Hash32] {
  let result : Array[Hash32] = []
  if window_size <= 0 || bytes.length() < window_size {
    return result
  }
  for start = 0; start + window_size <= bytes.length(); start = start + 1 {
    let window : Array[Int] = []
    for offset = 0; offset < window_size; offset = offset + 1 {
      window.push(bytes[start + offset])
    }
    result.push(polynomial_hash(window, base~, modulo~))
  }
  result
}

///|
pub fn ascii_window_hashes(text : String, window_size : Int) -> Array[Hash32] {
  window_hashes(ascii_bytes(text), window_size)
}

///|
pub fn chunk_fingerprints(
  bytes : Array[Int],
  chunk_size : Int,
) -> Array[ChunkFingerprint] {
  let result : Array[ChunkFingerprint] = []
  if chunk_size <= 0 {
    return result
  }
  let mut start = 0
  while start < bytes.length() {
    let chunk : Array[Int] = []
    let mut offset = 0
    while offset < chunk_size && start + offset < bytes.length() {
      chunk.push(bytes[start + offset])
      offset = offset + 1
    }
    result.push({
      start,
      length: chunk.length(),
      hash: polynomial_hash_value(chunk),
    })
    start = start + chunk_size
  }
  result
}

///|
pub fn ChunkFingerprint::to_json(self : ChunkFingerprint) -> String {
  "{\"start\":\{self.start},\"length\":\{self.length},\"hash\":\{self.hash}}"
}

///|
pub fn has_duplicate_hashes(chunks : Array[ChunkFingerprint]) -> Bool {
  for i = 0; i < chunks.length(); i = i + 1 {
    for j = i + 1; j < chunks.length(); j = j + 1 {
      if chunks[i].hash == chunks[j].hash &&
        chunks[i].length == chunks[j].length {
        return true
      }
    }
  }
  false
}

///|
pub fn duplicate_hash_count(chunks : Array[ChunkFingerprint]) -> Int {
  let mut count = 0
  for i = 0; i < chunks.length(); i = i + 1 {
    for j = i + 1; j < chunks.length(); j = j + 1 {
      if chunks[i].hash == chunks[j].hash &&
        chunks[i].length == chunks[j].length {
        count = count + 1
      }
    }
  }
  count
}

///|
pub fn summarize_content(
  bytes : Array[Int],
  chunk_size? : Int = 4,
) -> ContentSummary {
  let chunks = chunk_fingerprints(bytes, chunk_size)
  {
    bytes: bytes.length(),
    checksum8: checksum8_value(bytes),
    hash32: polynomial_hash_value(bytes),
    chunks: chunks.length(),
    duplicate_pairs: duplicate_hash_count(chunks),
  }
}

///|
pub fn ContentSummary::to_json(self : ContentSummary) -> String {
  "{\"bytes\":\{self.bytes},\"checksum8\":\{self.checksum8},\"hash32\":\{self.hash32},\"chunks\":\{self.chunks},\"duplicate_pairs\":\{self.duplicate_pairs}}"
}

///|
pub fn compare_content(left : Array[Int], right : Array[Int]) -> CompareResult {
  {
    same_length: left.length() == right.length(),
    same_checksum: checksum8_value(left) == checksum8_value(right),
    same_hash: polynomial_hash_value(left) == polynomial_hash_value(right),
  }
}

///|
pub fn CompareResult::is_probable_match(self : CompareResult) -> Bool {
  self.same_length && self.same_checksum && self.same_hash
}
