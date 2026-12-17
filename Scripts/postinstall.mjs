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

assert.match(cjpm, /^\[dependencies\.jobsmediagrid\]\r?\npath\s*=\s*"\.\.\/JobsByHarmonyPackages\/jobsmediagrid"[ \t]*$/m);
const grid = await readFile(new URL('JobsByHarmonyPackages/jobsmediagrid/cjpm.toml', root), 'utf8');
assert.match(grid, /^name\s*=\s*"jobsmediagrid"\s*$/m);

const raw = 'entry/src/main/resources/rawfile/';
const sectionRoot = 'entry/src/main/cangjie/Sections/';
const regenerating = process.argv[2] === '--write-catalog';
const orderedSections = await json(sectionRoot + 'order.json');
assert(Array.isArray(orderedSections));
assert.equal(new Set(orderedSections).size, orderedSections.length, 'Duplicate Cangjie Section ID');
const catalog = await Promise.all(orderedSections.map(async id => {
  assert.match(id, /^[a-z][a-z0-9-]*$/, 'Invalid Cangjie Section ID');
  const section = await json(`${sectionRoot}${id}/catalog.json`);
  assert.equal(section.id, id, 'Section folder name must match its catalog ID');
  assert(Array.isArray(section.children) && section.children.length, `Empty Demo Section: ${id}`);
  return section;
}));
const databasePage = await readFile(new URL('entry/src/main/cangjie/mobile_database_lab.cj', root), 'utf8');
for (const symbol of ['jmdb_demo_run', 'jmdb_demo_release']) {
  assert(databasePage.includes('foreign func ' + symbol + '('), 'Missing native binding ' + symbol);
}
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
assert.equal(catalog.length, 19);
assert.equal(catalog.flatMap(group => group.children).length, 146);
visit(catalog);
assert.equal(ids.size - catalog.length, 171);
assert(catalog.find(group => group.id === 'database').children.some(item => item.id === 'JobsMobileDBDemo'));
const mobile = await json('JobsByHarmonyPackages/JobsMobileDB/oh-package.json5');
assert.equal(mobile.name, 'jobs_mobile_db');
assert.equal((await json('entry/oh-package.json5')).dependencies.jobs_mobile_db,
  'file:../JobsByHarmonyPackages/JobsMobileDB');
for (const abi of ['arm64-v8a', 'x86_64']) {
  assert(cjpm.includes('-L "../JobsByHarmonyPackages/JobsMobileDB/libs/' + abi + '" -l jmdb_demo'), 'Missing native link options for ' + abi);
  const path = 'JobsByHarmonyPackages/JobsMobileDB/libs/' + abi + '/libjmdb_demo.so';
  const so = await readFile(new URL(path, root));
  assert(so.includes('jmdb_demo_run') && so.includes('jmdb_demo_release'), path);
  assert.equal(so.subarray(0, 4).toString('hex'), '7f454c46', path);
  assert.equal(so.readUInt16LE(18), abi === 'arm64-v8a' ? 183 : 62, path);
}
assert(localizations.some(({ language, values }) => language === 'en' && values.length > 0));
for (const resource of ['jobs_logo.png', 'jobs_splash.jpg', 'websocket-chat.html', 'welcome_video.mp4', 'profile-video-preview.gif']) {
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
  '// Generated from resources/rawfile/catalog.json by Scripts/postinstall.mjs --write-catalog.',
  'package ohos_app_cangjie_entry',
  '',
  'let demoGroups: Array<DemoGroup> = [',
  groups.join(',\n'),
  ']',
  ''
].join('\n');
const generated = new URL('entry/src/main/cangjie/catalog_data.cj', root);
const resourceCatalog = new URL(raw + 'catalog.json', root);
if (regenerating) {
  const existing = await json(raw + 'catalog.json');
  if (JSON.stringify(existing) !== JSON.stringify(catalog)) {
    await writeFile(resourceCatalog, JSON.stringify(catalog, null, 2) + '\n');
  }
  await writeFile(generated, source);
} else {
  assert.deepEqual(await json(raw + 'catalog.json'), catalog, 'Update the packaged catalogs with node Scripts/postinstall.mjs --write-catalog');
  assert.equal(await readFile(generated, 'utf8'), source, 'Regenerate catalog_data.cj with node Scripts/postinstall.mjs --write-catalog');
}
console.log('HarmonyOS Cangjie postInstall verified its local packages, 171 Demo routes, translations and resources.');
