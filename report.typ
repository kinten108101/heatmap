#import "@preview/lilaq:0.6.0" as lq
#import "bk.typ/template.typ": *
#import "lab1-eval.typ"
#show: doc.with(
  department: [Computer Science Department],
  course: [Distributed Systems]
)
#let lab_1(x) = [Parallel Computing Lab 1:\ #(x.body)]
#cover(
  lab_1[= Processing a large heat matrix],
  instructor: [La Quoc Nhat Huan],
  version: "v1.0",
  department: [Department of Computer Science],
  date: datetime.today()
)
== Introduction
Heat distribution is an analysis of 

Our goals are:
 - Implement a sequential convolution algorithm that runs correctly for at least 100 iterations.
 - Implement parallizations of the sequential convolution algorithm
 - Evaluate to show that the parallized versions are more performant than the sequential version
== Sequential algorithm
We assume stride $s = 1$ and a padding offset $p = 1$
== Parallelization
== Specialization
Utilized loop-unrolling
== Implementation
== Evaluation
For empirical proofs that the algorithm works, we render the stages of the heat matrix into frames, as can be seen in XXX.
#lab1-eval.table0()
== Conclusion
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
#for i in array.range(0, 6) {
  colormesh("out_heat_matrix", i)
} 
