// classic: name and title large and centred at the top of every page, address and contacts at the bottom.
#import "../parts.typ": *

#let classic(ctx, body) = {
  let me = ctx.sender
  set page(
    paper: ctx.paper,
    margin: (left: 25mm, right: 20mm, top: 45mm, bottom: 40mm),
    header-ascent: 0pt,
    // name and title shrink together when one of them is too long
    header: align(center + horizon, text(..ctx.theme.display, fill: accent(ctx), fit(stack(
      spacing: 6mm,
      text(size: 38pt, tracking: 0.2em, caps(ctx, me.name)),
      if has(me, "title") { text(size: 22pt, caps(ctx, me.title)) },
    )))),
    footer: align(center, text(tracking: 0.2em, caps(ctx, {
      fit(me.address.join([ #sym.dot.c ]))
      let contacts = ()
      if has(me, "email") { contacts.push(icon[✉] + h(0.5em) + link("mailto:" + me.email, me.email)) }
      if has(me, "phone") { contacts.push(icon[☎] + h(0.5em) + me.phone) }
      contacts.join(h(2em))
    }))),
    background: fold-marks(ctx),
  )

  // the text starts at 25 mm, the address field at 20
  place(top + left, dx: -5mm, address-field(ctx))
  v(53mm)

  align(right)[#me.place, #ctx.date]
  v(2mm)
  flow(ctx, body)
}
