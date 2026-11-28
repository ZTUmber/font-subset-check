///|
fn selector(ch : Char) -> Bool {
  let cp = ch.to_int()
  mongolian_selector(ch) ||
  (0xFE00 <= cp && cp <= 0xFE0F) || (0xE0100 <= cp && cp <= 0xE01EF)
}

///|
fn mongolian_selector(ch : Char) -> Bool {
  let cp = ch.to_int()
  (0x180B <= cp && cp <= 0x180D) || cp == 0x180F
}

///|
fn notation(ch : Char) -> String {
  "U+" + ch.to_int().to_string(radix=16).to_upper().pad_start(4, '0')
}

///|
fn has_nominal(map : @font.Charmap, ch : Char) -> Bool {
  match map.map(ch.to_int().reinterpret_as_uint()) {
    Some(id) => id.to_int() != 0
    None => false
  }
}

///|
fn has_sequence(map : @font.Charmap, base : Char, vs : Char) -> Bool {
  match map.map_variant(base.to_int().reinterpret_as_uint(), vs.to_int().reinterpret_as_uint()) {
    Some(UseDefault) => has_nominal(map, base)
    Some(Variant(id)) => id.to_int() != 0
    None => false
  }
}

///|
/// Locate missing nominal glyphs and explicit variation sequences.
/// Mongolian free variation selectors can also be resolved during shaping.
/// Lines and Unicode scalar columns start at one. CRLF counts as one line break.
fn check_copy(map : @font.Charmap, text : String, path : String) -> Array[String] {
  let chars = text.to_array()
  let findings : Array[String] = []
  let mut i = if !chars.is_empty() && chars[0] == '\u{FEFF}' { 1 } else { 0 }
  let mut line = 1
  let mut column = 1
  while i < chars.length() {
    let ch = chars[i]
    if ch == '\r' || ch == '\n' {
      if ch == '\r' && i + 1 < chars.length() && chars[i + 1] == '\n' {
        i += 1
      }
      line += 1
      column = 1
    } else if ch == '\t' {
      column += 1
    } else {
      if selector(ch) {
        findings.push("\{path}:\{line}:\{column} \{notation(ch)} selector without a base")
      } else if i + 1 < chars.length() && selector(chars[i + 1]) {
        let vs = chars[i + 1]
        if !has_sequence(map, ch, vs) {
          if mongolian_selector(vs) {
            if !has_nominal(map, ch) {
              findings.push("\{path}:\{line}:\{column} \{notation(ch)} missing glyph")
            }
          } else {
            findings.push("\{path}:\{line}:\{column} \{notation(ch)} \{notation(vs)} missing variation sequence")
          }
        }
        i += 1
        column += 1
      } else if !has_nominal(map, ch) {
        findings.push("\{path}:\{line}:\{column} \{notation(ch)} missing glyph")
      }
      column += 1
    }
    i += 1
  }
  findings
}
