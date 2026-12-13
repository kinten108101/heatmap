#import "bk.typ/template.typ" as bk
#import "lab-meth.typ" as meth
#import "lab-impl.typ" as impl
#import "lab-results.typ" as results
#import "lab-eval.typ" as eval_
#show: bk.doc.with(
  department: [Department of Computer Science and Engineering],
  course: [Parallel Computing]
)
#let lab_1(x) = [Parallel Computing Lab 1:\ #(x.body)]
#set page(columns: 1, margin: (x: 5cm, y: 4cm))
#bk.cover(
  lab_1[= Processing a large heat matrix],
  instructor: [La Quốc Nhựt Huân],
  version: "v1.0",
  author: [Lê Nguyễn Gia Bảo],
  department: [Department of Computer Science and Engineering]
)

#set heading(numbering: "I.1.")
#v(1cm)

= Introduction
// Heat distribution is an analysis of 

Our goals are:
 - Implement a sequential convolution algorithm that runs correctly for at least 100 iterations.
 - Implement parallizations of the sequential convolution algorithm
 - Evaluate to show that the parallized versions are more performant than the sequential version

#include meth
#include impl
#include results
#include eval_

= Discussion

I used to adopt lazy loading of data, which was different from @whole-processing. However, not only was the algorithm complex, but the piecemeal nature would obstruct static scheduling on whole matix. This can be future work.

// There are some unresolved phenomena. For example, does performing IO (i.e. saving results to files) affect OpenMP's parallelism? Apparently, marshal-then-write the matrix negatively impacts parallelism, compared to writing to $"ofstream"$ eagerly

// Typst has allowed us to integrate 

#bibliography("works.yml")
