import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import path from 'node:path'

import { afterEach, beforeEach, describe, expect, it } from 'vitest'

import { runCli } from '../src/cli.ts'

const CONTRACT = path.join(import.meta.dirname, '../../../tests/contract')

const GOOD = {
  title: 'Test level',
  ballSpeed: 240,
  paddleWidth: 80,
  rows: ['1..........2', '............', '..##33......'],
}

let folder = ''

beforeEach(() => {
  folder = mkdtempSync(path.join(tmpdir(), 'levels-'))
})

afterEach(() => {
  rmSync(folder, { recursive: true })
})

/** Writes a level file into the test's folder, GOOD but for `changes`, and returns its path. */
function levelFile(name: string, changes: Record<string, unknown> = {}): string {
  return textFile(name, JSON.stringify({ ...GOOD, ...changes }))
}

function textFile(name: string, text: string): string {
  const file = path.join(folder, name)
  writeFileSync(file, text)
  return file
}

describe('levels check', () => {
  it('accepts a good level', () => {
    expect(runCli(['check', levelFile('01-good.json')]).status).toBe(0)
  })

  it.each([
    ['title', { title: '  ' }],
    ['ballSpeed', { ballSpeed: 5000 }],
    ['ballSpeed', { ballSpeed: '240' }],
    ['paddleWidth', { paddleWidth: 80.5 }],
    ['paddleWidth', { paddleWidth: undefined }],
    ['rows', { rows: [] }],
    ['rows', { rows: Array.from({ length: 40 }, () => '1...........') }],
    ['rows', { rows: ['##########..'] }],
    ['rows[1]', { rows: ['1...........', '1..'] }],
    ['rows[0]', { rows: [7] }],
    ['rows[0][3]', { rows: ['1..x........'] }],
    ['lives', { lives: 3 }],
  ])('names the field %s when it is wrong: %j', (field, changes) => {
    const file = levelFile('01-bad.json', changes)
    const { status, output } = runCli(['check', file])
    expect(status).toBe(1)
    expect(output.split('\n')).toHaveLength(1)
    expect(output.startsWith(`${file}: ${field} `)).toBe(true)
  })

  it('reports every problem of every file in one run', () => {
    levelFile('01-first.json', { title: '', ballSpeed: 0 })
    levelFile('02-second.json', { rows: 'none' })
    const lines = runCli(['check', folder]).output.split('\n')
    expect(lines.map((line) => line.replace(`${folder}/`, '').split(' ', 2).join(' '))).toEqual([
      '01-first.json: title',
      '01-first.json: ballSpeed',
      '02-second.json: rows',
    ])
  })

  it('refuses text that is not a JSON object', () => {
    expect(runCli(['check', textFile('01-cut.json', '{"title": ')]).output).toContain('JSON')
    expect(runCli(['check', textFile('02-list.json', '[]')]).status).toBe(1)
  })

  it('refuses a brick that solid bricks and walls close off', () => {
    const rows = ['..#1#.......', '..###.......', '.....1......']
    const { status, output } = runCli(['check', levelFile('01-walled.json', { rows })])
    expect(status).toBe(1)
    expect(output).toContain('rows[0][3]')
  })

  it('accepts a brick reached only around solid bricks or through breakable ones', () => {
    const rows = ['1...........', '###########3']
    expect(runCli(['check', levelFile('01-reached.json', { rows })]).status).toBe(0)
  })
})

