use "collections"
use "random"
use "time"

use @fprintf[I32](stream: Pointer[U8] tag, fmt: Pointer[U8] tag, ...)
use @pony_os_stderr[Pointer[U8]]()
use @exit[None](status: I32)

class val _LocationOccupied
  let x: U32
  let y: U32

  new val create(x': U32, y': U32) =>
    x = x'
    y = y'

  fun string(): String =>
    "LocationOccupied(" + x.string() + "-" + y.string() + ")"

class World
  var tick: U32 = 0

  let _width: U32
  let _height: U32
  let _cells: Map[String, Cell ref] = _cells.create()

  let _directions: Array[(ISize, ISize)] = [
    (-1, 1);  (0, 1);  (1, 1)  // above
    (-1, 0);           (1, 0)  // sides
    (-1, -1); (0, -1); (1, -1) // below
  ]

  new create(width: U32, height: U32) =>
    _width = width
    _height = height

    _populate_cells()
    _prepopulate_neighbours()

  fun ref dotick() =>
    // First determine the action for all cells
    for cell in _cells.values() do
      let alive_neighbours = cell.alive_neighbours()
      if (not cell.alive) and (alive_neighbours == 3) then
        cell.next_state = true
      elseif (alive_neighbours < 2) or (alive_neighbours > 3) then
        cell.next_state = false
      else
        cell.next_state = cell.alive
      end
    end

    // Then execute the determined action for all cells
    for cell in _cells.values() do
      cell.alive = try cell.next_state as Bool else false end
    end

    tick = tick + 1

  fun ref render(): String ref =>
    // The following is slower
    // var rendering = String
    // for y in Range[U32].till(0, _height) do
    //   for x in Range[U32].till(0, _width) do
    //     try
    //       let cell = _cell_at(x, y)?
    //       rendering = rendering + cell.to_char()
    //     end
    //   end
    //   rendering = rendering + "\n"
    // end
    // rendering

    // The following is the fastest
    let rendering = String(((_width * _height) + _height).usize())
    for y in Range[U32].till(0, _height) do
      for x in Range[U32].till(0, _width) do
        try
          let cell = _cell_at(x, y)?
          rendering.append(cell.to_char())
        end
      end
      rendering.append("\n")
    end
    rendering

    // The following is slower
    // let rendering: Array[String] = []
    // for y in Range[U32].till(0, _height) do
    //   for x in Range[U32].till(0, _width) do
    //     try
    //       let cell = _cell_at(x, y)?
    //       rendering.push(cell.to_char())
    //     end
    //   end
    //   rendering.push("\n")
    // end
    // String.join(rendering.values())

  fun ref _make_key(x: U32, y: U32): String =>
    // The following is the fastest
    x.string() + "-" + y.string()

    // The following is slower
    // "-".join([x; y].values())

  fun ref _cell_at(x: U32, y: U32): Cell ref ? =>
    let key = _make_key(x, y)
    _cells(consume key)?

  fun ref _populate_cells() =>
    let rand = Rand(Time.nanos())
    for y in Range[U32].till(0, _height) do
      for x in Range[U32].till(0, _width) do
        let alive = rand.real() <= 0.2
        _add_cell(x, y, alive)
      end
    end

  fun ref _add_cell(
    x: U32,
    y: U32,
    alive: Bool = false
  ): Bool =>
    try
      let existing = _cell_at(x, y)?
      let occupied = _LocationOccupied(x, y)
      @fprintf(@pony_os_stderr(), "%s\n".cstring(), occupied.string().cstring())
      @exit(1)
    end

    let cell = Cell(x, y, alive)
    let key = _make_key(x, y)
    _cells.insert(consume key, cell)
    true

  fun ref _prepopulate_neighbours() =>
    for cell in _cells.values() do
      let x = cell.x.isize()
      let y = cell.y.isize()

      for set in _directions.values() do
        try
          (let rel_x, let rel_y) = set
          let nx = (x + rel_x)
          let ny = (y + rel_y)
          if (nx < 0) or (ny < 0) then
            continue // Out of bounds
          end

          let ux = nx.u32()
          let uy = ny.u32()
          if (ux >= _width) or (uy >= _height) then
            continue // Out of bounds
          end

          let neighbour = _cell_at(ux, uy)?
          cell.neighbours.push(neighbour)
        end
      end
    end
