///|
fn example_map(name : String) -> @font.Charmap raise {
  let data = @fs.read_file_to_bytes("examples/\{name}.ttf")
  guard! @font.FontRef::from_bytes(data) is Some(face)
  face.charmap()
}

///|
test "copy survives in a font with nominal and explicit variant mappings" {
  let map = example_map("full")
  assert_eq(check_copy(map, "礼\n按礼\u{FE00}\n", "copy").length(), 0)
}

///|
test "distinguish a missing base from a missing selector pair" {
  let map = example_map("subset")
  let findings = check_copy(map, "礼\n按礼\u{FE00}\n", "copy")
  assert_eq(findings.length(), 2)
  assert_eq(findings[0], "copy:2:1 U+6309 missing glyph")
  assert_eq(findings[1], "copy:2:2 U+793C U+FE00 missing variation sequence")
}

///|
test "accept a default UVS range and a supplementary selector" {
  let map = example_map("full")
  assert_eq(check_copy(map, "、\u{FE00}礼\u{E0100}", "copy").length(), 0)
}

///|
test "CRLF and bare CR count as one break and a tab as one column" {
  let map = example_map("full")
  let findings = check_copy(map, "礼\r\n\tX\rY", "copy")
  assert_eq(findings.length(), 2)
  assert_eq(findings[0], "copy:2:2 U+0058 missing glyph")
  assert_eq(findings[1], "copy:3:1 U+0059 missing glyph")
}

///|
test "a supplementary scalar and a variation selector each occupy one column" {
  let map = example_map("full")
  let findings = check_copy(map, "\u{1F600}礼\u{E0100}X", "copy")
  assert_eq(findings[0], "copy:1:4 U+0058 missing glyph")
}

///|
test "a selector cannot attach across an input boundary or another selector" {
  let map = example_map("full")
  let findings = check_copy(map, "礼\n\u{FE00}\t\u{FE0F}礼\u{FE00}\u{FE0F}", "copy")
  assert_eq(findings.length(), 3)
  assert_eq(findings[0], "copy:2:1 U+FE00 selector without a base")
  assert_eq(findings[1], "copy:2:3 U+FE0F selector without a base")
  assert_eq(findings[2], "copy:2:6 U+FE0F selector without a base")
}

///|
test "an empty file and a final newline produce no finding" {
  let map = example_map("subset")
  assert_eq(check_copy(map, "", "copy").length(), 0)
  assert_eq(check_copy(map, "礼\n", "copy").length(), 0)
}

///|
test "only a leading byte order mark is discarded before columns are counted" {
  let map = example_map("subset")
  let findings = check_copy(map, "\u{FEFF}礼X\u{FEFF}", "copy")
  assert_eq(findings.length(), 2)
  assert_eq(findings[0], "copy:1:2 U+0058 missing glyph")
  assert_eq(findings[1], "copy:1:3 U+FEFF missing glyph")
}

///|
test "Mongolian free variation selectors can use cmap or shaping" {
  let map = example_map("full")
  let findings = check_copy(map, "\u{1820}\u{180B}\u{1820}\u{180C}\n\u{180F}X\u{180D}", "copy")
  assert_eq(findings.length(), 2)
  assert_eq(findings[0], "copy:2:1 U+180F selector without a base")
  assert_eq(findings[1], "copy:2:2 U+0058 missing glyph")
}
