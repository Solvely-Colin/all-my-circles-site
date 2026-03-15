import { spawn } from 'node:child_process'
import { readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs'
import { basename, join } from 'node:path'

const args = process.argv.slice(2).filter((arg) => arg !== '--' && arg !== '--runInBand')
const filters = args.filter((arg) => !arg.startsWith('-'))
const testDir = join(process.cwd(), 'src', '__tests__')

function normalizeFilter(value) {
  return basename(value)
    .replace(/\.(contract|integration)\.tsx$/, '')
    .replace(/\.test\.(js|tsx)$/, '')
    .replace(/\.(js|tsx)$/, '')
}

const normalizedFilters = filters.map(normalizeFilter)
const candidateFiles = readdirSync(testDir)
  .filter((file) => (
    file.endsWith('.test.js') ||
    file.endsWith('.test.tsx') ||
    file.endsWith('.contract.tsx') ||
    file.endsWith('.integration.tsx')
  ))
  .filter((file) => {
    if (normalizedFilters.length === 0) {
      return true
    }

    const normalized = normalizeFilter(file)
    return normalizedFilters.some((filter) => normalized.includes(filter) || filter.includes(normalized))
  })

const generatedFiles = []
const files = candidateFiles.map((file) => {
  if (file.endsWith('.test.js')) {
    return join('src', '__tests__', file)
  }

  const sourcePath = join(testDir, file)
  const generatedName = `.__tmp__.${file.replace(/\.(tsx|ts)$/, '.mjs')}`
  const generatedPath = join(testDir, generatedName)
  writeFileSync(generatedPath, readFileSync(sourcePath, 'utf8'))
  generatedFiles.push(generatedPath)
  return join('src', '__tests__', generatedName)
})

if (files.length === 0) {
  console.error(`Could not find '${filters.join(', ')}'`)
  process.exit(1)
}

function cleanupGeneratedFiles() {
  for (const file of generatedFiles) {
    rmSync(file, { force: true })
  }
}

const child = spawn(process.execPath, ['--test', ...files], {
  stdio: 'inherit',
  cwd: process.cwd()
})

child.on('exit', (code, signal) => {
  cleanupGeneratedFiles()
  if (signal) {
    process.kill(process.pid, signal)
    return
  }
  process.exit(code ?? 1)
})

for (const signal of ['SIGINT', 'SIGTERM']) {
  process.on(signal, () => {
    cleanupGeneratedFiles()
    child.kill(signal)
  })
}
