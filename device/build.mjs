// Run node device/build.mjs after editing clip.js or the Max patch layout.
import { readFileSync, writeFileSync } from 'node:fs';

const file = name => new URL(name, import.meta.url);
const patch = JSON.parse(readFileSync(file('ClipSync.maxpat'), 'utf8'));
const { boxes, lines } = patch.patcher;
const ids = new Set(boxes.map(({ box }) => box.id));
for (const { patchline: line } of lines) {
  if (!ids.has(line.source[0]) || !ids.has(line.destination[0])) {
    throw new Error('Missing patch cord endpoint');
  }
}
const script = boxes.find(({ box }) => box.maxclass === 'v8.codebox').box;
script.code = readFileSync(file('clip.js'), 'utf8');
const json = JSON.stringify(patch, null, '\t');
writeFileSync(file('ClipSync.maxpat'), json + '\n');

// Unfrozen Max audio effect. The JS is embedded, so no sidecar is needed.
const payload = Buffer.from(json + '\0');
const header = Buffer.alloc(32);
header.write('ampf', 0);
header.writeUInt32LE(4, 4);
header.write('aaaameta', 8);
header.writeUInt32LE(4, 16);
header.write('ptch', 24);
header.writeUInt32LE(payload.length, 28);
writeFileSync(file('ClipSync.amxd'), Buffer.concat([header, payload]));
