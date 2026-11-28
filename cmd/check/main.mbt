///|
#cfg(target="js")
let first_argument : Int32 = 2

///|
#cfg(not(target="js"))
let first_argument : Int32 = 1

///|
fn run() -> Int {
  let args = @env.args()
  guard args.length() >= first_argument + 2 else {
    eprintln("Usage: font-subset-check FONT TEXT [TEXT ...]")
    return 2
  }
  let font_path = args[first_argument]
  let data = @fs.read_file_to_bytes(font_path) catch {
    _ => {
      eprintln("\{font_path}: cannot read font")
      return 2
    }
  }
  guard @font.FontRef::from_bytes(data) is Some(face) else {
    eprintln("\{font_path}: expected an OpenType or TrueType font")
    return 2
  }
  let map = face.charmap()
  guard map.has_map() else {
    eprintln("\{font_path}: font has no supported nominal character map")
    return 2
  }
  let mut exit_code = 0
  for i in (first_argument + 1)..<args.length() {
    let path = args[i]
    let raw = @fs.read_file_to_bytes(path) catch {
      _ => {
        eprintln("\{path}: cannot read text")
        exit_code = 2
        continue
      }
    }
    let text = @utf8.decode(raw[:]) catch {
      _ => {
        eprintln("\{path}: expected UTF-8 text")
        exit_code = 2
        continue
      }
    }
    let findings = check_copy(map, text, path)
    for finding in findings {
      println(finding)
    }
    if !findings.is_empty() && exit_code == 0 {
      exit_code = 1
    }
  }
  exit_code
}

///|
#cfg(target="js")
extern "js" fn finish(code : Int) -> Unit =
  #| (code) => { process.exitCode = code }

///|
#cfg(not(target="js"))
fn finish(code : Int) -> Unit {
  if code != 0 {
    @env.exit(code)
  }
}

///|
fn main {
  finish(run())
}
