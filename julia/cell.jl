mutable struct Cell
  const x::UInt32
  const y::UInt32
  alive::Bool
  next_state::Union{Bool, Nothing}
  const neighbours::Vector{Cell}

  function Cell(x::UInt32, y::UInt32, alive::Bool = false)
    new(x, y, alive, nothing, Cell[])
  end
end

function cell_to_char(cell::Cell)
  cell.alive ? 'o' : ' '
end

function cell_alive_neighbours(cell::Cell)::UInt32
  # The following is the fastest
  count(n -> n.alive, cell.neighbours)

  # The following is slower
  # alive_neighbours = 0
  # for neighbour in cell.neighbours
  #   if neighbour.alive
  #     alive_neighbours += 1
  #   end
  # end
  # alive_neighbours

  # The following is slower
  # alive_neighbours = 0
  # count = length(cell.neighbours)
  # for i in 1:count
  #   neighbour = cell.neighbours[i]
  #   if neighbour.alive
  #     alive_neighbours += 1
  #   end
  # end
  # alive_neighbours
end
