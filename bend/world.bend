import Base
import ./cell.bend as Cell

type World is Data:
  World{tick: U32, width: U32, height: U32, cells: Cell.Cells()}

type LocationOccupied is Data:
  LocationOccupied{x: U32, y: U32}

def LocationOccupied.show(error: LocationOccupied) -> String:
  LocationOccupied{x, y} = error
  "LocationOccupied(" ++ U32.show(x) ++ "-" ++ U32.show(y) ++ ")"

# The key and cell pairs that Map.to_list answers
def Entries() -> Data:
  List<&2, Sigma<&2, &2, String, _ => Maybe<&2, Cell.Cell>>>

# U32 addition wraps, so adding this subtracts one
def minus_one() -> U32:
  4294967295

def directions() -> List<(U32 & U32)>:
  [
    (minus_one(), 1),           (0, 1),           (1, 1),          # above
    (minus_one(), 0),                             (1, 0),          # sides
    (minus_one(), minus_one()), (0, minus_one()), (1, minus_one()) # below
  ]

def range(count: U32) -> List<&2, Nat>:
  List.range(U32.to_nat(count))

def make_key(x: U32, y: U32) -> String:
  # The following is the fastest
  U32.show(x) ++ "-" ++ U32.show(y)

  # The following is slower
  # String.join([U32.show(x), U32.show(y)], "-")

  # The following is slower
  # String.concat([U32.show(x), "-", U32.show(y)])

def cell_at(
  cells: Cell.Cells(), x: U32, y: U32
) -> Cell.Cells() & Maybe<&2, Cell.Cell>:
  key = make_key(x, y)
  Map.get(Maybe<&2, Cell.Cell>, None{}, cells, key)

def set_cells(entries: Entries(), cells: Cell.Cells()) -> Cell.Cells():
  match entries:
    case []:
      cells
    case (key, cell) <> rest:
      set_cells(rest, Map.set(&2, Maybe<&2, Cell.Cell>, cells, key, cell))

def set_all(state: Cell.Cells() & Entries()) -> Cell.Cells():
  (cells, entries) = state
  set_cells(entries, cells)

def tick.next_alive(born: Bool, dies: Bool, alive: Bool) -> Bool:
  match born dies:
    case True{} _:
      True{}
    case False{} True{}:
      False{}
    case False{} False{}:
      alive

def tick.next_cell(cell: Cell.Cell, +alive_neighbours: U32) -> Cell.Cell:
  Cell.Cell{x, y, +alive, neighbours} = cell
  born = Bool.not(alive) && U32.is_eq(alive_neighbours, 3)
  dies = (alive_neighbours < 2 : U32) || (alive_neighbours > 3 : U32)
  Cell.Cell{x, y, tick.next_alive(born, dies, alive), neighbours}

def tick.decide(
  key: String, cell: Cell.Cell, decided: Entries(), counted: Cell.Cells() & U32
) -> Cell.Cells() & Entries():
  (cells, alive_neighbours) = counted
  (cells, (key, Some{tick.next_cell(cell, alive_neighbours)}) <> decided)

def tick.decide_all(
  entries: Entries(), state: Cell.Cells() & Entries()
) -> Cell.Cells() & Entries():
  match entries:
    case []:
      state
    case (key, Some{+cell}) <> rest:
      (cells, decided) = state
      tick.decide_all(rest, tick.decide(
        key, cell, decided, Cell.alive_neighbours(cell, cells)))
    case _ <> rest:
      tick.decide_all(rest, state)

def tick(world: World) -> World:
  World{tick, width, height, +cells} = world

  # First determine the action for all cells
  entries = Map.to_list(&2, Maybe<&2, Cell.Cell>, cells)
  decided = tick.decide_all(entries, (cells, []))

  # Then execute the determined action for all cells
  World{(tick + 1 : U32), width, height, set_all(decided)}

def render.append(rendering: String, char: Char) -> String:
  # The following is slower
  # rendering ++ String.from_list([char])

  # The following is the fastest
  SCon{char, rendering}

def render.finish(rendering: String) -> String:
  # The following is slower
  # rendering

  # The following is the fastest
  String.reverse(rendering)

def render.cell(
  rendering: String, found: Cell.Cells() & Maybe<&2, Cell.Cell>
) -> Cell.Cells() & String:
  match found:
    case (cells, Some{cell}):
      (cells, render.append(rendering, Cell.to_char(cell)))
    case (cells, None{}):
      (cells, rendering)

def render.line(
  xs: List<&2, Nat>, +y: U32, rendered: Cell.Cells() & String
) -> Cell.Cells() & String:
  match xs:
    case []:
      (cells, rendering) = rendered
      (cells, render.append(rendering, '\n'))
    case x <> rest:
      (cells, rendering) = rendered
      render.line(rest, y, render.cell(
        rendering, cell_at(cells, U32.from_nat(x), y)))

def render.lines(
  ys: List<&2, Nat>, +width: U32, rendered: Cell.Cells() & String
) -> Cell.Cells() & String:
  match ys:
    case []:
      (cells, rendering) = rendered
      (cells, render.finish(rendering))
    case y <> rest:
      render.lines(rest, width,
        render.line(range(width), U32.from_nat(y), rendered))

def render.rebuild(
  tick: U32, width: U32, height: U32, rendered: Cell.Cells() & String
) -> World & String:
  (cells, rendering) = rendered
  (World{tick, width, height, cells}, rendering)

