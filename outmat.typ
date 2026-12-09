#import "@preview/lilaq:0.6.0" as lq

#let colormesh1(csvname, id, title: none) = {
  let output-test = csv(csvname + "_" + str(id) + ".csv")
  lq.diagram(
    width: 2cm, height: 2cm, title: title,
    lq.colormesh(
      lq.linspace(0, 19, num: 20),
      lq.linspace(19, 0, num: 20),
      (x, y) => float(output-test.at(int(x)).at(int(y))),
      map: (black, white)
    )
  )
}

#let colormesh(csvname, id, title: none) = {
  let output-test = csv(csvname + "_" + str(id) + ".csv")
  lq.diagram(
    width: 2cm, height: 2cm, title: title,
    lq.colormesh(
      lq.linspace(1800, 1819, num: 20),
      lq.linspace(2059, 2040, num: 20),
      (x, y) => float(output-test.at(int(x)).at(int(y))),
      map: (black, white)
    )
  )
}
