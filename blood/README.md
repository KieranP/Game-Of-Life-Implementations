# Blood

## Install

```bash
curl -fsSL https://blood-lang.org/install.sh | sh
export PATH="$HOME/.blood/bin:$PATH"
```

## Build

```bash
blood build -o play
```

## Run

```bash
./play
```

## Notes

- No support for shared references (`Shared`) as `Map` values; fallback to
  storing coordinate keys ("x-y") in `cell.neighbours` and refetching cells from
  `world.cells` — a significant performance penalty (see
  `Cell.alive_neighbours`).
- No support for printf-style formatting (see `Play._f`).
