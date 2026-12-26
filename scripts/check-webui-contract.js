#!/usr/bin/env node
/**
 * WebUI → shell 命令契约：app.js 中出现的每个字面量命令，必须在 hostkeeper.sh dispatch() 有分支；
 * 防止改 UI 调用名或删 dispatch 分支时静默落到 unknown_command。
 */
'use strict'
const fs = require('fs')
const path = require('path')
const ROOT = path.resolve(__dirname, '..')
const app = fs.readFileSync(path.join(ROOT, 'webroot/app.js'), 'utf8')
const shell = fs.readFileSync(path.join(ROOT, 'hostkeeper.sh'), 'utf8')

const commands = new Set()
for (const re of [/apiTimeout\('([a-z][a-z0-9-]*)'/g, /api\('([a-z][a-z0-9-]*)'/g, /startJob\([^,]+,\s*'([a-z][a-z0-9-]*)'/g]) {
  let m
  while ((m = re.exec(app))) commands.add(m[1])
}
const start = shell.indexOf('dispatch() {')
if (start < 0) { console.error('FAIL dispatch() not found'); process.exit(1) }
const end = shell.indexOf('\n}', start)
const body = shell.slice(start, end)
const routes = new Set()
for (const line of body.split('\n')) {
  const m = /^\s{4}([a-z][a-z0-9|-]*(?:\s*\|\s*[a-z][a-z0-9-]*)*)\)\s/.exec(line)
  if (!m) continue
  for (const name of m[1].split('|')) routes.add(name.trim())
}
const missing = [...commands].sort().filter(c => !routes.has(c))
console.log(`[webui-contract] UI literal commands=${commands.size}, shell routes=${routes.size}`)
if (missing.length) {
  console.error(`FAIL UI commands missing in shell dispatch: ${missing.join(', ')}`)
  process.exit(1)
}
console.log('OK all UI literal commands routed by hostkeeper.sh dispatch()')
