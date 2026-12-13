= Methodology

For this report, I will implement three algorithms. The main one is convolution, the rest are its two parallelized variants.

_Convolution by sliding window_. For this report, we assume stride $s = 1$, a padding offset $p = 1$, and matrix size of 4000-by-4000. Convolution is run for at least 100 iterations. I implemented the sliding window algorithm as detailed in the lab note.

_Parallelization_. We made a key observation which is that, between slides, the window's input data are never shared, and input data - being a single 3-by-3 square - are never mixed with output data - being a cell; in other words, there's data independence between slides. It is possible to run each slide independently parallel. Synchronization occurs when the output buffer has been filled completely, at which point the buffer will be swapped and the process cycles and continues. When parallelize, we observe that the side-lengths of the matrix is of a constant value of 4000. Since the for-loop relies on the value

```c #define mat_width 4000```

it's possible to apply OpenMP's static scheduling for parallelization.

_Parallelization further - specialization_. Utilized loop-unrolling. We can observe that the kernel size is 3 by 3, it is constant not just within an iteration but within this whole program and its specification. Since the kernel for-loop relies on the value

```c #define kern_size 9```

it's possible to perform OpenMP's loop unrolling.


