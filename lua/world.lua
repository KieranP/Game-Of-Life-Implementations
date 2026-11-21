local Cell = require('cell')

local DIRECTIONS = {
  {-1, 1},  {0, 1},  {1, 1}, -- above
  {-1, 0},           {1, 0}, -- sides
  {-1, -1}, {0, -1}, {1, -1} -- below
}

local World = {}
World.__index = World

-- Locals are private, and must be declared before their first call
local make_key
local cell_at
local populate_cells
local add_cell
local prepopulate_neighbours

function World:new(width, height)
  local world = setmetatable({
    tick = 0,
    width = width,
    height = height,
    cells = {},
  }, self)

  populate_cells(world)
  prepopulate_neighbours(world)

  return world
end

function World:dotick()
  -- First determine the action for all cells
  for _,cell in pairs(self.cells) do
    local alive_neighbours = cell:alive_neighbours()
    if not cell.alive and alive_neighbours == 3 then
      cell.next_state = true
    elseif alive_neighbours < 2 or alive_neighbours > 3 then
      cell.next_state = false
    else
      cell.next_state = cell.alive
    end
  end

  -- Then execute the determined action for all cells
  for _,cell in pairs(self.cells) do
    cell.alive = cell.next_state
  end

  self.tick = self.tick + 1
end

function World:render()
  -- The following is slower
  -- local rendering = ""
  -- for y = 0, self.height-1 do
  --   for x = 0, self.width-1 do
  --     local cell = cell_at(self, x, y)
  --     if cell then
  --       rendering = rendering..cell:to_char()
  --     end
  --   end
  --   rendering = rendering.."\n"
  -- end
  -- return rendering

  -- The following is slower
  -- local rendering = {}
  -- for y = 0, self.height-1 do
  --   for x = 0, self.width-1 do
  --     local cell = cell_at(self, x, y)
  --     if cell then
  --       table.insert(rendering, cell:to_char())
  --     end
  --   end
  --   table.insert(rendering, "\n")
  -- end
  -- return table.concat(rendering)

  -- The following is the fastest
  local rendering = {}
  local idx = 0
  for y = 0, self.height-1 do
    for x = 0, self.width-1 do
      local cell = cell_at(self, x, y)
      if cell then
        idx = idx + 1
        rendering[idx] = cell:to_char()
      end
    end
    idx = idx + 1
    rendering[idx] = "\n"
  end
  return table.concat(rendering)
end

function make_key(self, x, y)
  -- The following is slower
  -- return string.format("%d-%d", x, y)

  -- The following is the fastest
  return x..'-'..y

  -- The following is slower
  -- return table.concat({x, y}, '-')
end

function cell_at(self, x, y)
  local key = make_key(self, x, y)
  return self.cells[key]
end

function populate_cells(self)
  math.randomseed(os.time())

  for y = 0, self.height-1 do
    for x = 0, self.width-1 do
      local alive = math.random() <= 0.2
      add_cell(self, x, y, alive)
    end
  end
end

function add_cell(self, x, y, alive)
  alive = alive or false

  local existing = cell_at(self, x, y)
  assert(not existing, string.format("LocationOccupied(%d-%d)", x, y))

  local cell = Cell:new(x, y, alive)
  local key = make_key(self, x, y)
  self.cells[key] = cell
  return true
end

function prepopulate_neighbours(self)
  for _,cell in pairs(self.cells) do
    local x = cell.x
    local y = cell.y

    for _,set in ipairs(DIRECTIONS) do
      local nx = x + set[1]
      local ny = y + set[2]

      if nx < 0 or ny < 0 then
        goto continue -- Out of bounds
      end

      if nx >= self.width or ny >= self.height then
        goto continue -- Out of bounds
      end

      local neighbour = cell_at(self, nx, ny)
      if neighbour then
        table.insert(cell.neighbours, neighbour)
      end

      ::continue::
    end
  end
end

return World
