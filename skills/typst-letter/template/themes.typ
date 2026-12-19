// The themes: the fonts of a letter and the few measures that go with them.
// To add one, copy an entry and change it. The fonts are the ones in ../fonts
// and those built into Typst; all are free to use and to embed (OFL, GUST).
//
//   text       arguments of `set text` for the body (font, size, weight, features...)
//   par        arguments of `set par` (leading, spacing)
//   small      arguments of `text` for the small print: return address, side column
//   display    arguments of `text` for the name in the letterhead
//   smallcaps  whether the fonts have real small capitals; if not, the
//              letterhead uses smaller capitals instead
//   accent     optional, the colour of rules and name in the layouts that use one

#let themes = (
  // The default. Only the fonts built into Typst.
  libertinus: (
    text: (font: "Libertinus Serif", size: 11pt),
    par: (leading: 0.7em, spacing: 1.15em),
    small: (font: "Libertinus Serif"),
    display: (font: "Libertinus Serif"),
    smallcaps: true,
  ),
  garamond: (
    text: (font: "EB Garamond", size: 12pt, number-type: "old-style"),
    par: (leading: 0.65em, spacing: 1.1em),
    small: (font: "Source Sans 3"),
    display: (font: "EB Garamond"),
    smallcaps: true,
    accent: rgb("#7a1f1f"),
  ),
  source: (
    text: (font: "Source Serif 4", size: 10.5pt),
    par: (leading: 0.75em, spacing: 1.15em),
    small: (font: "Source Sans 3"),
    display: (font: "Source Serif 4"),
    smallcaps: true,
  ),
  // Palatino and Helvetica, in the TeX Gyre versions
  pagella: (
    text: (font: "TeX Gyre Pagella", size: 10.5pt),
    par: (leading: 0.75em, spacing: 1.15em),
    small: (font: "TeX Gyre Heros"),
    display: (font: "TeX Gyre Pagella"),
    smallcaps: true,
  ),
  // A sans-serif letter.
  sans: (
    text: (font: "Source Sans 3", size: 10.5pt),
    par: (leading: 0.8em, spacing: 1.2em),
    small: (font: "Source Sans 3"),
    display: (font: "Source Sans 3", weight: "light"),
    smallcaps: true,
    accent: rgb("#0b6e4f"),
  ),
)
