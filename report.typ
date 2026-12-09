#import "bk.typ/template.typ": *
#import "lab1-eval.typ" as eval
#show: doc.with(
  department: [Department of Computer Science and Engineering],
  course: [Parallel Computing]
)
#let lab_1(x) = [Parallel Computing Lab 1:\ #(x.body)]
#set page(columns: 1, margin: (x: 5cm, y: 4cm))
#place(center+top, scope: "parent", float: true)[
#cover(
  lab_1[= Processing a large heat matrix],
  instructor: [La Quốc Nhựt Huân],
  version: "v1.0",
  author: [Lê Nguyễn Gia Bảo],
  department: [Department of Computer Science and Engineering]
)
]
#set heading(numbering: "I.1.")
#v(1cm)
= Introduction
// Heat distribution is an analysis of 

Our goals are:
 - Implement a sequential convolution algorithm that runs correctly for at least 100 iterations.
 - Implement parallizations of the sequential convolution algorithm
 - Evaluate to show that the parallized versions are more performant than the sequential version

= Methodology

For this report, I will implement three algorithms. The main one is convolution, the rest are its two parallelized variants.

_Convolution by sliding window_. For this report, we assume stride $s = 1$, a padding offset $p = 1$, and matrix size of 4000-by-4000. Convolution is run for at least 100 iterations. We implement the sliding window algorithm as detailed in the lab note.

_Parallelization_. We made a key observation which is that, between slides, the window's input data are never shared, and input data - being a single 3-by-3 square - are never mixed with output data - being a cell; in other words, there's data independence between slides. It is possible to run each slide independently parallel. Synchronization occurs when the output buffer has been filled completely, at which point the buffer will be swapped and the process cycles and continues. When parallelize, we observe that the side-lengths of the matrix is of a constant value of 4000. Since the for-loop relies on the value

```c #define mat_width 4000```

it's possible to apply OpenMP's static scheduling for parallelization.

_Parallelization further - specialization_, Utilized loop-unrolling. We can observe that the kernel size is 3 by 3, it is constant not just within an iteration but within this whole program and its specification. Since the kernel for-loop relies on the value

```c #define kern_size 9```

it's possible to perform OpenMP's loop unrolling.

= Implementation

I built a C++ project, containing these algorithms and some infra for running and testing in the form of a build system. The source code is in the archive, or can also be #link("https://github.com/kinten108101/heatmap", text(fill: color.blue)[found online here]).

The C++ project is a self-contained single file `heatmat.cpp`, which contains three functions that correspond to three algorithms respectively. $"fold"$ implements the base convolution algorithm, while $"fold"_p$ (coded as `fold_2`) and $"fold"_(p"1")$ (coded as `fold_3`) are the parallelized variants.

The C++ project contains these functions, but itself is also source that is compiled into an executable - a CLI. There is no formal argument parsing; instead, the file `heatmat.cpp` is treated like a script whose main function can be edited to run desired behaviors. We use this to generate visualizations for @results and @eval.

Besides programming in the C++ programming language, I also used Typst @typst as a typesetting system / programming language for rendering this report. I used Nix @nix to specify a reproducible development environment. Tools like the GNU C / C++ compiler, the Typst compiler for writing this lab report, etc, are available as Nix packages.

== Whole processing <whole-processing>

We load the whole matrix. At any time during execution, there are two _matrix buffers_. These are the input-side matrix and the output-side matrix respectively. Iterations are done in for loops. The for loop runs `fold` to transform the input-side matrix to the output-side matrix. At the end of the matrix, we run operations to save the output-side matrix to a file, these operations are for debugging purposes and can be ommitted for faster execution when necessary.

= Results <results>

For empirical proofs that the algorithm works, I rendered the stages of the heat matrix into frames, as can be seen in @lol0 and @lol. Besides the file `heat_matrix.csv` supplied by the instructor which is a uniform 4000-by-4000 matrix where there is a "hole" of non-default values in the center, I also tested on my own sample `heat_matrix1.csv` which is same as the lab one except that value at index $(1,4)$ is $1$ and at index $(3,6)$ is $5$. The format of the render is that we focus only on a block of 20-by-20 cells instead of the whole 4000-by-4000 matrix. For @lol0, it is a range 20-by-20 at offset index $(0,0)$. For @lol, it is range 20-by-20 at offset index $(1800,2040)$. This is a technical constraint when rendering diagrams in Typst. Nonetheless, we believe that this range is illustrative enough of the effect of the algorithms, because we observed that values outside of the range rarely change. We only chose to focus on some selected iterations $i = (0,2,5,10,12,15,20,50,100)$ instead of a full range of $i = [0...100]$ to save reading space here and disk space in rendering these diagrams.

#let visible = true

#place(top, scope: "parent", float: true)[
#figure(
  eval.heat-grid1(visible: visible),
  caption: [Result of convolving over `heat_matrix1.csv` range 20-by-20 at offset index $(0,0)$]
) <lol0>
]

#place(top, scope: "parent", float: true)[
#figure(
  eval.heat-grid(visible: visible),
  caption: [Results of convolving over `heat_matrix.csv` range 20-by-20 at offset index $(1800,2040)$]
) <lol>
]

The full series of changes was compiled into animation videos which should be bundled in this archive, or can be #link("https://github.com/kinten108101/heatmap/tree/main/video1.mp4", text(fill: color.blue)[found online here]) and #link("https://github.com/kinten108101/heatmap/tree/main/video.mp4", text(fill: color.blue)[here]).

_Infrastructure for conducting evaluation_. Using Typst has enabled me to generate diagram images in document. These were parsed from CSVs and rendered using Typst's Lilaq library @typ-lilaq. I used a similar technique to render animations. Compiling the file `gen.typ` will yield animation frames of the stages in PDf pages form, which I later converted into MP4 form.

= Evaluation <eval>

We perform evaluation on `heat_matrix.csv`. The full list of recorded execution times can be found in the file `run_fold.csv`, `run_fold_2.csv`, and `run_fold_3.csv`. One can also rerun `heatmat.cpp` which will yield similar results. A summary of the values are shown in @table0.

_Speed-up of parallelization_. We use three metrics: execution time $T$, speedup $S$, and efficiency $E$. Where $T$ is extracted from recording, $S$ is derived by ratio-ing execution times as in $S = T / T_"p"$ and $E$ is speedup normalized by processor count as in $E = S / N = T / (N T_"p")$ where $N$ is number of processors. For @table0, through testing I found that by default for OpenMP $N = 4$ on my machine and is the best value for running on my machine, so I used this value.

#place(top+center, scope: "parent", float: true)[
#figure(
  eval.table0(),
  caption: [Performance results of running the three implementations]
) <table0>
]

_Memory consumption_. While I don't have a formal strategy to evaluate memory efficiency, it is still worth noting that, due to the implementation of @whole-processing, memory is kept at a constant 256.3MB. This is because I store two matrix buffers and keep swapping them.

= Discussion

We used to adopt lazy loading of data, which was different from @whole-processing. However, not only was the algorithm complex, but the piecemeal nature would obstruct static scheduling on whole matix. This can be future work.

// There are some unresolved phenomena. For example, does performing IO (i.e. saving results to files) affect OpenMP's parallelism? Apparently, marshal-then-write the matrix negatively impacts parallelism, compared to writing to $"ofstream"$ eagerly

// Typst has allowed us to integrate 

#bibliography("works.yml")
