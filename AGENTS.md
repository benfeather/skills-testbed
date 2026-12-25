# Slatebreak

A brick breaker in Godot 4.7 (GDScript) and `levels`, the TypeScript tool that validates and packs its levels. The repo is a test bench for agent skill evals, so it stays small, original and fast.

Every program the checks need is on the `PATH` already, so nothing goes through `nix`. In a fresh checkout, run `bun install --frozen-lockfile`, then `bunx --no-install godot-cli setup`. Godot runs only through `godot-cli`.

## Checks

- `bun run check` is the gate, on at most four cores. A change is done when it passes.
- While working, run the narrowest one: `bun run test:game round_test --test test_the_paddle`, or `bun run test:levels -t 'names the field'`.
- `bun run fmt:fix` fixes the formatting of both halves.

## Rules

- **`core/` is deterministic.** Its state is integers in units (`core/field.gd`), its only randomness is the round's seeded generator, its collisions are its own, and it reaches no node, clock or file but the pack it is given. `game/` draws a round and feeds it input.
- **A rule change changes the replays.** `replay_test` compares each file in `replays/` with the state it was recorded with. When the change is meant, record it again: `bunx --no-install godot-cli engine run -- -s res://scripts/record_replay.gd -- stone-steps 7 3600 res://replays/stone-steps-60s.replay` (and `first-light 3 1200` for `first-light-20s.replay`). In a refactor or a speed-up, a different state is a bug.
- **`levels/` is the source of `packs/`.** After editing a level, run `bun run pack` and commit both.
- **The pack format is the contract between the halves.** [docs/level-format.md](docs/level-format.md) defines it. A change to it changes that doc, `tools/levels/src/pack.ts`, `core/level_pack.gd`, both version constants and `tests/contract/sample.slatepack` together: both suites read that sample.

## Tests

They test behaviour through public seams: controls in and state out of a `Round`, a replay's final state, what `LevelPack` accepts, and `runCli`'s output and exit status. `Autopilot` plays rounds, and `LevelBuilder` draws levels from rows. Bound every play loop by a step limit, so a broken rule fails rather than hangs.

## Agent skills

- Issue tracker: [docs/agents/issue-tracker.md](docs/agents/issue-tracker.md), before reading or filing an issue.
- Triage labels: [docs/agents/triage-labels.md](docs/agents/triage-labels.md), before labelling one.
- Domain docs: [docs/agents/domain.md](docs/agents/domain.md); the vocabulary is [GLOSSARY.md](GLOSSARY.md).
- Verifying: [docs/agents/verify.md](docs/agents/verify.md), to play a replay, count its work, see the scene, or run the tests against a patched source file.
