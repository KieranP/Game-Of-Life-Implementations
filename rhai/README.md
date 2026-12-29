# Rhai

## Install

```bash
brew install rust
```

## Build

```bash
cargo build --release
```

## Run

```bash
./target/release/play
```

## Notes

- `new` is a reserved word, so constructors are named `init` (see `World::init`,
  `Cell::init`).
- No support for environment variables or random numbers in the standard
  library; fallback to a Rust host that registers `env` and the `rhai-rand`
  package (see src/main.rs).
- No support for pointers/shared references (values are copied); fallback to
  storing coordinate keys ("x-y") in `cell.neighbours` and refetching cells from
  `world.cells` — a significant performance penalty (see `alive_neighbours`).
- Only a method's receiver is passed by reference, so `alive_neighbours` is
  called on `world.cells` rather than on a cell (see cell.rhai).
- No support for custom exception classes; emulated with a thrown string (see
  `add_cell` in world.rhai).
- No support for unsigned integers; fallback to `i64` (see `cell.x`/`y`).
- No support for printf-style formatting (see `_f` in play.rhai).
- No support for printing without a newline, so `CLEAR_SCREEN` is prepended to
  the stats line (see `run` in play.rhai).
- No infinity literal or float max constant in the standard library; fallback to
  `1.0 / 0.0` (see `run` in play.rhai).
