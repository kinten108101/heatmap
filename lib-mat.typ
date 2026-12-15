// #lorem(50)
#import "@preview/cetz:0.5.2"


// ===================== Mathematical (Coordinates) Matrix Stuff ========================== 
#let _mat_mul(coords_matP, coords_matX) = {
  let hp = coords_matP.len()
  let wp = if hp != 0 {coords_matP.at(0).len()} else {0}
  let hx = coords_matX.len()
  let wx = if hx != 0 {coords_matX.at(0).len()} else {0}
  assert(wp == hx, message:"Mismatching matrix sizes for matrix multiplication")
  let res_mat = array.range(hp).map(_ => array.range(wx))
  for j in range(hp) {
    for i in range(wx) {
      let sum = 0
      for k in range(wp) {
        sum += coords_matX.at(k).at(i) * coords_matP.at(j).at(k)
      }
      res_mat.at(j).at(i) = sum
    }
  }
  res_mat
}
#let mat_mul(..coords_mat) = {
  let curr = coords_mat.at(coords_mat.pos().len()-1)
  for i in range(2,coords_mat.pos().len()+1) {
    curr = _mat_mul(coords_mat.at(coords_mat.pos().len()-i),curr)
  }
  curr
}
// // not useful
// #let coords_matrix_transpose(coords_mat) = {
//   let h = coords_mat.len()
//   let w = if h != 0 {coords_mat.at(0).len()} else {0}
//   let res_mat = array.range(w).map(_ => array.range(h))
//   for j in range(h){
//     for i in range(w){
//       res_mat.at(i).at(j)=coords_mat.at(j).at(i)
//     }
//   }
//   res_mat
// }
// // not useful
// #let transform_z_projection(dx,dy,dz) = (
//   (1,0,-dx/dz,0,),
//   (0,1,-dy/dz,0,),
//   (0,0,     0,0,),
//   (0,0,     0,0,),
// )
#let transform_translate(tx,ty,tz) = (
  (1,0,0,tx,),
  (0,1,0,ty,),
  (0,0,1,tz,),
  (0,0,0, 1,),
)
#let transform_rot_x(angle) = (
  (1,              0,               0,0,),
  (0,calc.cos(angle),-calc.sin(angle),0,),
  (0,calc.sin(angle), calc.cos(angle),0,),
  (0,              0,               0,1,),
)
#let transform_rot_y(angle) = (
  ( calc.cos(angle),                0,calc.sin(angle),0,),
  (               0,                1,              0,0,),
  (-calc.sin(angle),                0,calc.cos(angle),0,),
  (               0,                0,              0,1,),
)
#let transform_rot_z(angle) = (
  (calc.cos(angle),-calc.sin(angle),0,0,),
  (calc.sin(angle), calc.cos(angle),0,0,),
  (              0,               0,1,0,),
  (              0,               0,0,1,),
)
#let transform_scale(sx,sy,sz) = (
  (sx, 0, 0,0,),
  ( 0,sy, 0,0,),
  ( 0, 0,sz,0,),
  ( 0, 0, 0,1,),
)
// ================== Applications of Coords Matrix Stuff ===================
// res_mat = (w,h,element_list,[content])
// element_list =( (coords_count, ..coords, ..element_properties ) )
#let make_mat(mat, z:0) = {
  let h = mat.len()
  let w = if h != 0 {mat.at(0).len()} else {0}
  let res_mat = ((w,h),())
  for j in range(h){
    for i in range(w){
      let quad = (4 ,
        ((i+0.0,), (0.0-j,),(z+0.0,),(1.0,),),
        ((i+1.0,), (0.0-j,),(z+0.0,),(1.0,),),
        ((i+1.0,),(-1.0-j,),(z+0.0,),(1.0,),),
        ((i+0.0,),(-1.0-j,),(z+0.0,),(1.0,),),
      )
      let content = (1 ,
        ((i+0.5,),(-0.5-j,),(z+0.0,),(1.0,),),
        mat.at(j).at(i),
      )
      res_mat.at(1).push(quad) 
      res_mat.at(1).push(content) 
    }
  }
  res_mat
}
// coords = ( (x0,y0,z0),(x1,y1,z1),...)
#let make_line(..coords,content:none) = {
  let res_line = ( "line"
  , ((coords.pos().len(),..(coords.pos().map(e => ((e.at(0),),(- e.at(1),),(e.at(2),),(1,),)))),)
  )
  if content != none {
    let content_position = (0,0,0)
    for (x,y,z) in coords.pos() {
      content_position.at(0) += x
      content_position.at(1) -= y
      content_position.at(2) += z
    }
    res_line.at(1).push(
      ( 1 
      , ( (content_position.at(0)/coords.len(),)
        , (content_position.at(1)/coords.len(),)
        , (content_position.at(2)/coords.len(),)
        , (1,)
        )
      , content))
  } else {
    res_line.at(1).push(none)
  }
  res_line
}

#let apply_transformation(coords_mat, mat) = {
  for e in range(mat.at(1).len()) {
    if mat.at(1).at(e) != none {
      let c = mat.at(1).at(e).at(0)
      for i in range(1,c+1) {
        mat.at(1).at(e).at(i) = mat_mul(coords_mat, mat.at(1).at(e).at(i))
      }
    }
  }
  mat
}
// =================== (Display) Matrix Stuff ====================
#let _get_xy(e_coords) = (
  e_coords.at(0).at(0),
  e_coords.at(1).at(0),
)
#let _draw_element(element,styling) = {
  import cetz.draw: *
  if element.at(0) == 1 { // content
    content(
      _get_xy(element.at(1)),
      text([#element.at(2)],
      ..styling.text),
    )
  } 
  else if element.at(0) == 4 { // grid cell
    line(
      _get_xy(element.at(1)),
      _get_xy(element.at(2)),
      _get_xy(element.at(3)),
      _get_xy(element.at(4)),
      close:true,
      ..styling.line
    )
  } 
  else{ // line
    line(
      ..(element.slice(1).map(e => _get_xy(e))),
      ..styling.line
    )
  } 
  // else { assert(false,message: "Unknown element length")}
}
#let draw_mat(
  mat, 
  default_styling:(
    line: (
      stroke: (paint: rgb("#696969"), thickness: 1pt),
      fill: rgb("#cccccccc"),
    ),
    text: (
      fill: rgb("#696969"),
    )
  ),
  ..highlights) = {
  let hl_list = ()
  let _to_array_index(cell) = 2 * (mat.at(0).at(0) * cell.at(1) + cell.at(0))
  for hl in highlights.pos() {
    for cell in hl.at(0) {
      hl_list.push(_to_array_index(cell))
    }
  }
  for e in range(mat.at(1).len()) {
    if e not in hl_list{
      let element = mat.at(1).at(e)
      if element != none { _draw_element(element,default_styling) }
    }
  }
  for hl in range(highlights.pos().len()) {
    for e in highlights.at(hl).at(0) {
      let element = mat.at(1).at(_to_array_index(e))
      _draw_element(element,highlights.at(hl).at(1))
      let element = mat.at(1).at(_to_array_index(e)+1)
      if element != none { _draw_element(element,highlights.at(hl).at(1)) }
    }
  }
}
#let draw_line(
  line,
  default_styling:(
    line: (
      stroke: (paint: rgb("#696969"), thickness: 1pt),
    ),
    text: (
      rgb("#696969"),
    )
  )
) = {
  for e in range(line.at(1).len()) {
    let element = line.at(1).at(e)
    if element != none { _draw_element(element,default_styling) }
  }
}
// ================ Example
//
