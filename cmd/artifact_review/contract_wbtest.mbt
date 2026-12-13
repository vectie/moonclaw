///|
test "packet verification preserves integer spellings and rejects duplicate fields" {
  let obj = fields(decode(b"{\"id\":9007199254740993,\"fraction\":1.0}"))
  assert_eq(integer(obj, "id"), 9007199254740993L)
  assert_true((Ok(integer(obj, "fraction")) catch { e => Err(e) }) is Err(_))
  assert_true(
    (Ok(decode(b"{\"x\":1,\"x\":2}")) catch { e => Err(e) }) is Err(_),
  )
  assert_true((Ok(decode(b"\xff")) catch { e => Err(e) }) is Err(_))
}

///|
test "packet member names stay confined and indices are canonical" {
  assert_true(valid_member("records/1.json", true))
  assert_true(valid_member("files/2-a_B-3.pdf", false))
  for
    name in [
      "files/0-a", "files/01-a", "files/1-../x", "files/1-\\x", "files/-", "records/1.json/../x",
      "records/01.json",
    ] {
    assert_false(valid_member(name, false))
    assert_false(valid_member(name, true))
  }
}

///|
test "reviewer identities use folded spelling without conflating dotless i" {
  assert_eq(reviewer_key("  Straße "), reviewer_key("STRASSE"))
  assert_eq(reviewer_key("Σ"), reviewer_key("ς"))
  assert_true(reviewer_key("ı") != reviewer_key("I"))
}

///|
test "CSV preserves embedded CRLF and escapes spreadsheet prefixes exactly once" {
  let data = ["", "α,\"β\"", "one\r\ntwo", "😀", ""]
  assert_true(parse_csv("\u{feff}" + csv_line(data)) == [data])
  assert_true((Ok(parse_csv("\"broken")) catch { e => Err(e) }) is Err(_))
  let row : Map[String, String] = Map([])
  for col in columns {
    row[col] = ""
  }
  row["note"] = "  =2+2"
  row["reviewer"] = "'quoted"
  protect(row)
  assert_eq(row["text_prefixed_columns"], "reviewer;note")
  assert_eq(row["note"], "'  =2+2")
  unprotect(row)
  assert_eq(row["note"], "  =2+2")
  assert_eq(row["reviewer"], "'quoted")
  assert_true((Ok(unprotect(row)) catch { e => Err(e) }) is Err(_))
}

///|
test "CLI options support equals, repeats and positional paths after double dash" {
  let c = parse([
    "review", "export-csv", "--artifact=x=y", "--artifact", "z", "--", "-a", "--help",
  ])
  assert_true(c.artifacts == ["x=y", "z"])
  assert_true(c.args == ["-a", "--help"])
  assert_true(
    (Ok(parse(["review", "create", "packet", "--reviewer", "--title"])) catch {
      e => Err(e)
    })
    is Err(_),
  )
  assert_true(
    (Ok(parse(["review", "report", "packet", "sheet", "--markdown=no"])) catch {
      e => Err(e)
    })
    is Err(_),
  )
}
