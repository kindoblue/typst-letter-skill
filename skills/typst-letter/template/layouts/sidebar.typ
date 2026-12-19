// sidebar: logo (or name), date and the sender's data in a column on the right.
#import "../parts.typ": *

#let sidebar(ctx, body) = {
  let me = ctx.sender
  // the side column and the gap before it
  let column = 42mm
  let gap = 10mm

  set page(
    paper: ctx.paper,
    margin: (left: 20mm, right: column + gap + 10mm, top: 45mm, bottom: 30mm),
    background: fold-marks(ctx),
  )

  // the side column hangs in the right margin
  place(top + right, dx: column + gap, block(width: column, {
    set align(left)
    set par(justify: false, leading: 0.9em)
    if has(me, "logo") {
      image(me.logo, width: 30mm)
    } else {
      text(..ctx.theme.display, size: 20pt, fill: accent(ctx), me.name.split(" ").join(linebreak()))
    }
    v(8mm)
    show: small.with(ctx, weight: "medium")
    [#me.place, \ #ctx.date]
    v(35mm)
    me.name
    if has(me, "company") { linebreak() + me.company }
    v(4mm)
    me.address.join(linebreak())
    if has(me, "phone") { linebreak() + [#label(ctx, "phone"): #me.phone] }
    v(4mm)
    let lines = ()
    if has(me, "email") { lines.push(link("mailto:" + me.email, me.email)) }
    if has(me, "url") { lines.push(link(me.url, me.url.replace(regex("^https?://"), ""))) }
    lines.join(linebreak())
  }))

  // no return address: the sender is in the column
  address-field(ctx, return-address: false)
  v(12mm)
  flow(ctx, body)
}
