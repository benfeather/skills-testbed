# The core is integer arithmetic with its own collisions

A replay must end in the same state on every machine, since checks compare that state. Godot's physics promises no such thing, and floating-point positions drift between builds and break when a refactor reorders a sum.

So the core holds positions and speeds as whole hundredths of a pixel, moves the ball one axis at a time, and tests it against rectangles itself. A square root and a percentage pass through a float, but each is rounded before it is stored.

The cost: speeds and lengths come in whole units, and anything new in the core (a curve, a spin) needs an integer form.
