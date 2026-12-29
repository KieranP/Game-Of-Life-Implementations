# Koto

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

- Identifiers starting with an underscore cannot be read, so the `_f` helper is
  named `f` (see `f` in play.koto).
- No support for environment variables in the standard library; fallback to a
  Rust host that registers `env` (see src/main.rs).
