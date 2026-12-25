import { cellsOf } from './level.ts'
import type { Cell, Problem } from './level.ts'

type Grid = readonly (readonly (Cell | undefined)[])[]

const NEIGHBOURS = [
  [0, 1],
  [0, -1],
  [1, 0],
  [-1, 0],
] as const

/**
 * The bricks the ball can never reach, as solid bricks or the field's walls close them in. A level
 * with one can't be won. The ball enters the grid from below and passes any cell but a solid one,
 * since a breakable brick opens its cell once broken.
 */
export function walledInBricks(rows: readonly string[]): Problem[] {
  const grid = rows.map((row) => cellsOf(row))
  const reached = reachableCells(grid)
  return grid.flatMap((cells, y) =>
    cells.flatMap((cell, x) =>
      cell === 'breakable' && !reached.has(key(x, y))
        ? [{ field: `rows[${y}][${x}]`, message: 'is walled in by solid bricks' }]
        : [],
    ),
  )
}

function reachableCells(grid: Grid): Set<string> {
  const bottom = grid.length - 1
  const reached = new Set<string>()
  const waiting = (grid[bottom] ?? []).map((_, x) => [x, bottom] as const)
  for (let cell = waiting.pop(); cell !== undefined; cell = waiting.pop()) {
    const [x, y] = cell
    if (isOpen(grid, x, y) && !reached.has(key(x, y))) {
      reached.add(key(x, y))
      waiting.push(...NEIGHBOURS.map(([dx, dy]) => [x + dx, y + dy] as const))
    }
  }
  return reached
}

function isOpen(grid: Grid, x: number, y: number): boolean {
  const cell = grid[y]?.[x]
  return cell !== undefined && cell !== 'solid'
}

function key(x: number, y: number): string {
  return `${x},${y}`
}
