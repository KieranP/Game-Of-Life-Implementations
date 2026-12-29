import "world" as World;

const WORLD_WIDTH = 150;
const WORLD_HEIGHT = 40;
const CLEAR_SCREEN = "\x1b[?2026h\x1b[H\x1b[2J";
const SHOW_SCREEN = "\x1b[?2026l";

fn run() {
  let world = World::init(
    global::WORLD_WIDTH,
    global::WORLD_HEIGHT
  );

  let minimal = env("MINIMAL") == "1";

  if !minimal {
    print(world.render());
  }

  let total_tick = 0.0;
  let lowest_tick = 1.0 / 0.0;
  let total_render = 0.0;
  let lowest_render = 1.0 / 0.0;

  loop {
    let tick_start = timestamp();
    world.dotick();
    let tick_finish = timestamp();
    let tick_time = tick_finish - tick_start;
    total_tick += tick_time;
    lowest_tick = min(lowest_tick, tick_time);
    let avg_tick = total_tick / world.tick;

    let render_start = timestamp();
    let rendered = world.render();
    let render_finish = timestamp();
    let render_time = render_finish - render_start;
    total_render += render_time;
    lowest_render = min(lowest_render, render_time);
    let avg_render = total_render / world.tick;

    let stats = `#${world.tick}`
      + ` - World Tick (L: ${_f(lowest_tick)}; A: ${_f(avg_tick)})`
      + ` - Rendering (L: ${_f(lowest_render)}; A: ${_f(avg_render)})`;

    if !minimal {
      stats = global::CLEAR_SCREEN + stats;
    }

    print(stats);

    if !minimal {
      print(rendered + global::SHOW_SCREEN);
    }
  }
}

private fn _f(value) {
  // seconds -> milliseconds
  let rounded = round(value * 1_000_000.0) / 1_000.0;
  let parts = rounded.to_string().split(".");
  let fraction = parts[1];
  fraction.pad(3, '0');
  `${parts[0]}.${fraction}`
}

run();
