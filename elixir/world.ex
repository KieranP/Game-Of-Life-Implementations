defmodule World do
  defstruct [
    tick: 0,
    width: nil,
    height: nil,
    cells: %{}
  ]

  defmodule LocationOccupied do
    defexception [:x, :y]
    def message(e), do:
      "LocationOccupied(#{e.x}-#{e.y})"
  end

  @directions [
    {-1, 1},  {0, 1},  {1, 1}, # above
    {-1, 0},           {1, 0}, # sides
    {-1, -1}, {0, -1}, {1, -1} # below
  ]

  def new(width: width, height: height) do
    world = %World{
      width: width,
      height: height
    }

    world
    |> populate_cells()
    |> prepopulate_neighbours()
  end

  def tick(world) do
    cells =
      for {key, cell} <- world.cells, into: %{} do
        alive_neighbours = Cell.alive_neighbours(cell, world.cells)

        cond do
          not cell.alive and alive_neighbours == 3 ->
            {key, %{cell | alive: true}}

          alive_neighbours < 2 or alive_neighbours > 3 ->
            {key, %{cell | alive: false}}

          true ->
            {key, cell}
        end
      end

    %{world | tick: world.tick + 1, cells: cells}
  end

  def render(world) do
    # The following is the fastest
    for y <- 0..(world.height - 1), reduce: "" do
      rendering ->
        for x <- 0..(world.width - 1), reduce: rendering do
          rendering ->
            cell = cell_at(world, x, y)
            if cell do
              rendering <> Cell.to_char(cell)
            else
              rendering
            end
        end <> "\n"
    end

    # The following is slower
    # Enum.map(0..(world.height - 1), fn y ->
    #   Enum.map(0..(world.width - 1), fn x ->
    #     cell = cell_at(world, x, y)
    #     if cell do
    #       Cell.to_char(cell)
    #     else
    #       ""
    #     end
    #   end) ++ ["\n"]
    # end)
    # |> Enum.join()

    # The following is slower
    # Enum.map_join(0..(world.height - 1), fn y ->
    #   Enum.map_join(0..(world.width - 1), fn x ->
    #     cell = cell_at(world, x, y)
    #     if cell do
    #       Cell.to_char(cell)
    #     end
    #   end) <> "\n"
    # end)
  end

  defp make_key(x, y) do
    # The following is slower
    # "#{x}-#{y}"

    # The following is slower
    # Integer.to_string(x) <> "-" <> Integer.to_string(y)

    # The following is the fastest
    # The variants above are faster per call, but build keys that reserve 256
    # bytes each, and the stored keys make every tick slower overall
    Enum.join([x, y], "-")
  end

  defp cell_at(world, x, y) do
    key = make_key(x, y)
    Map.get(world.cells, key)
  end

  defp populate_cells(world) do
    for y <- 0..(world.height - 1), reduce: world do
      world ->
        for x <- 0..(world.width - 1), reduce: world do
          world ->
            alive = :rand.uniform() <= 0.2
            {world, _success} = add_cell(world, x, y, alive)
            world
        end
    end
  end

  defp add_cell(world, x, y, alive) do
    existing = cell_at(world, x, y)
    if existing do
      raise LocationOccupied, x: x, y: y
    end

    cell = Cell.new(x, y, alive)
    key = make_key(x, y)
    world = put_in(world.cells[key], cell)
    {world, true}
  end

  defp prepopulate_neighbours(world) do
    cells =
      for {key, cell} <- world.cells, into: %{} do
        neighbours =
          for {rel_x, rel_y} <- @directions,
              nx = cell.x + rel_x,
              ny = cell.y + rel_y,
              not (nx < 0 or ny < 0),
              not (nx >= world.width or ny >= world.height),
              neighbour_key = make_key(nx, ny),
              Map.has_key?(world.cells, neighbour_key) do
            neighbour_key
          end

        {key, %{cell | neighbours: neighbours}}
      end

    %{world | cells: cells}
  end
end