describe('levels pack', () => {
  it('writes the pack the game reads', () => {
    const out = path.join(folder, 'out.slatepack')
    expect(runCli(['pack', path.join(CONTRACT, '01-sample.json'), '--out', out]).status).toBe(0)
    expect(readFileSync(out, 'utf8')).toBe(
      readFileSync(path.join(CONTRACT, 'sample.slatepack'), 'utf8'),
    )
  })

  it('packs a folder in the order of its file names, each level named by its file', () => {
    levelFile('02-second.json')
    levelFile('10-last.json')
    levelFile('01-first.json')
    textFile('notes.txt', 'not a level')
    const out = path.join(folder, 'out.slatepack')
    runCli(['pack', folder, '--out', out])
    const ids = runCli(['show', out])
      .output.split('\n')
      .map((line) => line.split(':')[0])
    expect(ids).toEqual(['first', 'second', 'last'])
  })

  it('writes nothing when a level is wrong', () => {
    levelFile('01-good.json')
    levelFile('02-bad.json', { paddleWidth: 1 })
    const out = textFile('out.slatepack', 'before')
    expect(runCli(['pack', folder, '--out', out]).status).toBe(1)
    expect(readFileSync(out, 'utf8')).toBe('before')
  })

  it('refuses two levels with one id, and a folder without levels', () => {
    levelFile('01-same.json')
    levelFile('02-same.json')
    expect(runCli(['pack', folder, '--out', path.join(folder, 'out')]).output).toContain('"same"')
    const empty = path.join(folder, 'empty')
    mkdirSync(empty)
    expect(runCli(['check', empty]).status).toBe(1)
  })

  it('tells with --check whether the pack is up to date, and leaves it alone', () => {
    const file = levelFile('01-level.json')
    const out = path.join(folder, 'out.slatepack')
    const checkArgs = ['pack', file, '--out', out, '--check']
    expect(runCli(checkArgs).status).toBe(1)
    runCli(['pack', file, '--out', out])
    expect(runCli(checkArgs).status).toBe(0)
    const packed = readFileSync(out, 'utf8')
    levelFile('01-level.json', { title: 'Changed' })
    expect(runCli(checkArgs).status).toBe(1)
    expect(readFileSync(out, 'utf8')).toBe(packed)
  })
})

describe('levels draw', () => {
  it('draws the wall in a frame, its empty cells blank', () => {
    const { status, output } = runCli(['draw', levelFile('01-wall.json')])
    expect(status).toBe(0)
    expect(output.split('\n').slice(0, 5)).toEqual([
      'wall',
      '+------------+',
      '|1          2|',
      '|            |',
      '|  ##33      |',
    ])
    expect(output.endsWith('+------------+')).toBe(true)
  })

  it('draws every level at one size, in play order', () => {
    levelFile('02-tall.json', { rows: Array.from({ length: 9 }, () => '1...........') })
    levelFile('01-low.json')
    const pictures = runCli(['draw', folder]).output.split('\n\n')
    expect(pictures.map((picture) => picture.split('\n')[0])).toEqual(['low', 'tall'])
    expect(new Set(pictures.map((picture) => picture.split('\n').length)).size).toBe(1)
  })
})

describe('levels show', () => {
  it('counts the breakable and the solid bricks', () => {
    const out = path.join(folder, 'out.slatepack')
    runCli(['pack', levelFile('01-level.json'), '--out', out])
    expect(runCli(['show', out]).output).toContain('4 breakable and 2 solid')
  })

  it('refuses a pack changed by hand', () => {
    const out = path.join(folder, 'out.slatepack')
    runCli(['pack', levelFile('01-level.json'), '--out', out])
    writeFileSync(out, readFileSync(out, 'utf8').replace('Test level', 'Best level'))
    expect(runCli(['show', out]).status).toBe(1)
  })
})

describe('levels', () => {
  it.each([
    [[]],
    [['check']],
    [['pack', 'levels']],
    [['show']],
    [['sort', 'levels']],
    [['check', 'levels', '--fast']],
  ])('answers the wrong command line %j with its usage', (args) => {
    const { status, output } = runCli(args)
    expect(status).toBe(2)
    expect(output).toContain('levels pack PATH')
  })

  it('names a file it cannot read', () => {
    const { status, output } = runCli(['check', path.join(folder, 'missing.json')])
    expect(status).toBe(1)
    expect(output).toContain('missing.json')
  })
})
