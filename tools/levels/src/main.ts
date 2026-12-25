#!/usr/bin/env bun
import { runCli } from './cli.ts'

const { status, output } = runCli(process.argv.slice(2))
process.stdout.write(`${output}\n`)
process.exitCode = status
