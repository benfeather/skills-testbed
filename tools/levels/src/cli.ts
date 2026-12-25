import { existsSync, readFileSync, writeFileSync } from 'node:fs'
import { parseArgs } from 'node:util'

import { draw } from './drawing.ts'
import { readPack, writePack } from './pack.ts'
import type { PackedLevel } from './pack.ts'
import { readLevels } from './source.ts'
import type { Source } from './source.ts'

const USAGE = `levels check PATH...                    validate level files, or folders of them
levels pack PATH... --out PACK          validate them and write the pack the game loads
levels pack PATH... --out PACK --check  write nothing; fail when PACK is out of date
levels draw PATH...                     draw each level's wall in a frame, all of one size
levels show PACK                        list a pack's levels`

/** What a command printed, and its exit status: 0 done, 1 refused, 2 a wrong command line. */
export interface CliResult {
  readonly status: 0 | 1 | 2
  readonly output: string
}

/** Runs one `levels` command line. */
export function runCli(args: readonly string[]): CliResult {
  try {
    const { positionals, values } = parseArgs({
      args: [...args],
      allowPositionals: true,
      options: { out: { type: 'string' }, check: { type: 'boolean', default: false } },
    })
    const [command, ...paths] = positionals
    if (command === 'check' && paths.length > 0) {
      return check(paths)
    }
    if (command === 'pack' && paths.length > 0 && values.out !== undefined) {
      return pack(paths, values.out, values.check)
    }
    if (command === 'draw' && paths.length > 0) {
      return drawAll(paths)
    }
    if (command === 'show' && paths[0] !== undefined) {
      return show(paths[0])
    }
    return { status: 2, output: USAGE }
  } catch (error) {
    if (!(error instanceof Error)) {
      throw error
    }
    // A wrong flag is the command line's fault, and a file that can't be read is not
    const isUsage = error instanceof TypeError
    return { status: isUsage ? 2 : 1, output: isUsage ? USAGE : error.message }
  }
}

function check(paths: readonly string[]): CliResult {
  const source = readLevels(paths)
  return refusal(source) ?? { status: 0, output: `${source.levels.length} levels are valid` }
}

function pack(paths: readonly string[], out: string, isCheck: boolean): CliResult {
  const source = readLevels(paths)
  const refused = refusal(source)
  if (refused !== undefined) {
    return refused
  }
  const text = writePack(source.levels)
  if (!isCheck) {
    writeFileSync(out, text)
    return { status: 0, output: `packed ${source.levels.length} levels into ${out}` }
  }
  return existsSync(out) && readFileSync(out, 'utf8') === text
    ? { status: 0, output: `${out} is up to date` }
    : { status: 1, output: `${out} is out of date: run it again without --check` }
}

function drawAll(paths: readonly string[]): CliResult {
  const source = readLevels(paths)
  const pictures = source.levels.map((level) => draw(level))
  return refusal(source) ?? { status: 0, output: pictures.join('\n\n') }
}

function show(file: string): CliResult {
  const levels = readPack(readFileSync(file, 'utf8'))
  return levels === undefined
    ? { status: 1, output: `${file}: this is not a pack this tool wrote` }
    : { status: 0, output: levels.map((level) => summary(level)).join('\n') }
}

function summary({ id, title, bricks }: PackedLevel): string {
  const breakable = bricks.filter(([, , strength]) => strength > 0).length
  return `${id}: "${title}", ${breakable} breakable and ${bricks.length - breakable} solid bricks`
}

function refusal({ levels, problems }: Source): CliResult | undefined {
  if (problems.length > 0) {
    const lines = problems.map(({ file, field, message }) => `${file}: ${field} ${message}`)
    return { status: 1, output: lines.join('\n') }
  }
  return levels.length === 0 ? { status: 1, output: 'there are no level files here' } : undefined
}
