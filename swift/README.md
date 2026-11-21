# Swift

## Install

Swift compiles with `swiftc`, included in the Xcode Command Line Tools:

```bash
xcode-select --install
```

## Build

```bash
swiftc -O -whole-module-optimization -o play *.swift
```

## Run

```bash
./play
```
