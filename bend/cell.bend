import Base

type Cell is Data:
  Cell{x: U32, y: U32, alive: Bool, neighbours: List<&2, String>}

# Map.get takes a default instead of returning a Maybe, so the map holds Maybes
def Cells() -> Data:
  Map<&2, Maybe<&2, Cell>>

def new(x: U32, y: U32, alive: Bool) -> Cell:
  Cell{x, y, alive, []}

def to_char(cell: Cell) -> Char:
  match cell:
    case Cell{x, y, True{}, neighbours}:
      'o'
    case Cell{x, y, False{}, neighbours}:
      ' '

def alive_neighbours.count(
  found: Cells() & Maybe<&2, Cell>, alive_neighbours: U32
) -> Cells() & U32:
  match found:
    case (cells, Some{Cell{x, y, True{}, neighbours}}):
      (cells, (alive_neighbours + 1 : U32))
    case (cells, neighbour):
      (cells, alive_neighbours)

def alive_neighbours.step(counted: Cells() & U32, key: String) -> Cells() & U32:
  (cells, alive_neighbours) = counted
  alive_neighbours.count(
    Map.get(Maybe<&2, Cell>, None{}, cells, key), alive_neighbours)

def alive_neighbours(cell: Cell, cells: Cells()) -> Cells() & U32:
  Cell{x, y, alive, neighbours} = cell

  # The following is slower
  # List.foldl(~&2, ~String, ~(Cells() & U32), ~alive_neighbours.step,
  #   neighbours, (cells, 0))

  # The following is the fastest
  List.foldr(~&2, ~String, ~(Cells() & U32),
    ~(key => counted => alive_neighbours.step(counted, key)),
    neighbours, (cells, 0))
