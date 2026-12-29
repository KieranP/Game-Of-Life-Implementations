# Gluon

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

- No support for monotonic time in the standard library; fallback to a Rust host
  that provides a `clock` module (see src/main.rs).
- No built-in HashMap; fallback to `std.map`, an unbalanced binary tree (see
  `World.cells`).
- No support for continuous loops; fallback to recursive function calls (see
  `run` in play.glu).
- No support for custom exception classes; emulated with `io.throw` (see
  `add_cell` in world.glu).
- No support for unsigned integers; fallback to `Int` (see `Cell.x`/`y`).
- No support for printf-style formatting (see `_f` in play.glu).
