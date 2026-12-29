module Timestamp = Runtime_events.Timestamp;

class play = {
  val worldWidth: int = 150;
  val worldHeight: int = 40;
  val clearScreen = "\x1b[?2026h\x1b[H\x1b[2J";
  val showScreen = "\x1b[?2026l";

  pub run: unit = {
    let world = (new World.world)(~width=worldWidth, ~height=worldHeight);

    let minimal = Sys.getenv_opt("MINIMAL") == Some("1");

    if (!minimal) {
      print_endline(world#render);
    };

    let totalTick = ref(0.0);
    let lowestTick = ref(Float.infinity);
    let totalRender = ref(0.0);
    let lowestRender = ref(Float.infinity);

    while (true) {
      let tickStart = Timestamp.(to_int64(get_current()));
      world#doTick;
      let tickFinish = Timestamp.(to_int64(get_current()));
      let tickTime = Int64.to_float(Int64.sub(tickFinish, tickStart));
      totalTick := totalTick^ +. tickTime;
      lowestTick := Float.min(lowestTick^, tickTime);
      let avgTick = totalTick^ /. float_of_int(world#tick);

      let renderStart = Timestamp.(to_int64(get_current()));
      let rendered = world#render;
      let renderFinish = Timestamp.(to_int64(get_current()));
      let renderTime = Int64.to_float(Int64.sub(renderFinish, renderStart));
      totalRender := totalRender^ +. renderTime;
      lowestRender := Float.min(lowestRender^, renderTime);
      let avgRender = totalRender^ /. float_of_int(world#tick);

      if (!minimal) {
        print_string(clearScreen);
      };

      print_endline(
        Printf.sprintf(
          "#%d - World Tick (L: %.3f; A: %.3f) - Rendering (L: %.3f; A: %.3f)",
          world#tick,
          this#_f(lowestTick^),
          this#_f(avgTick),
          this#_f(lowestRender^),
          this#_f(avgRender),
        ),
      );

      if (!minimal) {
        print_endline(rendered ++ showScreen);
      };
    };
  };

  pri _f = value => {
    // nanoseconds -> milliseconds
    value /. 1_000_000.0;
  };
};

let p = new play;
p#run;
