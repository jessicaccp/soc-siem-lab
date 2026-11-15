// Prints dos dashboards da semana 5 (T30, T31).
//
// Requer Node, playwright-core e um Chromium do Playwright:
//   npm i playwright-core && npx playwright install chromium
// Variaveis: PW_CORE (modulo), CHROMIUM (executavel), OUT (diretorio de saida),
// DASHBOARD_URL (padrao https://localhost), DASHBOARD_USER, DASHBOARD_PASSWORD.
'use strict';
const { chromium } = require(process.env.PW_CORE || 'playwright-core');
const OUT = process.env.OUT || 'assets/prints/week-05';
const BASE = process.env.DASHBOARD_URL || 'https://localhost';
const USER = process.env.DASHBOARD_USER || 'admin';
const PASS = process.env.DASHBOARD_PASSWORD || 'SecretPassword';
const EXEC = process.env.CHROMIUM || undefined;
const TIME = '?_g=(time:(from:now-7d,to:now))';

const VIEWS = [
  ['01-home', `${BASE}/app/wz-home#/overview`, ['AGENTS']],
  ['02-security-events', `${BASE}/app/threat-hunting`, ['Threat']],
  ['03-integrity-monitoring', `${BASE}/app/file-integrity-monitoring`, ['Integrity']],
  ['04-mitre-attack', `${BASE}/app/mitre-attack`, ['MITRE']],
  ['05-vis-alertas-severidade', `${BASE}/app/visualize#/edit/soc-alertas-severidade${TIME}`, ['severidade']],
  ['06-vis-top-ips-origem', `${BASE}/app/visualize#/edit/soc-top-ips-origem${TIME}`, ['IPs']],
  ['07-vis-eventos-por-agente', `${BASE}/app/visualize#/edit/soc-eventos-por-agente${TIME}`, ['agente']],
  ['08-vis-linha-do-tempo', `${BASE}/app/visualize#/edit/soc-linha-do-tempo${TIME}`, ['tempo']],
  ['09-dashboard-soc', `${BASE}/app/dashboards#/view/soc-projeto${TIME}`, ['SOC: Projeto']],
];

(async () => {
  const browser = await chromium.launch({ executablePath: EXEC, args: ['--no-sandbox', '--disable-dev-shm-usage'] });
  const ctx = await browser.newContext({ ignoreHTTPSErrors: true, viewport: { width: 1680, height: 1050 } });
  const page = await ctx.newPage();
  page.setDefaultTimeout(90000);
  await page.goto(`${BASE}/app/login`, { waitUntil: 'domcontentloaded' });
  await page.waitForTimeout(4000);
  await page.fill('[data-test-subj="user-name"]', USER);
  await page.fill('[data-test-subj="password"]', PASS);
  await page.click('[data-test-subj="submit"]');
  await page.waitForTimeout(18000);

  for (const [name, url, words] of VIEWS) {
    await page.goto('about:blank');
    await page.goto(url, { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(18000);
    const text = (await page.evaluate(() => document.body.innerText)).replace(/\s+/g, ' ');
    const missing = words.filter((w) => !text.includes(w));
    await page.screenshot({ path: `${OUT}/${name}.png` });
    console.log(`${name} | ${missing.length ? 'FALTOU: ' + missing.join(',') : 'ok'}`);
  }
  await browser.close();
})();
