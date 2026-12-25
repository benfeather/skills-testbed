# Slatebreak

A small, original brick breaker in Godot 4.7, and `levels`, the TypeScript tool that validates and packs its levels. The repo is a test bench for agent skill evals: a real project whose tasks are contained, fast to check and measured without a person.

- **`core/`** is the game's simulation: deterministic, in whole numbers, with no engine physics and no nodes.
- **`replay/`** plays recorded input files through the core, headless, to a final state and a count of the work done.
- **`game/`** draws the core and feeds it the keyboard.
- **`tools/levels/`** validates `levels/` and packs them into `packs/`, the only file the game loads levels from.

## Start

You need [Nix](https://nixos.org) with flakes, which provides Godot, Bun and the rest:

```sh
nix develop
bun install --frozen-lockfile
bunx --no-install godot-cli setup
godot                                            # play: arrows or A and D, space launches
```

## Commands

```sh
bun run check                                    # the gate: every check and both test suites
bun run test:game                                # the GUT tests of the core, the loader and the replays
bun run test:levels                              # the vitest tests of the tool
bun run levels check levels                      # validate level files
bun run levels draw levels                       # draw every level's wall
bun run pack                                     # pack levels/ for the game
scripts/replay.sh replays/stone-steps-60s.replay   # a replay's final state and counters, as JSON
scripts/try-patch.sh change.patch                # the tests against a patched copy of the source
bun run shot                                     # play the scene by key events and take a picture
```

[docs/level-format.md](docs/level-format.md) and [docs/replay-format.md](docs/replay-format.md) define the two file formats, and [docs/agents/verify.md](docs/agents/verify.md) says how to compare versions of the core.

## How long the checks take

Measured on a 16-core Linux desktop in use by other work. The gate pins itself and everything it starts to four cores.

| Run                              | Wall         | CPU (user and system) |
| -------------------------------- | ------------ | --------------------- |
| The gate                         | 6.8 to 8.4 s | 6.6 to 7.9 s          |
| The GUT suite                    | 2.7 s        | 1.9 s                 |
| The vitest suite                 | 0.2 s        | 0.3 s                 |
| A replay of 60 simulated seconds | 1.3 to 2.1 s | 1.0 to 1.5 s          |

Each includes starting the engine. `godot-cli` shares the machine's memory between the engines running on it, so a run may first wait its turn.
