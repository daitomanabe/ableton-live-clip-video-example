// Copyright (c) 2026 Daito Manabe
// One fixed OSC message, one local browser page. No access to the Live Set.
import { createSocket } from 'node:dgram'
import { createServer } from 'node:http'
import { readFileSync } from 'node:fs'

const host = '127.0.0.1'
const demo = process.argv.includes('--demo')
const page = readFileSync(new URL('index.html', import.meta.url))
const viewers = new Set()

function send(slot, queued, phase) {
  const data = JSON.stringify({ slot, queued, phase, demo })
  for (const viewer of viewers) viewer.write('data: ' + data + '\n\n')
}

if (demo) {
  // Two four-second loops. Cue the next row during the final second.
  const start = performance.now()
  setInterval(() => {
    const loops = (performance.now() - start) / 4000
    const slot = Math.floor(loops) % 2
    send(slot, loops % 1 >= 0.75 ? 1 - slot : -1, loops % 1)
  }, 40)
} else {
  const udp = createSocket('udp4')
  // OSC strings include a NUL and padding to a multiple of four bytes.
  const header = Buffer.from('/clip\0\0\0,iii\0\0\0\0')
  udp.on('message', bytes => {
    if (bytes.length !== 28 || !bytes.subarray(0, 16).equals(header)) return
    const slot = bytes.readInt32BE(16)
    const queued = bytes.readInt32BE(20)
    const progress = bytes.readInt32BE(24)
    if (slot < -1 || queued < -1 || progress < 0 || progress >= 1e6) return
    send(slot, queued, progress / 1e6)
  })
  udp.bind(58136, host, () => console.log('Listening for OSC on 127.0.0.1:58136'))
}

createServer((req, res) => {
  if (req.headers.host !== host + ':58137' || req.method !== 'GET') {
    res.writeHead(403).end()
    return
  }
  res.setHeader('Cache-Control', 'no-store')
  if (req.url === '/') {
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' }).end(page)
  } else if (req.url === '/events') {
    res.writeHead(200, { 'Content-Type': 'text/event-stream' })
    res.write(': connected\n\n')
    viewers.add(res)
    res.on('close', () => viewers.delete(res))
  } else res.writeHead(404).end()
}).listen(58137, host, () => console.log(demo ? 'Demo' : 'Live', 'http://127.0.0.1:58137/'))
