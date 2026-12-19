// letter: what a letter imports.
//
//   #import "/template/letter.typ": letter
//   #show: letter.with(to: (...), subject: "...", opening: [...], closing: [...])
//
// scripts/letter.py compiles it: it puts this folder and the sender's file
// beside the letter. theme, layout, paper and digital can also come from the
// command line (--theme, --layout, --paper, --digital), which is how the
// specimen compiles one letter in every combination; a value given in the
// letter wins.
#import "themes.typ": themes
#import "parts.typ": format-date, has
#import "layouts/classic.typ": classic
#import "layouts/sidebar.typ": sidebar
#import "layouts/modern.typ": modern

#let layouts = (classic: classic, sidebar: sidebar, modern: modern)

#let letter(
  to: (),            // the lines of the address
  subject: none,
  opening: none,
  closing: none,
  enclosures: (),
  date: auto,        // today, or a datetime, or content
  lang: "en",        // hyphenation, date, labels: en, it, nl, de, fr
  paper: auto,       // "a4" (the default) or "us-letter"
  digital: auto,     // true: no fold marks, no return address in the window
  sender: auto,      // the sender file letter.py found, or a dictionary with the same keys
  theme: auto,       // a name in themes.typ, or a dictionary like those
  layout: auto,      // "classic" (the default if the sender has a title and an email or
                     // a phone number), "modern" (the default otherwise), "sidebar",
                     // or a function (ctx, body)
  body,
) = {
  let pick(value, key, default) = if value != auto { value } else { sys.inputs.at(key, default: default) }
  let named(value, among, what) = {
    if type(value) != str { return value }
    assert(value in among, message: "unknown " + what + " \"" + value + "\": there are " + among.keys().join(", "))
    among.at(value)
  }
  let theme = named(pick(theme, "theme", "libertinus"), themes, "theme")
  let paper = pick(paper, "paper", "a4")
  assert(paper in ("a4", "us-letter"), message: "paper is \"a4\" or \"us-letter\"")
  let digital = pick(digital, "digital", false) in (true, "true")
  let sender = if sender != auto { sender } else if sys.inputs.at("sender", default: "none") == "file" { toml("/sender.toml") }
  assert(sender != none, message: "no sender: pass --sender FILE, or put a sender.toml beside the letter")
  for key in ("name", "address", "place") {
    assert(key in sender, message: "the sender has no \"" + key + "\"")
  }
  // classic needs a title under the name and an email or a phone number beside
  // the address at the foot, or both ends of the page look bare: without, modern
  let full = has(sender, "title") and (has(sender, "email") or has(sender, "phone"))
  let layout = named(pick(layout, "layout", if full { "classic" } else { "modern" }), layouts, "layout")
  let day = if date == auto { datetime.today() } else { date }

  set document(title: subject, author: sender.name)
  set text(..theme.text, lang: lang)
  set par(justify: true, ..theme.par)

  layout((
    sender: sender, to: to, subject: subject, opening: opening, closing: closing,
    enclosures: enclosures, date: format-date(day, lang), digital: digital,
    paper: paper, lang: lang, theme: theme,
  ), body)
}
