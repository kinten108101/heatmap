#let table0() = {
  table(
    columns:
    (auto,     auto,     auto,     auto,        auto,      auto),
    [Name],    [Time 1], [Time 2], [Time avg.], [Speedup], [Efficiency],
    $"fold"$,    [0.40s],  [],       [],          [],        [],
    $"fold"_p$,  [0.17s],  [],       [],          [],        [],
    $"fold"_(p"1")$, [0.13s],  [],       [],          [],        [],
  )
}
