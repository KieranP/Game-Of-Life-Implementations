import "cell" as Cell;

const DIRECTIONS = [
  [-1, 1],  [0, 1],  [1, 1], // above
  [-1, 0],           [1, 0], // sides
  [-1, -1], [0, -1], [1, -1] // below
];

fn init(width, height) {
  let world = #{
    tick: 0,
    width: width,
    height: height,
    cells: #{},
  };

  world.populate_cells();
  world.prepopulate_neighbours();

  world
}

fn map.dotick() {
  // First determine the action for all cells
  for key in this.cells.keys() {
    let alive = this.cells[key].alive;
    let alive_neighbours = this.cells.alive_neighbours(key);
    if !alive && alive_neighbours == 3 {
      this.cells[key].next_state = true;
    } else if alive_neighbours < 2 || alive_neighbours > 3 {
      this.cells[key].next_state = false;
    } else {
      this.cells[key].next_state = alive;
    }
  }

  // Then execute the determined action for all cells
  for key in this.cells.keys() {
    this.cells[key].alive = this.cells[key].next_state;
  }

  this.tick += 1;
}

fn map.render() {
  // The following is the fastest
  let rendering = "";
  for y in 0..this.height {
    for x in 0..this.width {
      let cell = this.cell_at(x, y);
      if cell != () {
        rendering += cell.to_char();
      }
    }
    rendering += "\n";
  }
  rendering

  // The following is slower
  // let rendering = [];
  // for y in 0..this.height {
  //   for x in 0..this.width {
  //     let cell = this.cell_at(x, y);
  //     if cell != () {
  //       rendering.push(cell.to_char());
  //     }
  //   }
  //   rendering.push("\n");
  // }
  // rendering.reduce(|string, char| string + char, "")

  // The following is slower
  // let render_size = this.width * this.height + this.height;
  // let rendering = blob(render_size);
  // let idx = 0;
  // for y in 0..this.height {
  //   for x in 0..this.width {
  //     let cell = this.cell_at(x, y);
  //     if cell != () {
  //       rendering[idx] = cell.to_char().to_int();
  //       idx += 1;
  //     }
  //   }
  //   rendering[idx] = '\n'.to_int();
  //   idx += 1;
  // }
  // rendering.as_string()
}

private fn make_key(x, y) {
  // The following is the fastest
  `${x}-${y}`

  // The following is slower
  // x + "-" + y
}

private fn map.cell_at(x, y) {
  let key = make_key(x, y);
  this.cells[key]
}

private fn map.populate_cells() {
  for y in 0..this.height {
    for x in 0..this.width {
      let alive = rand_bool(0.2);
      this.add_cell(x, y, alive);
    }
  }
}

private fn map.add_cell(x, y, alive) {
  let existing = this.cell_at(x, y);
  if existing != () {
    throw `LocationOccupied(${x}-${y})`;
  }

  let cell = Cell::init(x, y, alive);
  let key = make_key(x, y);
  this.cells[key] = cell;
  true
}

private fn map.prepopulate_neighbours() {
  for key in this.cells.keys() {
    let x = this.cells[key].x;
    let y = this.cells[key].y;

    for set in global::DIRECTIONS {
      let nx = x + set[0];
      let ny = y + set[1];
      if nx < 0 || ny < 0 {
        continue; // Out of bounds
      }

      if nx >= this.width || ny >= this.height {
        continue; // Out of bounds
      }

      let neighbour_key = make_key(nx, ny);
      if this.cells.contains(neighbour_key) {
        this.cells[key].neighbours.push(neighbour_key);
      }
    }
  }
}
