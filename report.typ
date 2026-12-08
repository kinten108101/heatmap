#import "@preview/lilaq:0.6.0" as lq
#import "bk.typ/template.typ": *
#import "lab1-eval.typ" as eval
#show: doc.with(
  department: [Computer Science Department],
  course: [Parallel Computing]
)
#set heading(numbering: "I.1.")
#let lab_1(x) = [Parallel Computing Lab 1:\ #(x.body)]
#cover(
  lab_1[= Processing a large heat matrix],
  instructor: [La Quốc Nhựt Huân],
  version: "v1.0",
  department: [Department of Computer Science]
)
#pagebreak()
#set page(margin: (x: 5cm, y: 5cm))
== Introduction
Heat distribution is an analysis of 

Our goals are:
 - Implement a sequential convolution algorithm that runs correctly for at least 100 iterations.
 - Implement parallizations of the sequential convolution algorithm
 - Evaluate to show that the parallized versions are more performant than the sequential version

== Methodology

I will make three algorithms. Convolution and its two variants.

_Convolution by sliding window_. For this exercise, we assume stride $s = 1$, a padding offset $p = 1$, and matrix size of 4000-by-4000. Convolution is run for at least 100 iterations.

_Parallelization_. We made a key observation which is that, between slides, the window's input data are never shared, and input data - being a single 3-by-3 square - are never mixed with output data - being a cell; in other words, there's data independence between slides. It is possible to run each slide independently parallel. Synchronization occurs when the output buffer has been filled completely, at which point the buffer will be swapped and the process cycles and continues.

_Specialization_, Utilized loop-unrolling

```c #define MAT_SIZE 4000```

== Implementation

I built a C++ project, containing these algorithms and some infra for running and testing in the form of a build system. The source code is in the archive, or can also be #link("https://github.com/kinten108101/heatmap", text(fill: color.blue)[found online here]).

Besides programming in the C++ programming language, I also used Typst @typst as a typesetting system / programming language for rendering this report. I used Nix @nix to specify a reproducible development environment. Tools like the GNU C / C++ compiler, the Typst compiler for writing this lab report, etc, are available as Nix packages.

=== Whole processing <whole-processing>

We load the whole matrix. At any time during execution, there are two _matrix buffers_. These are the input-side matrix and the output-side matrix respectively. Iterations are done in for loops. The for loop runs `fold` to transform the input-side matrix to the output-side matrix. At the end of the matrix, we run operations to save the output-side matrix to a file, these operations are for debugging purposes and can be ommitted for faster execution when necessary.

== Results

For empirical proofs that the algorithm works, we render the stages of the heat matrix into frames, as can be seen in XXX.

#let colormesh(csvname, id) = {
  let output-test = csv(csvname + "_" + str(id) + ".csv")
  lq.diagram(
    width: 2cm, height: 2cm,
    lq.colormesh(
      lq.linspace(0, 19, num: 20),
      lq.linspace(19, 0, num: 20),
      (x, y) => float(output-test.at(int(x)).at(int(y))),
      map: (black, white)
    )
  )
}

#for i in (
    0,  2,  5,
    10, 12, 15,
    25, 50, 100
) {
  colormesh("out_heat_matrix", i)
} 

_Infrastructure for conducting evaluation_. Using Typst has enabled me to generate images in document. These were parsed from CSVs and rendered using Typst's Lilaq library @typ-lilaq.

The full series of changes was compiled into an animation video which should be bundled in this archive, or can be #link("https://github.com/kinten108101/heatmap/tree/main/heat.mp4", text(fill: color.blue)[found online here]).

== Evaluation

_Speed-up of parallelization_. We use three metrics: execution time $T$, speedup $S$, and efficiency $E$. Where $T$ is extracted from recording, $S$ is derived by ratio-ing exeuction times as in $S = T_0 / T_1$ and $E = S / N$ is.

#eval.table0()

_Memory consumption_. While I don't have a formal strategy to evaluate memory efficiency, it is still worth noting that, due to the implementation of @whole-processing, memory is kept at a constant 256.3MB. This is because I store two matrix buffers and keep reusing them.

== Discussion

We used to adopt lazy loading of data, which was different from @whole-processing. However, not only was the algorithm complex, but the piecemeal nature would obstruct static scheduling on whole matix.

For example, does saving results to files matter? Apparently, marshal-then-write the matrix negatively impacts parallelism, compared to writing to $"ofstream"$ eagerly

#bibliography("works.yml")
