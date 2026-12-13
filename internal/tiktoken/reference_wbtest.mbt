///|
/// Independent, scalar-indexed reference for the three published splitting
/// rules. It deliberately uses neither the optimized patterns nor their engine.
#derive(Eq)
priv enum Family {
  R50
  Cl100
  O200
}

///|
#derive(Eq)
priv enum Kind {
  Upper
  Lower
  OtherLetter
  Mark
  Number
  Space
  Symbol
}

///|
/// Independently classify the corpus alphabet. Reject new unclassified scalars
/// so expanding the corpus requires a conscious Unicode category review.
fn category(c : Char) -> Kind raise {
  if c.is_ascii_uppercase() {
    return Upper
  }
  if c.is_ascii_lowercase() {
    return Lower
  }
  if c.is_ascii_digit() {
    return Number
  }
  let n = c.to_int()
  if c == ' ' ||
    (n >= 9 && n <= 13) ||
    n == 0x85 ||
    n == 0xA0 ||
    n == 0x1680 ||
    (n >= 0x2000 && n <= 0x200A) ||
    n == 0x2028 ||
    n == 0x2029 ||
    n == 0x202F ||
    n == 0x205F ||
    n == 0x3000 {
    return Space
  }
  if c.is_ascii() {
    return Symbol
  }
  if (n >= 0x660 && n <= 0x669) ||
    (n >= 0x6F0 && n <= 0x6F9) ||
    (n >= 0xBE6 && n <= 0xBEF) ||
    (n >= 0xE50 && n <= 0xE59) ||
    (n >= 0x1369 && n <= 0x137C) ||
    (n >= 0x1D7CE && n <= 0x1D7FF) {
    return Number
  }
  if (n >= 0x4E00 && n <= 0x9FFF) ||
    (n >= 0xAC00 && n <= 0xD7A3) ||
    (n >= 0x3041 && n <= 0x3096) ||
    (n >= 0x5D0 && n <= 0x5EA) ||
    (n >= 0x621 && n <= 0x63A) ||
    (n >= 0x641 && n <= 0x64A) {
    return OtherLetter
  }
  if n >= 0x300 && n <= 0x36F {
    return Mark
  }
  if (n >= 0xE0 && n <= 0xFF && n != 0xF7) ||
    (n >= 0x430 && n <= 0x44F) ||
    c == 'π' ||
    c == '𝑐' ||
    c == '𝔟' ||
    c == '𝕒' {
    return Lower
  }
  if "¡§©«®°±¶»¿×÷‚„•‰‱™∑∞≈≠≤≥🄰🄱🄲🌍🐫👋😊".contains(
      c.to_string(),
    ) {
    return Symbol
  }
  fail("missing reference category for scalar \{n}")
}

///|
fn Kind::letter(self : Kind) -> Bool {
  self == Upper || self == Lower || self == OtherLetter
}

///|
fn Kind::punctuation(self : Kind) -> Bool {
  self == Symbol || self == Mark
}

///|
fn newline(c : Char) -> Bool {
  c == '\r' || c == '\n'
}

///|
fn suffix(input : Array[Char], i : Int32, fold : Bool) -> Int32 {
  if i + 1 >= input.length() || input[i] != '\'' {
    return i
  }
  let c = if fold { input[i + 1].to_ascii_lowercase() } else { input[i + 1] }
  if c == 's' || c == 'd' || c == 'm' || c == 't' {
    return i + 2
  }
  if i + 2 < input.length() {
    let d = if fold { input[i + 2].to_ascii_lowercase() } else { input[i + 2] }
    if (c == 'l' && d == 'l') || ((c == 'v' || c == 'r') && d == 'e') {
      return i + 3
    }
  }
  i
}

///|
/// o200k consumes an uppercase/non-cased run followed by a lowercase run.
/// Uncased letters and marks can end either half. The alternative requiring
/// a lowercase tail takes priority and can backtrack within the first half.
fn word_end(kinds : Array[Kind], start : Int32, family : Family) -> Int32 {
  let mut end = start
  if family != O200 {
    while end < kinds.length() && kinds[end].letter() {
      end += 1
    }
    return end
  }
  let mut last_shared = start
  while end < kinds.length() &&
        (kinds[end] == Upper || kinds[end] == OtherLetter || kinds[end] == Mark) {
    if kinds[end] != Upper {
      last_shared = end + 1
    }
    end += 1
  }
  if end == kinds.length() || kinds[end] != Lower {
    return last_shared
  }
  while end < kinds.length() &&
        (kinds[end] == Lower || kinds[end] == OtherLetter || kinds[end] == Mark) {
    end += 1
  }
  end
}

