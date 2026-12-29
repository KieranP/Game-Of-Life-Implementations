fn init(x, y, alive) {
  #{
    x: x,
    y: y,
    alive: alive,
    next_state: (),
    neighbours: [],
  }
}

fn map.to_char() {
  if this.alive { 'o' } else { ' ' }
}

// Only a method's receiver is passed by reference, so `this` is `world.cells`
fn map.alive_neighbours(key) {
  // The following is the fastest
  let alive_neighbours = 0;
  for neighbour_key in this[key].neighbours {
    if this[neighbour_key].alive {
      alive_neighbours += 1;
    }
  }
  alive_neighbours

  // The following is slower
  // let alive_neighbours = 0;
  // let neighbours = this[key].neighbours;
  // let count = neighbours.len();
  // for i in 0..count {
  //   let neighbour_key = neighbours[i];
  //   if this[neighbour_key].alive {
  //     alive_neighbours += 1;
  //   }
  // }
  // alive_neighbours
}
