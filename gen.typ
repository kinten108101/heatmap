#import "outmat.typ"

#let visible = true

#let width = 3cm

#let height = 3cm

#set page(width: width, height: height, margin: (x: 0cm, y: 0cm))

#for i in (
    0, 1, 2,
    5, 7, 9,
    10, 12, 15,
    20, 25, 50,
    100
) {
  box(width: width, height: height, 
  if visible {
    outmat.colormesh("out_heat_matrix", i, title: $i = #{i}$);
  } else { rect(width: 7em, height: 7em) }
  );
  if i < 100 { pagebreak() }
}
