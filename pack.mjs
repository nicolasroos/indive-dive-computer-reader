// Puts reader/out/reader.js into the app's code. After reader/build.sh: node reader/pack.mjs
import { readFileSync, writeFileSync } from 'node:fs'; import { createHash } from 'node:crypto'; import { gzipSync } from 'node:zlib';
const at = (p) => new URL(p, import.meta.url), js = readFileSync(at('./out/reader.js'), 'utf8');
if (/<\/script/i.test(js)) throw new Error('the reader would close its own script tag');
writeFileSync(at('../src/ble/reader.gen.ts'), `/* Made by reader/pack.mjs from reader/build.sh: libdivecomputer (LGPL 2.1 or later) and reader/glue.c. sha256 ${createHash('sha256').update(js).digest('hex')}, ${readFileSync(at('./out/emcc.txt'), 'utf8').trim()} */\n/* eslint-disable */\nexport const READER_GZ: string = '${gzipSync(js, { level: 9 }).toString('base64')}';\n`);
