# Reason

## Install

```bash
brew install ocaml opam
opam init --compiler=ocaml-system
opam install reason
```

## Build

```bash
opam exec -- ocamlopt -pp "refmt --print=binary" -I +runtime_events runtime_events.cmxa -o play -impl cell.re -intf world.rei -impl world.re -impl play.re
```

## Run

```bash
./play
```

## Notes

- No support for unsigned integers; fallback to `int` (see `cell#x`/`y`).
