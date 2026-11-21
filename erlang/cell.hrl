-record(cell, {
  x :: non_neg_integer(),
  y :: non_neg_integer(),
  alive :: boolean(),
  neighbours = [] :: [string()]
}).
-type cell() :: #cell{}.
