# Verify

Each recipe runs from the repo root in the dev shell, after `bunx --no-install godot-cli setup`.

## A replay's final state and its counters

```sh
scripts/replay.sh replays/stone-steps-60s.replay
```

It prints one line: `{"state": …, "counters": …}`. `state` is what two versions of the core are compared by, and `counters.collision_tests` is the core's work, so a speed-up lowers the count and leaves the state alone.

The same state on every run:

```sh
for _ in {1..10}; do scripts/replay.sh replays/stone-steps-60s.replay; done | sort | uniq -c
```

One line with a count of 10 is a pass.

## The tests against another version of a source file

```sh
scripts/try-patch.sh change.patch          # both suites
scripts/try-patch.sh change.patch game     # GUT alone; `levels` for vitest alone
```

It copies the checkout, uncommitted work included, to a scratch folder under `.tmp/`, applies the patch there with `git apply`, and runs the tests. The checkout never changes. The last line is `tests: pass` or `tests: fail`, and the exit status 0 or 1; 2 means the patch did not apply. Make a patch with `git diff > change.patch`. Different patches may run at once.

Use it to show that a new test fails on a planted bug, or that the tests pass on a rewrite that keeps the behaviour.

## The scene

```sh
bun run shot
```

It plays the scene with real key events, fails unless they launch the ball and move the paddle, and writes `.tmp/shot/01-current.png`. To play it yourself, run `godot` in the repo: the arrow keys or A and D move, space launches, and P pauses.
