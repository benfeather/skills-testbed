import { createHash } from 'node:crypto'

import { SOLID, cellOf } from './level.ts'
import type { Level } from './level.ts'

const MAGIC = 'slatebreak-pack'
const VERSION = 1

/** The simulation's units: a hundredth of a pixel, moved over a step of 1/60 s. */
const UNITS_PER_PIXEL = 100
const STEPS_PER_SECOND = 60

/** The strength a pack gives a solid brick, which no number of hits breaks. */
const SOLID_STRENGTH = 0

/** A level and the id that replays name it by. */
export interface NamedLevel {
  readonly id: string
  readonly level: Level
}

/** A brick in a pack: its column, its row and the hits that break it (0 for a solid one). */
export type PackedBrick = readonly [column: number, row: number, strength: number]

/** A level in a pack, with its lengths in units and its speed in units per step. */
export interface PackedLevel {
  readonly id: string
  readonly title: string
  readonly ballSpeed: number
  readonly paddleWidth: number
  readonly bricks: readonly PackedBrick[]
}

/** A pack's text: a header line with the checksum of the body, then the body as JSON. */
export function writePack(levels: readonly NamedLevel[]): string {
  const body = `${JSON.stringify({ levels: levels.map((named) => packLevel(named)) })}\n`
  return `${MAGIC} ${VERSION} ${checksum(body)}\n${body}`
}

/** The levels in a pack's text, or undefined when `writePack` did not write it as it stands. */
export function readPack(text: string): readonly PackedLevel[] | undefined {
  const headerEnd = text.indexOf('\n')
  const body = text.slice(headerEnd + 1)
  if (text.slice(0, headerEnd) !== `${MAGIC} ${VERSION} ${checksum(body)}`) {
    return undefined
  }
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the checksum shows writePack wrote it
  return (JSON.parse(body) as { levels: PackedLevel[] }).levels
}

function packLevel({ id, level }: NamedLevel): PackedLevel {
  return {
    id,
    title: level.title,
    ballSpeed: Math.round((level.ballSpeed * UNITS_PER_PIXEL) / STEPS_PER_SECOND),
    paddleWidth: level.paddleWidth * UNITS_PER_PIXEL,
    bricks: level.rows.flatMap((row, y) =>
      Array.from(row, (character, x) => [x, y, character] as const)
        .filter(([, , character]) => cellOf(character) !== 'empty')
        .map(([column, line, character]) => [column, line, strengthOf(character)] as const),
    ),
  }
}

function strengthOf(character: string): number {
  return character === SOLID ? SOLID_STRENGTH : Number(character)
}

function checksum(body: string): string {
  return createHash('sha256').update(body).digest('hex')
}
