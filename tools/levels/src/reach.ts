import { cellsOf } from './level.ts'
import type { Cell, Problem } from './level.ts'

type Grid = readonly (readonly (Cell | undefined)[])[]

/**
 * The bricks the ball can't be asked to reach, as solid bricks or the grid's edges close them in.
 * The ball enters the grid from below, stays within it and passes any cell but a solid one, since a
 * breakable brick opens its cell once broken.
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
  const reached = new Set<string>()
  for (let y = grid.length - 1; y >= 0; y -= 1) {
    const cells = grid[y] ?? []
    const isEntered = (x: number): boolean => y === grid.length - 1 || reached.has(key(x, y + 1))
    for (const x of cells.keys()) {
      if (isOpen(grid, x, y) && isEntered(x)) {
        spreadAlong(grid, x, y, reached)
      }
    }
  }
  return reached
}

/** Adds the cell and those beside it in its row, up to a solid brick on each side. */
function spreadAlong(grid: Grid, x: number, y: number, reached: Set<string>): void {
  for (const step of [-1, 1]) {
    for (let at = x; isOpen(grid, at, y); at += step) {
      reached.add(key(at, y))
    }
  }
}

function isOpen(grid: Grid, x: number, y: number): boolean {
  const cell = grid[y]?.[x]
  return cell !== undefined && cell !== 'solid'
}

function key(x: number, y: number): string {
  return `${x},${y}`
}
