// modern: a small letterhead on the left above a rule, the sender's data and
// the date in a block beside the address field (DIN 5008), no footer but the
// page number from the second page.
#import "../parts.typ": *

#let modern(ctx, body) = {
  let me = ctx.sender
  let head = 30mm
  set page(
    paper: ctx.paper,
    margin: (left: 25mm, right: 20mm, top: head, bottom: 30mm),
    background: fold-marks(ctx),
    footer: context if counter(page).get().first() > 1 {
      align(right, small(ctx, counter(page).display("1 / 1", both: true)))
    },
  )

  // the letterhead, 15 mm from the top of the sheet
  place(top + left, dy: 15mm - head, block(width: 100%, {
    text(..ctx.theme.display, size: 20pt, fill: accent(ctx), me.name)
    if has(me, "title") {
      h(1fr)
      small(ctx, size: 9pt, tracking: 0.08em, upper(me.title))
    }
    v(-2mm)
    line(length: 100%, stroke: 0.5pt + accent(ctx))
  }))

  // the address field, 45 mm from the top, and the information block beside it
  place(top + left, dx: -5mm, dy: 45mm - head, address-field(ctx))
  place(top + right, dy: 50mm - head, block(width: 55mm, {
    set par(justify: false, leading: 0.8em)
    show: small.with(ctx, size: 8.5pt)
    me.address.join(linebreak())
    v(3mm)
    let contacts = ()
    if has(me, "phone") { contacts += (icon[☎], me.phone) }
    if has(me, "email") { contacts += (icon[✉], link("mailto:" + me.email, me.email)) }
    if has(me, "url") { contacts += (icon[⌂], link(me.url, me.url.replace(regex("^https?://"), ""))) }
    if contacts.len() > 0 {
      grid(columns: 2, column-gutter: 0.6em, row-gutter: 0.8em, ..contacts)
    }
    v(6mm)
    [#me.place, #ctx.date]
  }))
  v(45mm - head + 45mm + 10mm)

  flow(ctx, body)
}