def render(world: World) -> World & String:
  World{tick, +width, +height, cells} = world
  render.rebuild(tick, width, height,
    render.lines(range(height), width, (cells, "")))

def add_cell.insert(
  +x: U32, +y: U32, alive: Bool, existing: Cell.Cells() & Maybe<&2, Cell.Cell>
) -> Result<&2, &1, LocationOccupied, Cell.Cells() & Bool>:
  match existing:
    case (cells, Some{_}):
      Fail{LocationOccupied{x, y}}
    case (cells, None{}):
      cell = Cell.new(x, y, alive)
      key = make_key(x, y)
      Done{(Map.set(&2, Maybe<&2, Cell.Cell>, cells, key, Some{cell}), True{})}

def add_cell(
  cells: Cell.Cells(), +x: U32, +y: U32, alive: Bool
) -> Result<&2, &1, LocationOccupied, Cell.Cells() & Bool>:
  add_cell.insert(x, y, alive, cell_at(cells, x, y))

def populate_cells.added(
  result: Result<&2, &1, LocationOccupied, Cell.Cells() & Bool>
) -> IO(Cell.Cells()):
  match result:
    case Done{(cells, success)}:
      IO.pure(Cell.Cells(), cells)
    case Fail{error}:
      IO.die(Cell.Cells(), 1, LocationOccupied.show(error))

def populate_cells.line(
  xs: List<&2, Nat>, +y: U32, cells: Cell.Cells()
) -> IO(Cell.Cells()):
  match xs:
    case []:
      IO.pure(Cell.Cells(), cells)
    case x <> rest:
      do IO<Cell.Cells()>:
        random : U32 <- IO.try(U32, IO.random_u32())
        alive : Bool = (U32.to_f32(random) / 4294967296.0 <= 0.2 : F32)
        cells : Cell.Cells() <- populate_cells.added(
          add_cell(cells, U32.from_nat(x), y, alive))
        populate_cells.line(rest, y, cells)

def populate_cells(
  ys: List<&2, Nat>, +width: U32, cells: Cell.Cells()
) -> IO(Cell.Cells()):
  match ys:
    case []:
      IO.pure(Cell.Cells(), cells)
    case y <> rest:
      do IO<Cell.Cells()>:
        cells : Cell.Cells() <- populate_cells.line(
          range(width), U32.from_nat(y), cells)
        populate_cells(rest, width, cells)

def prepopulate_neighbours.keep(
  key: String, neighbours: List<&2, String>, found: Cell.Cells() & Bool
) -> Cell.Cells() & List<&2, String>:
  match found:
    case (cells, True{}):
      (cells, key <> neighbours)
    case (cells, False{}):
      (cells, neighbours)

def prepopulate_neighbours.add(
  in_bounds: Bool, +key: String, state: Cell.Cells() & List<&2, String>
) -> Cell.Cells() & List<&2, String>:
  match in_bounds:
    case False{}:
      state # Out of bounds
    case True{}:
      (cells, neighbours) = state
      prepopulate_neighbours.keep(key, neighbours,
        Map.has(&2, Maybe<&2, Cell.Cell>, cells, key))

def prepopulate_neighbours.find(
  directions: List<(U32 & U32)>, +x: U32, +y: U32, +width: U32, +height: U32,
  state: Cell.Cells() & List<&2, String>
) -> Cell.Cells() & List<&2, String>:
  match directions:
    case []:
      state
    case (rel_x, rel_y) <> rest:
      +nx = (x + rel_x : U32)
      +ny = (y + rel_y : U32)
      in_bounds = (nx < width : U32) && (ny < height : U32)
      key = make_key(nx, ny)
      prepopulate_neighbours.find(rest, x, y, width, height,
        prepopulate_neighbours.add(in_bounds, key, state))

def prepopulate_neighbours.store(
  key: String, cell: Cell.Cell, updated: Entries(),
  state: Cell.Cells() & List<&2, String>
) -> Cell.Cells() & Entries():
  Cell.Cell{x, y, alive, _} = cell
  (cells, neighbours) = state
  (cells, (key, Some{Cell.Cell{x, y, alive, neighbours}}) <> updated)

def prepopulate_neighbours.go(
  entries: Entries(), +width: U32, +height: U32,
  state: Cell.Cells() & Entries()
) -> Cell.Cells() & Entries():
  match entries:
    case []:
      state
    case (key, Some{Cell.Cell{+x, +y, alive, neighbours}}) <> rest:
      (cells, updated) = state
      prepopulate_neighbours.go(rest, width, height,
        prepopulate_neighbours.store(
          key, Cell.Cell{x, y, alive, neighbours}, updated,
          prepopulate_neighbours.find(
            directions(), x, y, width, height, (cells, []))))
    case _ <> rest:
      prepopulate_neighbours.go(rest, width, height, state)

def prepopulate_neighbours(
  +cells: Cell.Cells(), +width: U32, +height: U32
) -> Cell.Cells():
  entries = Map.to_list(&2, Maybe<&2, Cell.Cell>, cells)
  set_all(prepopulate_neighbours.go(entries, width, height, (cells, [])))

def new(+width: U32, +height: U32) -> IO(World):
  empty = Map.new(&2, Maybe<&2, Cell.Cell>)
  do IO<World>:
    cells : Cell.Cells() <- populate_cells(range(height), width, empty)
    return World{0, width, height, prepopulate_neighbours(cells, width, height)}
