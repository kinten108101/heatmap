#import "lab1-eval.typ" as eval

= Evaluation <sys.eval>

I performed evaluation on `heat_matrix.csv`. The full list of recorded execution times can be found in the file `run_fold.csv`, `run_fold_2.csv`, and `run_fold_3.csv`. One can also rerun `heatmat.cpp` which will yield similar results. A summary of the values are shown in @table0.

_Speed-up of parallelization_. We use three metrics: execution time $T$, speedup $S$, and efficiency $E$. Where $T$ is extracted from recording, $S$ is derived by ratio-ing execution times as in $S = T / T_"p"$ and $E$ is speedup normalized by processor count as in $E = S / N = T / (N T_"p")$ where $N$ is number of processors. For @table0, through testing I found that by default for OpenMP $N = 4$ on my machine and is the best value for running on my machine, so I used this value.

#place(
    top+center,
    scope: "parent", float: true
)[
#figure(
  eval.table0(),
  caption: [Performance results of running the three implementations]
) <table0>
]

_Memory consumption_. While I don't have a formal strategy to evaluate memory efficiency, it is still worth noting that, due to the implementation of @whole-processing, memory is kept at a constant 256.3MB. This is because I store two matrix buffers and keep swapping them.
