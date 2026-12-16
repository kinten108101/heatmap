#import "lib-mat.typ" as mat

= Methodology

#let example_convolution_graphics() = {
  import mat: *
  let transformation_matrix = mat_mul( // play with these to see how it looks
    transform_scale(0.7,0.7,0.7),
    transform_rot_x(0.05*calc.pi),
    transform_rot_y(0.3*calc.pi),
  ) // the transformation applies from bottom up cause uhhh idk feels more like matrix multiplication order or sth
  let base_matrix = make_mat((
    ( 1, 2, 3, 4,),
    ( 5, 6, 7, 8,),
    ( 9,10,11,12,),
    (13,14,15,16,),
  ))
  let layer1 = 4
  let layer2 = 7.2
  let kernel_matrix = make_mat((
    ( 17,-18,1),
    (-19, 20,2),
    ( 5,  7, 9),
  ), z: layer1)
  let result_matrix = make_mat((
    ( 1*17 - 2*18 - 5*19 + 6*20,none,), // lol
    (none,none,),
  ), z: layer2)
  let kernel_lines = (
    make_line((0,0,0),(0,0,layer1),),
    make_line((3,0,0),(3,0,layer1),),
    make_line((3,3,0),(3,3,layer1),),
    make_line((0,3,0),(0,3,layer1),),
  )
  let result_lines = (
    make_line((0,0,layer1),(0,0,layer2),),
    make_line((3,0,layer1),(1,0,layer2),),
    make_line((3,3,layer1),(1,1,layer2),),
    make_line((0,3,layer1),(0,1,layer2),),
  )
  let base_styling = (
    line: (stroke: (paint: rgb("#cccccc"), thickness: 1pt), fill: rgb("#ffffff")),
    text: (fill: rgb("#000"))
  )
  let highlight_styling = (
    line: (stroke: (paint: rgb("#385723"), thickness: 1pt), fill: rgb("#e2f0d9"),),
    text: (fill: rgb("#000000dd"),)
  )
  let kernel_styling = (
    line: (stroke: (paint: rgb("#c65911"), thickness: 1pt), fill: rgb("#fce4d6"),),
    text: (fill: rgb("#000000ff"),)
  )
  let kernel_line_styling = (
    line: (stroke: (paint: rgb("#FF7F0E"), thickness: 1.5pt, dash: "dashed"), fill: rgb("#ccccffcc"),),
    text: ()
  )
  let result_styling = (
    line: (stroke: (paint: rgb("#000000"), thickness: 1pt), fill: rgb("#f5f5f5"),),
    text: (fill: rgb("#000000"),)
  )
  let result_line_styling = (
    line: (stroke: (paint: rgb("#a0a0a0"), thickness: 1pt, dash: "dashed"),),
    text: ()
  )
  cetz.canvas({
    draw_mat(
      apply_transformation(transformation_matrix, base_matrix),
      (
        (
          (0,0), (0,1), (0,2),
          (1,0), (1,1), (1,2),
          (2,0), (2,1), (2,2),
        ),
        highlight_styling
      ),
      default_styling: base_styling
    )
    
    for line in kernel_lines {
      draw_line(apply_transformation(transformation_matrix, line),
        default_styling: kernel_line_styling)
    }

    draw_mat(apply_transformation(transformation_matrix, kernel_matrix),
      default_styling: kernel_styling)

    for line in result_lines {
      draw_line(apply_transformation(transformation_matrix, line),
        default_styling: result_line_styling)
    }

    draw_mat(apply_transformation(transformation_matrix, result_matrix),
      default_styling: result_styling)
  })
}

For this report, I will implement three algorithms. The main one is convolution, the rest are its two parallelized variants.

_Convolution by sliding window_. For this report, we assume stride $s = 1$, a padding offset $p = 1$, and matrix size of 4000-by-4000. Convolution is run for at least 100 iterations. I implemented the sliding window algorithm as detailed in the lab note.

#align(center, example_convolution_graphics())

_Parallelization_. We made a key observation which is that, between slides, the window's input data are never shared, and input data - being a single 3-by-3 square - are never mixed with output data - being a cell; in other words, there's data independence between slides. It is possible to run each slide independently parallel. Synchronization occurs when the output buffer has been filled completely, at which point the buffer will be swapped and the process cycles and continues. When parallelize, we observe that the side-lengths of the matrix is of a constant value of 4000. Since the for-loop relies on the value

```c #define mat_width 4000```

it's possible to apply OpenMP's static scheduling for parallelization.

_Parallelization further - specialization_. Utilized loop-unrolling. We can observe that the kernel size is 3 by 3, it is constant not just within an iteration but within this whole program and its specification. Since the kernel for-loop relies on the value

```c #define kern_size 9```

it's possible to perform OpenMP's loop unrolling.


