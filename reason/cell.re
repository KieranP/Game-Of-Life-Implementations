class cell (x, y, ~alive=false, ()) = {
  val x: int = x;
  val y: int = y;
  val mutable alive: bool = alive;
  val mutable nextState: option(bool) = None;
  val mutable neighbours: array(cell) = [||];

  pub x = x;
  pub y = y;
  pub alive = alive;
  pub setAlive = value => alive = value;
  pub nextState = nextState;
  pub setNextState = value => nextState = value;
  pub neighbours = neighbours;
  pub setNeighbours = value => neighbours = value;

  pub toChar = alive ? 'o' : ' ';

  pub aliveNeighbours = {
    // The following is slower
    // Array.fold_left((count, neighbour) => if (neighbour#alive) {count + 1} else {count}, 0, neighbours);

    // The following is slower
    // let aliveNeighbours = ref(0);
    // Array.iter(neighbour => {
    //   if (neighbour#alive) {
    //     incr(aliveNeighbours);
    //   }
    // }, neighbours);
    // aliveNeighbours^;

    // The following is the fastest
    let aliveNeighbours = ref(0);
    let count = Array.length(neighbours);
    for (i in 0 to count - 1) {
      let neighbour = neighbours[i];
      if (neighbour#alive) {
        incr(aliveNeighbours);
      };
    };
    aliveNeighbours^;
  };
};
