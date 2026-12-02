import assert from 'node:assert/strict';
import { readFile, stat, writeFile } from 'node:fs/promises';

const root = new URL('../', import.meta.url);
const json = async (path) => JSON.parse(await readFile(new URL(path, root), 'utf8'));
const cjpm = await readFile(new URL('entry/cjpm.toml', root), 'utf8');
assert.match(cjpm, /^\[dependencies\.jobsdemocore\]\r?\npath\s*=\s*"\.\.\/JobsByHarmonyPackages\/jobsdemocore"[ \t]*$/m);
const library = await readFile(new URL('JobsByHarmonyPackages/jobsdemocore/cjpm.toml', root), 'utf8');
assert.match(library, /^name\s*=\s*"jobsdemocore"\s*$/m);

assert.match(cjpm, /jobsadvancedmessages\]\r?\npath\s*=\s*"\.\.\/JobsByHarmonyPackages\/jobsadvancedmessages"/);
const messages = await readFile(new URL('JobsByHarmonyPackages/jobsadvancedmessages/cjpm.toml', root), 'utf8');
assert.match(messages, /^name\s*=\s*"jobsadvancedmessages"\s*$/m);

const raw = 'entry/src/main/resources/rawfile/';
const catalog = await json(raw + 'catalog.json');
const localizations = await json(raw + 'catalog-localizations.json');
const ids = new Set();
function visit(items) {
  for (const item of items) {
    assert.equal(typeof item.id, 'string');
    assert.equal(typeof item.title, 'string');
    assert(!ids.has(item.id), item.id);
    ids.add(item.id);
    if (item.children) visit(item.children);
  }
}
assert.equal(catalog.length, 18);
assert.equal(catalog.flatMap(group => group.children).length, 143);
visit(catalog);
assert.equal(ids.size - catalog.length, 168);
assert(localizations.some(({ language, values }) => language === 'en' && values.length > 0));
for (const resource of ['jobs_logo.png', 'jobs_splash.jpg', 'websocket-chat.html']) {
  assert((await stat(new URL(raw + resource, root))).size > 0, resource);
}

function literal(value) {
  assert(!value.includes('${'), 'Catalog string contains Cangjie interpolation syntax');
  return JSON.stringify(value);
}

function items(entries, depth) {
  if (!entries.length) return '[]';
  const indent = '  '.repeat(depth);
  const rows = entries.map(({ id, title, subtitle, children = [] }) =>
    `${indent}  DemoItem(${literal(id)}, ${literal(title)}, ${literal(subtitle ?? '')}, ${items(children, depth + 1)})`
  );
  return `[\n${rows.join(',\n')}\n${indent}]`;
}

const groups = catalog.map(({ id, title, children }) =>
  `  DemoGroup(${literal(id)}, ${literal(title)}, ${items(children, 1)})`
);
const source = [
  '// Generated from resources/rawfile/catalog.json by Tools/postinstall.mjs --write-catalog.',
  'package ohos_app_cangjie_entry',
  '',
  'let demoGroups: Array<DemoGroup> = [',
  groups.join(',\n'),
  ']',
  ''
].join('\n');
const generated = new URL('entry/src/main/cangjie/catalog_data.cj', root);
if (process.argv[2] === '--write-catalog') {
  await writeFile(generated, source);
} else {
  assert.equal(await readFile(generated, 'utf8'), source, 'Regenerate catalog_data.cj with node Tools/postinstall.mjs --write-catalog');
}
console.log('HarmonyOS Cangjie postInstall verified its local package, 168 Demo routes, translations and resources.');
