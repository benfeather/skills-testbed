import type { NamedLevel } from './pack.ts'

const WIDTH = 12
const HEIGHT = 16
const EDGE = `+${'-'.repeat(WIDTH)}+`

/** A level's picture: its id over its wall, in a frame as big as the grid. */
export function draw({ id, level }: NamedLevel): string {
  const lines = Array.from({ length: HEIGHT }, (_, y) => `|${line(level.rows[y])}|`)
  return [id, EDGE, ...lines, EDGE].join('\n')
}

function line(row = ''): string {
  return row.replaceAll('.', ' ').padEnd(WIDTH)
}
