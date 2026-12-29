# Bend

## Install

```bash
curl -fsSL https://bend-lang.com/install.sh | sh
export PATH="$HOME/.bend/bin:$PATH"
```

## Build

```bash
bend play.bend -o play
```

## Run

```bash
./play
```

## Notes

- No support for pointers/shared references (data is immutable); fallback to
  storing coordinate keys ("x-y") in `cell.neighbours` and refetching cells from
  `world.cells` — a significant performance penalty (see
  `Cell.alive_neighbours`).
- Values are single-use by default, so lookups also return the map (see
  `World.cell_at`).
- No support for continuous loops; fallback to recursive function calls (see
  `loop` in play.bend).
- No support for `if`; fallback to `match` in helper functions (see
  `World.tick.next_alive`).
- No support for native exceptions; emulated with `Result` and `IO.die` (see
  `World.populate_cells`).
- No support for signed integers; fallback to wrapping `U32` addition (see
  `World.minus_one`).
- No support for 64-bit floats; fallback to `F32` (see `_f` in play.bend).
- No support for printf-style formatting (see `_f` in play.bend).
- No infinity literal or float max constant in the standard library; fallback to
  `1.0 / 0.0` (see `infinity` in play.bend).
- No support for sub-millisecond time in the standard library; fallback to C FFI
  (see play_ffi.c).
