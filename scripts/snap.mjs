import { chromium } from 'playwright';
import { mkdirSync, appendFileSync, existsSync, writeFileSync } from 'fs';

const label = process.argv[2] || 'wip';
const now = new Date();
const stamp = now.toISOString().slice(0, 16).replace('T', '_').replace(':', '');
const dir = `docs/screenshots/${stamp}_${label}`;
mkdirSync(dir, { recursive: true });

const BASE = process.env.SNAP_BASE || 'http://localhost:5173';
const routes = [
  ['cover', '/'],
  ['create', '/create?demo=1'],
  ['respond', '/respond?demo=1'],
  ['waiting', '/waiting?demo=1'],
  ['decide', '/decide?demo=1'],
  ['confirmed', '/confirmed?demo=1'],
];
const viewports = [
  ['mobile', { width: 390, height: 844 }],
  ['desktop', { width: 1280, height: 800 }],
];

const browser = await chromium.launch();
for (const [vpName, vp] of viewports) {
  const page = await browser.newPage({ viewport: vp });
  for (const [name, path] of routes) {
    try {
      await page.goto(BASE + path, { waitUntil: 'networkidle' });
      await page.waitForTimeout(500);
      await page.screenshot({ path: `${dir}/${vpName}_${name}.png`, fullPage: true });
      console.log(`✓ ${vpName}/${name}`);
    } catch {
      console.log(`✗ ${vpName}/${name} (라우트 없음 — 스킵)`);
    }
  }
  await page.close();
}
await browser.close();

// 갤러리 md에 행 추가 (모바일 기준 비교용)
const gallery = 'docs/screenshots/GALLERY.md';
if (!existsSync(gallery)) {
  writeFileSync(gallery,
    '# 화면 변천사\n\n| 시점 | cover | create | respond | waiting | decide | confirmed |\n|---|---|---|---|---|---|---|\n');
}
const rel = `${stamp}_${label}`;
const cells = routes.map(([n]) => `![](${rel}/mobile_${n}.png)`).join(' | ');
appendFileSync(gallery, `| ${label}<br>${stamp} | ${cells} |\n`);
console.log(`\n📸 ${dir} 저장 완료, GALLERY.md 갱신됨`);
