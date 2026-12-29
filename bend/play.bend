import Base
import ./world.bend as World

def world_width() -> U32:
  150

def world_height() -> U32:
  40

def clear_screen() -> String:
  "\u{001b}[?2026h\u{001b}[H\u{001b}[2J"

def show_screen() -> String:
  "\u{001b}[?2026l"

# Bend has no infinity literal or float max constant
def infinity() -> F32:
  (1.0 / 0.0 : F32)

# Base's IO.now only counts whole milliseconds
def monotonic_time() -> IO(Nat):
  import "./play_ffi.c"

def _f(value: F32) -> String:
  # microseconds -> milliseconds, padded to 3 decimal places
  +microseconds = F32.to_u32(F32.round(value))
  whole = U32.show((microseconds / 1000 : U32))
  fraction = U32.show((1000 + microseconds % 1000 : U32))
  whole ++ "." ++ String.drop(fraction, 1n)

# Arguments are evaluated eagerly, so the action is wrapped in a function
def unless(condition: Bool, action: Unit -> IO(Unit)) -> IO(Unit):
  match condition:
    case True{}:
      IO.pure(Unit, Unit{})
    case False{}:
      action(Unit{})

@unsafe def loop(
  world: World.World, +minimal: Bool,
  total_tick: Nat, lowest_tick: F32, total_render: Nat, lowest_render: F32
) -> IO(Unit):
  do IO<Unit>:
    tick_start : Nat <- monotonic_time()
    world : World.World = World.tick(world)
    tick_finish : Nat <- monotonic_time()
    +tick_time : Nat = Nat.sub(tick_finish, tick_start)
    total_tick : Nat = Nat.add(total_tick, tick_time)
    lowest_tick : F32 = F32.min(lowest_tick, F32.from_nat(tick_time))

    render_start : Nat <- monotonic_time()
    rendered : World.World & String = World.render(world)
    render_finish : Nat <- monotonic_time()
    +render_time : Nat = Nat.sub(render_finish, render_start)
    total_render : Nat = Nat.add(total_render, render_time)
    lowest_render : F32 = F32.min(lowest_render, F32.from_nat(render_time))

    loop.print(rendered, minimal,
      total_tick, lowest_tick, total_render, lowest_render)

@unsafe def loop.print(
  rendered: World.World & String, +minimal: Bool,
  +total_tick: Nat, +lowest_tick: F32,
  +total_render: Nat, +lowest_render: F32
) -> IO(Unit):
  match rendered:
    case (World.World{+tick, width, height, cells}, rendered):
      avg_tick = (F32.from_nat(total_tick) / U32.to_f32(tick) : F32)
      avg_render = (F32.from_nat(total_render) / U32.to_f32(tick) : F32)
      do IO<Unit>:
        unless(minimal, _ => IO.write(clear_screen()))
        IO.print("#" ++ U32.show(tick)
          ++ " - World Tick (L: " ++ _f(lowest_tick) ++ "; A: " ++ _f(avg_tick) ++ ")"
          ++ " - Rendering (L: " ++ _f(lowest_render) ++ "; A: " ++ _f(avg_render) ++ ")")
        unless(minimal, _ => IO.print(rendered ++ show_screen()))
        loop(World.World{tick, width, height, cells}, minimal,
          total_tick, lowest_tick, total_render, lowest_render)

def run.print(rendered: World.World & String) -> IO(Unit):
  (world, rendered) = rendered
  do IO<Unit>:
    IO.print(rendered)
    loop(world, False{}, 0n, infinity(), 0n, infinity())

def run.start(world: World.World, minimal: Bool) -> IO(Unit):
  match minimal:
    case True{}:
      loop(world, True{}, 0n, infinity(), 0n, infinity())
    case False{}:
      run.print(World.render(world))

def is_minimal(value: Result<&1, &1, U32 & String, String>) -> Bool:
  match value:
    case Done{value}:
      String.eq(value, "1")
    case Fail{_}:
      False{}

def run() -> IO(Unit):
  do IO<Unit>:
    world : World.World <- World.new(world_width(), world_height())
    minimal : Result<&1, &1, U32 & String, String> <- IO.get_env("MINIMAL")
    run.start(world, is_minimal(minimal))

def main() -> IO(Unit):
  run()
