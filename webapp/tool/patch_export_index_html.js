#!/usr/bin/env node
/** Post-process Flutter web export: fonts for admin + disable stale service workers locally. */
const fs = require('fs');
const path = require('path');

const p = path.join(__dirname, '..', 'assets', 'export_viewer', 'index.html');
let html = fs.readFileSync(p, 'utf8');

const sw = `<script>
  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.getRegistrations().then((regs) => regs.forEach((r) => r.unregister()));
  }
</script>`;

const fonts = [
  '  <link rel="preconnect" href="https://fonts.googleapis.com">',
  '  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>',
  '  <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:ital,wght@0,400;0,500;0,600;0,700;0,800;1,400&display=swap" rel="stylesheet">',
].join('\n');

if (!html.includes('fonts.googleapis.com')) {
  html = html.replace('<title>', fonts + '\n  <title>');
}
if (!html.includes('serviceWorker.getRegistrations')) {
  html = html.replace('<script src="flutter_bootstrap.js"', sw + '\n  <script src="flutter_bootstrap.js"');
}

fs.writeFileSync(p, html);
console.log('Patched', p);