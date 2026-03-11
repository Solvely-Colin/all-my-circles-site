import { spawn } from 'node:child_process'
import { readdirSync } from 'node:fs'
import { join } from 'node:path'

const args = process.argv.slice(2).filter((arg) => arg !== '--' && arg !== '--runInBand')
const filters = args.filter((arg) => !arg.startsWith('-'))
const testDir = join(process.cwd(), 'src', '__tests__')
const files = readdirSync(testDir)
  .filter((file) => file.endsWith('.test.js') || file.endsWith('.test.tsx'))
  .filter((file) => filters.length === 0 || filters.some((filter) => file.includes(filter)))
  .map((file) => join('src', '__tests__', file))

if (files.length === 0) {
  console.error(`Could not find '${filters.join(', ')}'`)
  process.exit(1)
}

const child = spawn(process.execPath, ['--test', ...files], {
  stdio: 'inherit',
  cwd: process.cwd()
})

child.on('exit', (code, signal) => {
  if (signal) {
    process.kill(process.pid, signal)
    return
  }
  process.exit(code ?? 1)
})
