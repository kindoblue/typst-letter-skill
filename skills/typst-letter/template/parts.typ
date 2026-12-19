// The pieces the layouts share. A layout receives a dictionary `ctx` with
// sender, to, subject, opening, closing, enclosures, date (already formatted),
// digital, paper, lang and theme.

#let months = (
  en: ("January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"),
  it: ("gennaio", "febbraio", "marzo", "aprile", "maggio", "giugno", "luglio", "agosto", "settembre", "ottobre", "novembre", "dicembre"),
  nl: ("januari", "februari", "maart", "april", "mei", "juni", "juli", "augustus", "september", "oktober", "november", "december"),
  de: ("Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"),
  fr: ("janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"),
)

#let labels = (
  en: (enclosures: "Encl.", phone: "Phone"),
  it: (enclosures: "Allegati", phone: "Tel."),
  nl: (enclosures: "Bijlagen", phone: "Tel."),
  de: (enclosures: "Anlagen", phone: "Tel."),
  fr: (enclosures: "P.J.", phone: "Tél."),
)

// datetime.display() has English month names only
#let format-date(date, lang) = {
  if type(date) != datetime { return date }
  let month = months.at(lang, default: months.en).at(date.month() - 1)
  let (day, year) = (str(date.day()), str(date.year()))
  if lang not in months or lang == "en" { month + " " + day + ", " + year }
  else if lang == "de" { day + ". " + month + " " + year }
  else if day == "1" and lang == "it" { "1º " + month + " " + year }
  else if day == "1" and lang == "fr" { "1er " + month + " " + year }
  else { day + " " + month + " " + year }
}

// whether the sender has this piece of data: phone, email, title and the like
// may be left out, or left empty
#let has(sender, key) = key in sender and sender.at(key) not in (none, "")

#let label(ctx, key) = labels.at(ctx.lang, default: labels.en).at(key)

#let accent(ctx) = ctx.theme.at("accent", default: black)

// Small capitals, or smaller capitals where the font has none. Small capitals
// replace the lowercase only, so a word in capitals (the QT of a Dutch postcode)
// and the lining figures would stand taller than the rest: the first is
// lowered, the figures become old-style where the font has them. The rule
// rewrites the whole run of text: replacing the word alone loses the tracking
// of the spaces around it.
#let caps(ctx, body) = if ctx.theme.smallcaps {
  let word = regex("\\b\\p{Lu}{2,}\\b")
  show regex(".*\\b\\p{Lu}{2,}\\b.*"): it => it.text.replace(word, m => lower(m.text))
  set text(number-type: "old-style")
  smallcaps(body)
} else {
  text(size: 0.8em, upper(body))
}

// the small print
#let small(ctx, size: 8pt, ..args, body) = text(..ctx.theme.small, size: size, ..args, body)

// an icon, from a font that comes with Typst (macOS would render it as emoji)
#let icon(symbol) = text(font: "DejaVu Sans Mono", size: 1.25em, tracking: 0pt, symbol)

// one line of text, made smaller if it is wider than the space there is
#let fit(body) = layout(size => {
  let width = measure(body).width
  if width > size.width { scale(size.width / width * 100%, reflow: true, body) } else { body }
})

// fold marks at 105 and 210 mm and, longer, the punch mark; for page.background.
// They belong to an A4 sheet in a DIN envelope.
#let fold-marks(ctx) = if not ctx.digital and ctx.paper == "a4" {
  for (y, length) in ((105mm, 2mm), (148.5mm, 4mm), (210mm, 2mm)) {
    place(top + left, dx: 3.5mm, dy: y, line(length: length, stroke: 0.4pt))
  }
}

// The address field of a DIN envelope, 85 by 45 mm: on the sheet it is 20 mm
// from the left edge and 45 mm from the top, and placing it there is up to the
// layout. On A4 paper it starts with the return address, to show through the window.
#let address-field(ctx, return-address: true) = block(width: 85mm, height: 45mm, {
  if return-address and not ctx.digital and ctx.paper == "a4" {
    fit(box(stroke: (bottom: 0.4pt), inset: (bottom: 2pt), small(ctx, size: 7pt,
      (ctx.sender.name, ..ctx.sender.address).join(", "))))
  }
  v(1fr)
  set par(justify: false, leading: 0.65em)
  ctx.to.join(linebreak())
  v(1fr)
})

// subject, opening, text, closing, signature, enclosures
#let flow(ctx, body) = {
  if ctx.subject != none {
    strong(ctx.subject)
    v(8mm)
  }
  ctx.opening
  parbreak()
  body
  v(4mm)
  block(breakable: false, {
    ctx.closing
    if has(ctx.sender, "signature") {
      v(2mm)
      image(ctx.sender.signature, height: 14mm)
      v(1mm)
    } else {
      v(12mm)
    }
    ctx.sender.name
  })
  if ctx.enclosures.len() > 0 {
    v(6mm)
    [#label(ctx, "enclosures"): #ctx.enclosures.join(", ")]
  }
}
