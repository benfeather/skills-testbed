/** The grid's columns: how many characters every row has. */
export const COLUMNS = 12
/** The most rows a level may have, which leaves the ball room above the paddle. */
export const MAX_ROWS = 16
/** The character of a solid brick, which never breaks. */
export const SOLID = '#'

const EMPTY = '.'
const STRENGTHS = '123'

/** A level as its source file states it: speeds in pixels per second, sizes in pixels. */
export interface Level {
  readonly title: string
  readonly ballSpeed: number
  readonly paddleWidth: number
  readonly rows: readonly string[]
}

/** One fault in a level file: the field it is in, and what is wrong with it. */
export interface Problem {
  readonly field: string
  readonly message: string
}

/** What reading a level file gives: the level, or every problem found in it. */
export type LevelResult =
  | { readonly level: Level; readonly problems: readonly [] }
  | { readonly level?: never; readonly problems: readonly Problem[] }

/** What stands in one cell of the grid. */
export type Cell = 'empty' | 'solid' | 'breakable'

/** What a row's character stands for, or undefined when it is none of the format's. */
export function cellOf(character: string): Cell | undefined {
  if (character === EMPTY) {
    return 'empty'
  }
  if (character === SOLID) {
    return 'solid'
  }
  return STRENGTHS.includes(character) ? 'breakable' : undefined
}

/** What stands in each cell of a row. */
export function cellsOf(row: string): (Cell | undefined)[] {
  return Array.from(row, (character) => cellOf(character))
}

interface Range {
  readonly min: number
  readonly max: number
}

const NUMBER_FIELDS = {
  // 420 is the fastest the game's ball ever moves
  ballSpeed: { min: 120, max: 420 },
  paddleWidth: { min: 32, max: 160 },
} as const satisfies Record<string, Range>

const FIELDS = new Set(['title', 'ballSpeed', 'paddleWidth', 'rows'])

/** Reads a level file's text, checking every field so one run reports every problem. */
export function parseLevel(text: string): LevelResult {
  const source = parseObject(text)
  if (source === undefined) {
    return { problems: [{ field: '(file)', message: 'is not a JSON object' }] }
  }
  const problems: Problem[] = Object.keys(source)
    .filter((field) => !FIELDS.has(field))
    .map((field) => ({ field, message: 'is not a field of a level' }))
  const level = {
    title: readTitle(source['title'], problems),
    ballSpeed: readNumber('ballSpeed', source['ballSpeed'], problems),
    paddleWidth: readNumber('paddleWidth', source['paddleWidth'], problems),
    rows: readRows(source['rows'], problems),
  }
  return problems.length === 0 ? { level, problems: [] } : { problems }
}

function parseObject(text: string): Record<string, unknown> | undefined {
  try {
    const value: unknown = JSON.parse(text)
    return typeof value === 'object' && value !== null && !Array.isArray(value)
      ? { ...value }
      : undefined
  } catch {
    return undefined
  }
}

// Each reader below adds what is wrong to `problems` and then returns a stand-in, never used

function readTitle(value: unknown, problems: Problem[]): string {
  if (typeof value === 'string' && value.trim() !== '') {
    return value
  }
  problems.push({ field: 'title', message: 'must be a string that is not empty' })
  return ''
}

function readNumber(
  field: keyof typeof NUMBER_FIELDS,
  value: unknown,
  problems: Problem[],
): number {
  const { min, max } = NUMBER_FIELDS[field]
  if (typeof value === 'number' && Number.isInteger(value) && value >= min && value <= max) {
    return value
  }
  problems.push({ field, message: `must be a whole number from ${min} to ${max}` })
  return min
}

function readRows(value: unknown, problems: Problem[]): string[] {
  if (!Array.isArray(value) || value.length === 0 || value.length > MAX_ROWS) {
    problems.push({ field: 'rows', message: `must be a list of 1 to ${MAX_ROWS} rows` })
    return []
  }
  const before = problems.length
  const rows = value.map((row: unknown, index) => readRow(`rows[${index}]`, row, problems))
  if (problems.length === before && !rows.some((row) => cellsOf(row).includes('breakable'))) {
    problems.push({ field: 'rows', message: 'must hold a brick that can break' })
  }
  return rows
}

function readRow(field: string, value: unknown, problems: Problem[]): string {
  if (typeof value !== 'string') {
    problems.push({ field, message: 'must be a string' })
    return ''
  }
  const cells = cellsOf(value)
  if (cells.length !== COLUMNS) {
    problems.push({ field, message: `must have ${COLUMNS} columns, not ${cells.length}` })
  }
  for (const [column, cell] of cells.entries()) {
    if (cell === undefined) {
      const message = `must be one of "${EMPTY}${STRENGTHS}${SOLID}"`
      problems.push({ field: `${field}[${column}]`, message })
    }
  }
  return value
}