///|
fn boundary(
  input : Array[Char],
  kinds : Array[Kind],
  at : Int32,
  family : Family,
) -> Int32 {
  let n = input.length()
  if family != O200 {
    let contraction = suffix(input, at, family == Cl100)
    if contraction > at {
      return contraction
    }
  }
  let prefix = if family == R50 {
    input[at] == ' '
  } else {
    !newline(input[at]) && !kinds[at].letter() && kinds[at] != Number
  }
  let mut end = at
  if prefix {
    let next = word_end(kinds, at + 1, family)
    if next > at + 1 {
      end = next
    }
  }
  if end == at {
    end = word_end(kinds, at, family)
  }
  // Try the uppercase-only alternative after both prefix choices of the
  // first alternative. A leading mark may itself be the required tail.
  if end == at && family == O200 {
    let first = if prefix { at + 1 } else { at }
    let mut upper_end = first
    while upper_end < n && kinds[upper_end] == Upper {
      upper_end += 1
    }
    if upper_end > first {
      end = upper_end
    }
  }
  if end > at {
    return if family == O200 { suffix(input, end, true) } else { end }
  }
  let after_space = if input[at] == ' ' { at + 1 } else { at }
  let number_start = if family == R50 { after_space } else { at }
  if number_start < n && kinds[number_start] == Number {
    end = number_start
    while end < n && kinds[end] == Number && (family == R50 || end - at < 3) {
      end += 1
    }
    return end
  }
  if after_space < n && kinds[after_space].punctuation() {
    end = after_space
    while end < n && kinds[end].punctuation() {
      end += 1
    }
    if family != R50 {
      while end < n &&
            (newline(input[end]) || (family == O200 && input[end] == '/')) {
        end += 1
      }
    }
    return end
  }
  // Whitespace before a non-space leaves the last character available as
  // a prefix. In cl100k trailing whitespace outranks the newline rule.
  let mut last_break = at
  while end < n && kinds[end] == Space {
    if newline(input[end]) {
      last_break = end + 1
    }
    end += 1
  }
  if family != R50 && last_break > at && (family == O200 || end < n) {
    last_break
  } else if end < n && end - at > 1 {
    end - 1
  } else {
    end
  }
}

///|
fn reference_split(text : String, family : Family) -> Array[String] raise {
  let input = text.to_array()
  let kinds = input.map(category)
  let pieces = []
  let mut start = 0
  while start < input.length() {
    let end = boundary(input, kinds, start, family)
    guard end > start else { fail("unclassified split at scalar \{start}") }
    pieces.push(String::from_array(input[start:end]))
    start = end
  }
  pieces
}

///|
test "scalar rules independently check all three tokenization profiles" {
  let cases = texts[:].to_owned()
  cases.append([
    "ABC你好XY", "abcDEFghi", "A\u{0301}BCD", "1234\n  ", "we'LL I'M", "\n/\n/",
    "A\u{0301}bc 2",
  ])
  let atoms = [
    " ", "\t", "a", "B", "你", "🐫", "2", "!?", "\r\n", "'re", "1234", "\u{0301}",
  ]
  for left in atoms {
    for right in atoms {
      cases.push(left + right)
    }
  }
  for
    (family, pattern) in [
      (R50, r50k_regex),
      (Cl100, cl100k_base_regex),
      (O200, o200k_base_regex),
    ] {
    for text in cases {
      let expected = reference_split(text, family)
      assert_eq(expected.join(""), text)
      assert_eq(
        regexp_search_all(pattern, text).map(s => s.to_owned()),
        expected,
        msg=text,
      )
    }
  }
}

///|
test "reviewed boundaries remain independent of snapshot updates" {
  assert_eq(reference_split("a 1234", R50), ["a", " 1234"])
  assert_eq(reference_split("a 1234", Cl100), ["a", " ", "123", "4"])
  assert_eq(reference_split("We'reHere", O200), ["We're", "Here"])
  assert_eq(reference_split("a\n  ", O200), ["a", "\n", "  "])
  assert_eq(reference_split("a\n  ", Cl100), ["a", "\n  "])
  assert_eq(reference_split("\u{0301}B", O200), ["\u{0301}", "B"])
  assert_eq(reference_split("  你好", R50), [" ", " 你好"])
}
