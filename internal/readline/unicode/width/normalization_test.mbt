// Copyright 2012-2025 The Rust Project Developers
// Copyright 2025 International Digital Economy Academy
//
// Licensed under the Apache License, Version 2.0 <LICENSE-APACHE or
// http://www.apache.org/licenses/LICENSE-2.0>. This file may not be
// copied, modified, or distributed except according to those terms.

///|
/// The original table generator bundled all five forms of every Unicode 16
/// normalization sequence. Preserve those cases in test data with both widths.
async fn vectors() -> Array[Array[String]] {
  let raw = @fs.read_file(
    "internal/readline/unicode/width/normalization.jsonl.gz",
  ).binary()
  let cases = @utf8.decode(@gzip.decompress(raw, max_output_bytes=1500000))
  let result = []
  for line in cases.split("\n") {
    if line.is_empty() {
      continue
    }
    guard @json.parse(line) is Array(forms) && forms.length() == 5 else {
      fail("Invalid normalization case")
    }
    let values = []
    for form in forms {
      guard form is Array([String(s), Number(narrow, ..), Number(wide, ..)]) else {
        fail("Invalid width")
      }
      assert_eq(@width.string(s, cjk=false), narrow.to_int())
      assert_eq(@width.string(s, cjk=true), wide.to_int())
      values.push(s)
    }
    result.push(values)
  }
  result
}

///|
async test "normalization_test_data_accessibility" {
  assert_true(@width.unicode_version == (16, 0, 0))
  assert_eq(vectors().length(), 19965)
}

///|
async test "normalization_specific_cases" {
  let data = vectors()
  assert_true(data[:100].iter().any(row => row[0] != row[1]))
  assert_true(data[:100].iter().any(row => row[1] != row[2]))
}
