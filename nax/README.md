# Nax

## Install

```bash
mkdir -p "$HOME/.nax"
curl -fsSL https://github.com/naxlang/nax/releases/download/weekly.2026.52/nax-weekly.2026.52-darwin-arm64.tar.gz | tar -xz --strip-components 1 -C "$HOME/.nax"
export PATH="$HOME/.nax/bin:$PATH"
```

## Build

```bash
nax build -o play play.n
```

## Run

```bash
./play
```

## Notes

- No support for native exceptions; emulated with `errable` values (see
  `world_t.add_cell`).
- No infinity literal or float max constant in the standard library; fallback to
  `1.0 / 0.0` (see `play_t.run`).
