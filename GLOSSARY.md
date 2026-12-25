# Glossary

- **Round**: one play of one level, from the first serve until it is won or lost. _Avoid_: game, match, session.
- **Step**: one fixed advance of a round, 1/60 s. _Avoid_: tick, frame.
- **Unit**: the simulation's length, a hundredth of a pixel, always a whole number.
- **Held controls**: which of left, right and launch the player holds during a step.
- **Serve**: the ball resting on the paddle, at the start and after a lost ball, until the **launch**.
- **Rally**: the play between a launch and the ball's loss. The ball gains speed at each paddle bounce of it.
- **Chain**: the bricks broken since the ball last left the paddle. Each brick of a chain scores more, up to a limit.
- **Strength**: the hits that break a brick. A **solid** brick has none and never breaks; every other is **breakable**.
- **Level**: a title, a ball speed, a paddle width and a grid of bricks. A **level file** is its source.
- **Lap**: one time through all the pack's levels. Each lap made serves the ball a tenth of the level's speed faster.
- **Pack**: the one file the game loads its levels from, written only by the `levels` tool.
- **Replay**: a level, a seed and the controls held on every step, with the **final state** they led to.
- **Final state**: a round's phase, score, lives, bricks left and ball position: what two plays are compared by.
- **Counters**: the work a round did (steps, collision tests). They are not part of the final state.
