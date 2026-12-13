= Implementation

I built a C++ project, containing these algorithms and some infra for running and testing in the form of a build system. The source code is in the archive, or can also be #link("https://github.com/kinten108101/heatmap", text(fill: color.blue)[found online here]).

The C++ project is a self-contained single file `heatmat.cpp`, which contains three functions that correspond to three algorithms respectively. $"fold"$ implements the base convolution algorithm, while $"fold"_p$ (coded as `fold_2`) and $"fold"_(p"1")$ (coded as `fold_3`) are the parallelized variants.

The C++ project contains these functions, but itself is also source that is compiled into an executable - a CLI. There is no formal argument parsing; instead, the file `heatmat.cpp` is treated like a script whose main function can be edited to run desired behaviors. I used this to generate visualizations for @results and @sys.eval.

Besides programming in the C++ programming language, I also used Typst @typst as a typesetting system / programming language for rendering this report. I used Nix @nix to specify a reproducible development environment. Tools like the GNU C / C++ compiler, the Typst compiler for writing this lab report, etc, are available as Nix packages.

== Whole processing <whole-processing>

We load the whole matrix. At any time during execution, there are two _matrix buffers_. These are the input-side matrix and the output-side matrix respectively. Iterations are done in for loops. The for loop runs `fold` to transform the input-side matrix to the output-side matrix. At the end of the matrix, we run operations to save the output-side matrix to a file, these operations are for debugging purposes and can be ommitted for faster execution when necessary.


