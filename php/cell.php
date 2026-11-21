<?php

error_reporting(E_ALL);

final class Cell {
  public ?bool $nextState = null;
  public array $neighbours = [];

  public function __construct(
    public readonly int $x,
    public readonly int $y,
    public bool $alive = false,
  ) {}

  public function toChar(): string {
    return $this->alive ? 'o' : ' ';
  }

  public function aliveNeighbours(): int {
    // The following is slower
    // return array_reduce($this->neighbours, function($count, $n) { return $count + $n->alive; }, 0);

    // The following is the fastest
    $aliveNeighbours = 0;
    foreach ($this->neighbours as $neighbour) {
      if ($neighbour->alive) {
        $aliveNeighbours++;
      }
    }
    return $aliveNeighbours;

    // The following is slower
    // $aliveNeighbours = 0;
    // $count = count($this->neighbours);
    // for ($i = 0; $i < $count; $i++) {
    //   $neighbour = $this->neighbours[$i];
    //   if ($neighbour->alive) {
    //     $aliveNeighbours++;
    //   }
    // }
    // return $aliveNeighbours;
  }
}
