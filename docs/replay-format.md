# Replay format

A replay is JSON text in a `.replay` file:

| Field    | Value                                                                                   |
| -------- | --------------------------------------------------------------------------------------- |
| `level`  | The id of a level in the pack                                                           |
| `seed`   | The round's seed, a whole number                                                        |
| `lap`    | The laps of the levels made before the round; 0 when it is left out                     |
| `inputs` | The held controls of every step, as runs of equal steps: `"1 launch, 30 left, 12 none"` |
| `final`  | The final state when recorded; a play compares with it                                  |

Controls held together are joined by `+`: `3 left+launch`.

Playing one prints a line of JSON. `state` has the phase (`serving`, `in_play`, `won` or `lost`), score, lives, bricks left and the ball's top left corner in units. `counters` has the steps simulated and the collision tests made.
