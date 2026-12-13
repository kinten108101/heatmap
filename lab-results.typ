#import "lab1-eval.typ" as eval

= Results <results>

#let visible = false

For empirical proofs that the algorithm works, I rendered the stages of the heat matrix into frames, as can be seen in @lol0 and @lol. Besides the file `heat_matrix.csv` supplied by the instructor which is a uniform 4000-by-4000 matrix where there is a "hole" of non-default values in the center, I also tested on my own sample `heat_matrix1.csv` which is same as the lab one except that value at index $(1,4)$ is $1$ and at index $(3,6)$ is $5$. The format of the render is that we focus only on a block of 20-by-20 cells instead of the whole 4000-by-4000 matrix. For @lol0, it is a range 20-by-20 at offset index $(0,0)$. For @lol, it is range 20-by-20 at offset index $(1800,2040)$. This is a technical constraint when rendering diagrams in Typst. Nonetheless, we believe that this range is illustrative enough of the effect of the algorithms, because we observed that values outside of the range rarely change. I only chose to focus on some selected iterations $i = (0,2,5,10,12,15,20,50,100)$ instead of a full range of $i = [0...100]$ to save reading space here and disk space in rendering these diagrams.

#place(
    top,
    scope: "parent", float: true
)[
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

