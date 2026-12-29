# Rune

## Install

```bash
brew install rune
```

## Build

(no build step required)

## Run

```bash
rune run play.rn
```

## Notes

- No support for native exceptions; emulated with `panic` (see
  `World::add_cell`).
- No support for environment variables in the standard library; fallback to
  running `printenv` (see `Play::env`).
