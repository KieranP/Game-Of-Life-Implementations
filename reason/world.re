exception LocationOccupied(int, int);

Printexc.register_printer(
  fun
  | LocationOccupied(x, y) =>
    Some(Printf.sprintf("LocationOccupied(%d-%d)", x, y))
  | _ => None,
);

let directions = [|
  (-1, 1),  (0, 1),  (1, 1),  // above
  (-1, 0),           (1, 0),  // sides
  (-1, -1), (0, -1), (1, -1), // below
|];

class world (~width, ~height) = {
  val mutable tick: int = 0;
  val width: int = width;
  val height: int = height;
  val mutable cells: Hashtbl.t(string, Cell.cell) = Hashtbl.create(1);

  initializer {
    cells = Hashtbl.create(width * height);
    this#populateCells;
    this#prepopulateNeighbours;
  };

  pub tick = tick;

  pub doTick = {
    // First determine the action for all cells
    Hashtbl.iter(
      (_, cell) => {
        let aliveNeighbours = cell#aliveNeighbours;
        if (!cell#alive && aliveNeighbours == 3) {
          cell#setNextState(Some(true));
        } else if (aliveNeighbours < 2 || aliveNeighbours > 3) {
          cell#setNextState(Some(false));
        } else {
          cell#setNextState(Some(cell#alive));
        };
      },
      cells,
    );

    // Then execute the determined action for all cells
    Hashtbl.iter(
      (_, cell) =>
        cell#setAlive(Option.value(cell#nextState, ~default=false)),
      cells,
    );

    tick = tick + 1;
  };

  pub render = {
    // The following is slower
    // let rendering = ref("");
    // for (y in 0 to height - 1) {
    //   for (x in 0 to width - 1) {
    //     let cell = this#cellAt(x, y);
    //     switch (cell) {
    //     | Some(c) => rendering := rendering^ ++ String.make(1, c#toChar)
    //     | None => ()
    //     };
    //   };
    //   rendering := rendering^ ++ "\n";
    // };
    // rendering^;

    // The following is slower
    // let rendering = ref([]);
    // for (y in 0 to height - 1) {
    //   for (x in 0 to width - 1) {
    //     let cell = this#cellAt(x, y);
    //     switch (cell) {
    //     | Some(c) => rendering := [String.make(1, c#toChar), ...rendering^]
    //     | None => ()
    //     };
    //   };
    //   rendering := ["\n", ...rendering^];
    // };
    // String.concat("", List.rev(rendering^));

    // The following is the fastest
    let renderSize = width * height + height;
    let rendering = Bytes.create(renderSize);
    let idx = ref(0);
    for (y in 0 to height - 1) {
      for (x in 0 to width - 1) {
        let cell = this#cellAt(x, y);
        switch (cell) {
        | Some(c) =>
          Bytes.set(rendering, idx^, c#toChar);
          incr(idx);
        | None => ()
        };
      };
      Bytes.set(rendering, idx^, '\n');
      incr(idx);
    };
    Bytes.to_string(rendering);
  };

  pri makeKey = (x, y) => {
    // The following is slower
    // Printf.sprintf("%d-%d", x, y);

    // The following is slower
    // string_of_int(x) ++ "-" ++ string_of_int(y);

    // The following is the fastest
    String.concat("-", [string_of_int(x), string_of_int(y)]);
  };

  pri cellAt = (x, y) => {
    let key = this#makeKey(x, y);
    Hashtbl.find_opt(cells, key);
  };

  pri addCell = (x, y, ~alive=false, ()) => {
    let existing = this#cellAt(x, y);
    if (Option.is_some(existing)) {
      raise(LocationOccupied(x, y));
    };

    let cell = (new Cell.cell)(x, y, ~alive, ());
    let key = this#makeKey(x, y);
    Hashtbl.add(cells, key, cell);
    true;
  };

  pri populateCells = {
    Random.self_init();
    for (y in 0 to height - 1) {
      for (x in 0 to width - 1) {
        let alive = Random.float(1.0) <= 0.2;
        ignore(this#addCell(x, y, ~alive, ()));
      };
    };
  };

  pri prepopulateNeighbours =
    Hashtbl.iter(
      (_, cell) => {
        let x = cell#x;
        let y = cell#y;
        let neighbours =
          Array.to_list(directions)
          |> List.filter_map(((relX, relY)) => {
               let nx = x + relX;
               let ny = y + relY;
               if (nx < 0 || ny < 0) {
                 None; // Out of bounds
               } else if (nx >= width || ny >= height) {
                 None; // Out of bounds
               } else {
                 this#cellAt(nx, ny);
               };
             });

        cell#setNeighbours(Array.of_list(neighbours));
      },
      cells,
    );
};
