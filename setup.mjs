#!/usr/bin/env node
// node setup.mjs "App name" com.you.appname path/to/page.html [path/to/icon.png]
// Fills in the name and ID and copies your page. Stops if the page would need the internet.
import fs from 'fs'; import path from 'path'; import { fileURLToPath } from 'url';
const here = path.dirname(fileURLToPath(import.meta.url)), at = (...p) => path.join(here, ...p);
const [name, id, page, icon] = process.argv.slice(2), stop = m => { console.error(m); process.exit(1); };
if (!name || !id || !page) stop('Use: node setup.mjs "App name" com.you.appname page.html [icon.png]');
if (!/^[A-Za-z][A-Za-z0-9-]*(\.[A-Za-z0-9-]+)+$/.test(id)) stop(`"${id}" is not a valid ID. Use something like com.yourname.appname.`);
const src = fs.readFileSync(page, 'utf8'), out = [...src.matchAll(/(?:src|href)\s*=\s*["'](https?:)?\/\/([^"'/]+)|url\(\s*["']?https?:\/\/([^"')/]+)|@import[^;]*https?:\/\/([^"')/]+)|fetch\(\s*["'`]https?:\/\/([^"'`/]+)/g)]
  .filter(m => !/^<a\s/i.test(src.slice(src.lastIndexOf('<', m.index), m.index))).map(m => m[2] || m[3] || m[4] || m[5]);
if (out.length) stop('This page loads things from the internet: ' + [...new Set(out)].join(', ') + '\nPut them inside the page first. The app has no internet access.');
let png; if (icon) { png = fs.readFileSync(icon); if (png.readUInt32BE(0) !== 0x89504e47 || png.readUInt32BE(16) !== 1024 || png.readUInt32BE(20) !== 1024) stop('The icon must be a PNG of 1024 x 1024.'); }
const xml = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
const edit = (f, re, to) => { const s = fs.readFileSync(at(f), 'utf8'); if (!re.test(s)) stop(f + ' looks different than expected'); fs.writeFileSync(at(f), s.replace(re, to)); };
edit('xtool.yml', /bundleID: .*/, () => 'bundleID: ' + id);
edit('Info.plist', /(CFBundleDisplayName<\/key>\s*<string>)[^<]*/, (_, a) => a + xml(name));
fs.writeFileSync(at('Sources/App/www/index.html'), src); if (png) fs.writeFileSync(at('Resources/AppIcon.png'), png);
console.log(`Ready: ${name} (${id})`);
