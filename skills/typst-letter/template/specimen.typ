// The contact sheet: the first pages scripts/letter.py compiled into
// /specimen/, one row of themes per layout.
#import "letter.typ": themes, layouts

#let chosen(key, all) = sys.inputs.at(key, default: all.keys().join(" ")).split(" ")
#let per-row = calc.min(5, chosen("themes", themes).len())
#set page(width: 20mm + per-row * 100mm, height: auto, margin: 10mm)
#set text(font: "Libertinus Serif", size: 10pt)

#let face(args) = args.font + if "weight" in args { " " + str(args.weight) }

#for layout in chosen("layouts", layouts) {
  block(below: 5mm, text(size: 18pt, layout))
  grid(
    columns: (1fr,) * per-row, gutter: 6mm,
    ..chosen("themes", themes).map(name => {
      let theme = themes.at(name)
      box(stroke: 0.4pt + gray, image("/specimen/" + layout + "-" + name + ".pdf", width: 100%))
      linebreak()
      [*#name* --- #face(theme.text) #theme.text.size.pt() pt, #face(theme.small)]
    })
  )
  v(8mm)
}
