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
