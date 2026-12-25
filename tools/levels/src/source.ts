import { readFileSync, readdirSync, statSync } from 'node:fs'
import path from 'node:path'

import { parseLevel } from './level.ts'
import type { Problem } from './level.ts'
import type { NamedLevel } from './pack.ts'
import { walledInBricks } from './reach.ts'

/** A problem and the file it is in. */
export interface FileProblem extends Problem {
  readonly file: string
}

/** The levels read, in play order, and every problem found in their files. */
export interface Source {
  readonly levels: readonly NamedLevel[]
  readonly problems: readonly FileProblem[]
}

/** Reads the level files named, a folder standing for every `.json` file in it, by name. */
export function readLevels(paths: readonly string[]): Source {
  const levels: NamedLevel[] = []
  const problems: FileProblem[] = []
  for (const file of paths.flatMap((name) => levelFiles(name))) {
    const { level, problems: found } = parseLevel(readFileSync(file, 'utf8'))
    const id = levelId(file)
    const all = level === undefined ? [...found] : walledInBricks(level.rows)
    if (levels.some((earlier) => earlier.id === id)) {
      all.push({ field: '(file)', message: `has the id "${id}", which an earlier file has` })
    }
    problems.push(...all.map(({ field, message }) => ({ file, field, message })))
    if (level !== undefined) {
      levels.push({ id, level })
    }
  }
  return { levels, problems }
}

function levelFiles(name: string): string[] {
  if (!statSync(name).isDirectory()) {
    return [name]
  }
  return readdirSync(name)
    .filter((entry) => entry.endsWith('.json'))
    .toSorted()
    .map((entry) => path.join(name, entry))
}

/** A level's id: its file's name, without the number that orders it. */
function levelId(file: string): string {
  return path.basename(file, '.json').replace(/^\d+-/u, '')
}
