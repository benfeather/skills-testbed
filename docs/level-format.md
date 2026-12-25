# Level format

A level goes from a **level file**, written by hand, through `levels pack` into the **pack** the game loads.

## Level file

`levels/<order>-<id>.json`. The file name orders the levels and gives each its id: `02-stone-steps.json` is `stone-steps`.

| Field         | Value                                                    |
| ------------- | -------------------------------------------------------- |
| `title`       | A string that is not empty                               |
| `ballSpeed`   | The speed at a serve: 120 to 420 whole pixels per second |
| `paddleWidth` | 32 to 160 whole pixels                                   |
| `rows`        | 1 to 16 strings of 12 characters each, the top row first |

In a row, `.` is an empty cell, `1`, `2` or `3` a brick of that strength, and `#` a solid brick. A level has at least one breakable brick, and the ball can reach every one of them. No other field is allowed.

`levels check` follows the ball through the grid's own cells, coming in from below. The strips of the field beside and above the grid are no way round: no level may ask the player for that shot.

## Pack

Two lines of UTF-8 text, each ending in a newline:

```text
slatebreak-pack 1 <SHA-256 of the second line and its newline, in hex>
{"levels":[{"id":"sample","title":"Contract sample","ballSpeed":300,"paddleWidth":6400,"bricks":[[0,0,0],[11,0,3]]}]}
```

- The first line is the format's name, its version and the checksum. The game refuses a pack whose name, version or checksum is wrong, so a pack edited by hand never loads. The checksum catches edits; it is no signature.
- `ballSpeed` is in units per step and `paddleWidth` in units: 100 units to a pixel, 60 steps to a second.
- `bricks` lists `[column, row, strength]` in reading order, both counted from 0. Strength 0 is a solid brick.
