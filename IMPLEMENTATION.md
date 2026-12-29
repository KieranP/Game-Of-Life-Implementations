# Implementation

The following is a rough outline of how all implementations are written.

Language constraints may force specific implementations to vary from what is
below.

For example, if a language does not support UInt32, then it may use Int32
instead.

Or if a language does not natively support classes, structs may be used.

But for the most part, each implementation will be similar to the following.

Identifier names below are canonical spellings; each implementation adapts their
casing to its language's dominant convention (e.g. `alive_neighbours` becomes
`aliveNeighbours` in camelCase languages, `alive-neighbours` in Clojure/Lisp).
The `_f` helper keeps its name everywhere (`f` in Fortran, Gleam, Koto, Nim, R,
and V, where leading underscores are illegal).

## Variants

`make_key`, `render` and `alive_neighbours` each keep several approaches, with
all but the fastest commented out. A comment above each one labels it:
`The following is the fastest` on the live variant and
`The following is slower` on each commented-out one.

## File Structure

- play.ext
- world.ext
- cell.ext

### play.ext

```
class Play {
  private const WORLD_WIDTH: UInt32
  private const WORLD_HEIGHT: UInt32

  // ANSI escape sequences, extracted from the render loop for readability.
  private const CLEAR_SCREEN: String // begin synchronized update, cursor home, clear screen
  private const SHOW_SCREEN: String  // end synchronized update

  public static run(): void

  private static _f(value: Float64): Float64 // Or Double
}
```

#### run

Minimal mode is on only when the `MINIMAL` environment variable is exactly
`"1"`. It skips the initial render, `CLEAR_SCREEN` and the frame, so each tick
prints just the stats line. Otherwise the initial render is followed by a blank
line, and each frame ends with `SHOW_SCREEN` and a newline. Nothing flushes
stdout explicitly.

```
world = World.new(WORLD_WIDTH, WORLD_HEIGHT)
minimal = env("MINIMAL") == "1"

if !minimal
  print(world.render() + "\n")

loop
  // time world.tick() and world.render(), tracking lowest and total of each

  if !minimal
    print(CLEAR_SCREEN)

  print(stats_line + "\n")

  if !minimal
    print(rendered + SHOW_SCREEN + "\n")
```

The stats line is
`#%d - World Tick (L: %.3f; A: %.3f) - Rendering (L: %.3f; A: %.3f)`, filled
with `world.tick`, then the lowest (L) and average (A) tick times, then the
lowest and average render times, each converted to milliseconds by `_f`.

### world.ext

```
class World {
  public readonly tick: UInt32

  private var width: UInt32
  private var height: UInt32
  private var cells: Map[String, Cell]
  private const DIRECTIONS: Array[Array[Int32, Int32]]

  public initialize(width: UInt32, height: UInt32): void

  public tick(): void // Or `dotick()` if `tick` clashes with variable name
  public render(): string

  private make_key(x: UInt32, y: UInt32): string
  private cell_at(x: UInt32, y: UInt32): Cell
  private populate_cells(): void
  private add_cell(x: UInt32, y: UInt32, alive: Bool = false): bool
  private prepopulate_neighbours(): void

  private class LocationOccupied inherits Exception
}
```

`tick`, and `x` and `y` on Cell, are read-only outside their class only where
the field's own declaration can say so, such as Kotlin's `private set`, Swift's
`private(set)` or Ruby's `attr_reader`. Where that would take a separate getter
method, the field stays writable.

#### make_key

The `make_key` function should demonstrate several different ways of making the
desired output. Comment out all but the fastest. Different approaches include:

1. String Interpolation

```
"${x}-${y}"
```

2. String Concatenation

```
x + "-" + y
```

3. Array & Join

```
[x, y].join("-")
```

4. Other

Some languages might support other approaches, such as writing to a stack
buffer.

#### render

The `render` function should demonstrate several different ways of making the
desired output. Comment out all but the fastest. Different approaches include:

1. String Concatenation

```
rendering = ""
rendering << cell.to_char()
rendering
```

2. Append Strings to Array and Join

```
rendering = []
rendering << cell.to_char()
rendering.join
```

3. String Builder (if the language has a built-in one)

```
render_size = width * height + height
rendering = StringBuilder.new(render_size)
rendering << cell.to_char()
rendering.to_s
```

4. Simulate String Builder (Preallocate U8 Array, Insert by Index)

```
render_size = width * height + height
rendering = Array.new(render_size)
idx = 0
rendering[idx] = cell.to_char()
String(rendering)
```

#### prepopulate_neighbours

For each cell, store its in-bounds neighbours so they aren't recomputed every
tick.

Normally `cell.neighbours` holds references to the neighbouring `Cell`s.
Languages without pointers/shared references (immutable data) store the
neighbours' coordinate keys (`"x-y"`) instead, refetched from `world.cells` when
counting.

#### add_cell

Raise `LocationOccupied`, with the message `LocationOccupied(x-y)` (for example
`LocationOccupied(3-7)`), if `cell_at(x, y)` finds a cell, then create the cell,
then make the key just before inserting it into `cells`.

```
existing = cell_at(x, y)
if existing
  raise LocationOccupied(x, y)

cell = Cell.new(x, y, alive)
key = make_key(x, y)
cells[key] = cell
true
```

### cell.ext

```
class Cell {
  public readonly x: UInt32
  public readonly y: UInt32
  public var alive: Bool
  public var next_state: Bool | Nil
  public var neighbours: Array[Cell]

  initialize(x: UInt32, y: UInt32, alive: Bool = false): void

  public to_char(): Char // Or String
  public alive_neighbours(): UInt32
}
```

The `alive_neighbours` function should demonstrate several different ways of
calculating the desired output. Comment out all but the fastest. Different
approaches include:

1. Lambda/Anonymous Function

```
neighbours.count(&:alive)
```

2. Loop over neighbour array and increment counter

```
alive_neighbours = 0
for (neighbour in neighbours) {
  if (neighbour.alive) {
    alive_neighbours += 1
  }
}
alive_neighbours
```

3. Traditional for loop with index access

```
alive_neighbours = 0
count = neighbours.length
for (i = 0; i < count; i++) {
  neighbour = neighbours[i]
  if (neighbour.alive) {
    alive_neighbours += 1
  }
}
alive_neighbours
```
