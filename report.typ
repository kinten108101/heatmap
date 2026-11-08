#import "bk.typ/template.typ": *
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
== Foundation
== Methodology
== Implementation
== Evaluation
