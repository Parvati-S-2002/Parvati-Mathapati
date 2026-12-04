import { cp, mkdir, readFile, writeFile, access } from 'node:fs/promises';
import path from 'node:path';
import process from 'node:process';

function parseArgs(argv) {
  const values = {};
  for (let index = 0; index < argv.length; index += 1) {
    const key = argv[index];
    if (!key.startsWith('--')) throw new Error(`Unexpected argument: ${key}`);
    const value = argv[index + 1];
    if (!value || value.startsWith('--')) throw new Error(`Missing value for ${key}`);
    values[key.slice(2)] = value;
    index += 1;
  }
  return values;
}

function json(value) {
  return `${JSON.stringify(value, null, 2)}\n`;
}

async function exists(target) {
  try {
    await access(target);
    return true;
  } catch {
    return false;
  }
}

const args = parseArgs(process.argv.slice(2));
if (!args.project || !args.name) {
  console.error('Usage: node scripts/init-design-project.mjs --project <project-root> --name "<project name>"');
  process.exit(2);
}

const projectRoot = path.resolve(args.project);
const designRoot = path.join(projectRoot, 'design');
if (await exists(designRoot)) {
  console.error(`Refusing to overwrite existing design artifacts: ${designRoot}`);
  process.exit(1);
}

const skillRoot = path.resolve(import.meta.dirname, '..');
const starterRoot = path.join(skillRoot, 'assets', 'prototype-starter');
const prototypeRoot = path.join(designRoot, 'prototype');

await mkdir(path.join(designRoot, 'brand'), { recursive: true });
await mkdir(path.join(designRoot, 'history'), { recursive: true });
await cp(starterRoot, prototypeRoot, { recursive: true });

const indexPath = path.join(prototypeRoot, 'index.html');
const index = await readFile(indexPath, 'utf8');
await writeFile(indexPath, index.replaceAll('{{PROJECT_NAME}}', args.name), 'utf8');

await writeFile(path.join(designRoot, 'design-system.json'), json({
  schemaVersion: 1,
  projectName: args.name,
  status: 'unconfigured',
  themes: [],
  colors: {
    primary: null,
    primaryStrong: null,
    secondary: null,
    accent: null,
    background: null,
    surface: null,
    surfaceSubtle: null,
    border: null,
    text: null,
    muted: null,
    success: null,
    warning: null,
    danger: null,
    info: null
  },
  typography: {
    display: null,
    body: null,
    mono: null
  },
  spacing: {},
  radius: {},
  shadows: {},
  breakpoints: { mobile: 640, tablet: 960, desktop: 1280 }
}), 'utf8');

await writeFile(path.join(designRoot, 'pages.json'), json({
  schemaVersion: 1,
  designScope: { selectedPageIds: [] },
  pages: [
    { id: 'home', label: 'Home', route: 'home', status: 'planned', version: 0, showInNavigation: true, roles: [], connectsTo: [] }
  ]
}), 'utf8');

await writeFile(path.join(designRoot, 'approvals.json'), json({ schemaVersion: 1, approvals: [] }), 'utf8');
await writeFile(path.join(designRoot, 'design-decisions.md'), `# Design Decisions\n\n## ${new Date().toISOString().slice(0, 10)} — Initial scaffold\n\n- Status: Unconfigured; no visual direction, page, or design-system approval has been inferred.\n- Brand: Awaiting user answers and optional logo analysis.\n- Next: Record requirements, configure tokens, replace the neutral scaffold, and present the first major page for explicit approval.\n`, 'utf8');
await writeFile(path.join(designRoot, 'history', 'feedback.md'), '# Design Feedback History\n\nNo feedback recorded yet.\n', 'utf8');

console.log(`Created design workspace at ${designRoot}`);
console.log(`Preview with: node "${path.join(skillRoot, 'scripts', 'serve-preview.mjs')}" --dir "${designRoot}" --path /prototype/`);

