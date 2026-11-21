struct Cell {
pub:
  x u32
  y u32
pub mut:
  alive bool
  next_state ?bool
  neighbours []&Cell
}

pub fn (c Cell) to_char() string {
  return if c.alive { 'o' } else { ' ' }
}

pub fn (c Cell) alive_neighbours() u32 {
  // The following is the fastest
  return u32(c.neighbours.count(it.alive))

  // The following is slower
  // mut alive_neighbours := u32(0)
  // for _, neighbour in c.neighbours {
  //   if neighbour.alive {
  //     alive_neighbours++
  //   }
  // }
  // return alive_neighbours

  // The following is slower
  // mut alive_neighbours := u32(0)
  // count := c.neighbours.len
  // for i in 0..count {
  //   neighbour := c.neighbours[i]
  //   if neighbour.alive {
  //     alive_neighbours++
  //   }
  // }
  // return alive_neighbours
}
