local World = require('world')

local WORLD_WIDTH = 150
local WORLD_HEIGHT = 40
local CLEAR_SCREEN = "\x1b[?2026h\x1b[H\x1b[2J"
local SHOW_SCREEN = "\x1b[?2026l"

local Play = {}

-- Locals are private, and must be declared before their first call
local _f

function Play:run()
  local world = World:new(
    WORLD_WIDTH,
    WORLD_HEIGHT
  )

  local minimal = os.getenv("MINIMAL") == "1"

  if not minimal then
    print(world:render())
  end

  local total_tick = 0
  local lowest_tick = math.huge
  local total_render = 0
  local lowest_render = math.huge

  while true do
    local tick_start = os.clock()
    world:dotick()
    local tick_finish = os.clock()
    local tick_time = tick_finish - tick_start
    total_tick = total_tick + tick_time
    lowest_tick = math.min(lowest_tick, tick_time)
    local avg_tick = total_tick / world.tick

    local render_start = os.clock()
    local rendered = world:render()
    local render_finish = os.clock()
    local render_time = render_finish - render_start
    total_render = total_render + render_time
    lowest_render = math.min(lowest_render, render_time)
    local avg_render = total_render / world.tick

    if not minimal then
      io.write(CLEAR_SCREEN)
    end

    print(
      string.format(
        "#%d - World Tick (L: %.3f; A: %.3f) - Rendering (L: %.3f; A: %.3f)",
        world.tick,
        _f(lowest_tick),
        _f(avg_tick),
        _f(lowest_render),
        _f(avg_render)
      )
    )

    if not minimal then
      print(rendered .. SHOW_SCREEN)
    end
  end
end

function _f(value)
  -- seconds -> milliseconds
  return value * 1000
end

Play:run()
