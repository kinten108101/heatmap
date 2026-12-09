#import "outmat.typ"
#import "@preview/oxifmt:1.0.0": strfmt

#let speedup(orig, new) = {
  let val = orig / new
  val
}

#let efficiency(orig, new, n: 1) = {
  let val = orig / (n*new)
  val
}

#let getval(dat, i) = float(dat.at(i).at(0))

#let gettot(dat) = dat.map(v => v.at(0)).map(float).fold(0.0, (acc, x) => acc + x)

#let getavg(dat) = {
  let tot = gettot(dat)
  let n = dat.len()
  tot / n
}

#let fmt(fl) = [#{strfmt("{0:.2}", fl)}s]

#let fmt0(fl) = [#{strfmt("{0:.2}", fl)}]

#let table0() = {
  let dat_run_fold = csv("run_fold.csv")
  let dat_run_fold_2 = csv("run_fold_2.csv")
  let dat_run_fold_3 = csv("run_fold_3.csv")
  table(
    columns:
    (auto,  auto,  auto,  auto,   auto,    auto,      auto, auto),
    [Name], $T_0$, $T_1$, $T_10$, $T_100$, $T_"avg"$, $S$,  $E$,
    $"fold"$,
    fmt(getval(dat_run_fold, 0)),
    fmt(getval(dat_run_fold, 1)),
    fmt(getval(dat_run_fold, 10)),
    fmt(getval(dat_run_fold, 100)),
    fmt(getavg(dat_run_fold)),
    fmt0(0.4 / 0.4),
    [],
    $"fold"_p$,
    fmt(getval(dat_run_fold_2, 0)),
    fmt(getval(dat_run_fold_2, 1)),
    fmt(getval(dat_run_fold_2, 10)),
    fmt(getval(dat_run_fold_2, 100)),
    fmt(getavg(dat_run_fold_2)),
    fmt0(speedup(getavg(dat_run_fold), getavg(dat_run_fold_2))),
    fmt0(efficiency.with(n: 4)(getavg(dat_run_fold), getavg(dat_run_fold_2))),
    $"fold"_(p"1")$,
    fmt(getval(dat_run_fold_3, 0)),
    fmt(getval(dat_run_fold_3, 1)),
    fmt(getval(dat_run_fold_3, 10)),
    fmt(getval(dat_run_fold_3, 100)),
    fmt(getavg(dat_run_fold_3)),
    fmt0(speedup(getavg(dat_run_fold), getavg(dat_run_fold_3))),
    fmt0(efficiency.with(n: 4)(getavg(dat_run_fold), getavg(dat_run_fold_3))),
  )
}

#let heat-grid1(visible: false) = {
grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 5pt,
..((
    0,  2,  5,
    10, 12, 15,
    20, 50, 100
).map(i => {
  align(horizon+center,
  if visible {
    outmat.colormesh1("out_heat_matrix", i, title: $i = #{i}$)
  } else { rect(width: 7em, height: 7em) }
  )
}))
)
}

#let heat-grid(visible: false) = {
grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 5pt,
..((
    0,  2,  5,
    10, 12, 15,
    20, 50, 100
).map(i => {
  align(horizon+center,
  if visible {
    outmat.colormesh("out_heat_matrix", i, title: $i = #{i}$)
  } else { rect(width: 7em, height: 7em) }
  )
}))
)
}

