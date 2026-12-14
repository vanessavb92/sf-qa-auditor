import { chromium } from 'playwright';
import { execSync } from 'node:child_process';
import fs from 'node:fs';

const ORG_ALIAS = 'sf-qa-dev';
const OUT_DIR = 'audits/CARD-003-case-validation';
const IMG_PATH = `${OUT_DIR}/evidencia-erro.png`;
const REPORT_PATH = `${OUT_DIR}/bug-report.md`;

fs.mkdirSync(OUT_DIR, { recursive: true });

console.log('[1/5] Gerando URL autenticada da org via Salesforce CLI...');
const orgInfo = JSON.parse(
  execSync(
    `sf org open --target-org ${ORG_ALIAS} --path /lightning/o/Case/new --url-only --json`,
    { encoding: 'utf8' }
  )
);

console.log('[2/5] Abrindo Salesforce na metade direita da tela...');
const browser = await chromium.launch({
  headless: false,
  slowMo: 700,
  args: ['--window-position=960,0', '--window-size=960,1040'],
});

const context = await browser.newContext({ viewport: null });
const page = await context.newPage();

try {
  await page.goto(orgInfo.result.url, { waitUntil: 'domcontentloaded' });

  console.log('[3/5] Preenchendo Status = Fechado e Origem = Web (sem Motivo)...');
  const saveBtn = page.locator('button[name="SaveEdit"]');
  await saveBtn.waitFor({ state: 'visible', timeout: 30000 });

  await page.getByRole('combobox', { name: /Status/i }).click();
  await page.getByRole('option', { name: /Fechado|Closed/i }).click();

  await page.getByRole('combobox', { name: /Origem do caso|Case Origin/i }).click();
  await page.getByRole('option', { name: /^Web$/i }).click();

  console.log('[4/5] Clicando em Salvar para acionar Require_Reason_On_Close...');
  await saveBtn.click();

  const errorLocator = page
    .locator(
      'records-record-edit-error, .slds-popover_error, .errorsList, .pageLevelErrors, .forceToastMessage[data-key="error"]'
    )
    .first();

  await errorLocator.waitFor({ state: 'visible', timeout: 10000 });
  const errorText = (await errorLocator.innerText()).trim();

  console.log('[5/5] Erro detectado! Salvando print e gerando bug-report.md...');
  await page.screenshot({ path: IMG_PATH, fullPage: true });

  const report = [
    '# Evidência de Erro — Salesforce (`Case`)',
    '',
    `- **Org:** \`${ORG_ALIAS}\``,
    `- **Data:** ${new Date().toISOString()}`,
    `- **URL:** ${page.url()}`,
    `- **Regra acionada:** \`Require_Reason_On_Close\``,
    '- **Erro capturado na tela:**',
    '```text',
    errorText,
    '```',
    '- **Evidência visual:** ![Print do erro](./evidencia-erro.png)',
  ].join('\n');

  fs.writeFileSync(REPORT_PATH, report, 'utf8');
  console.log(`Concluído! Print: ${IMG_PATH} | Relatório: ${REPORT_PATH}`);

  // Pausa de 3s para visualizar o erro na tela antes de fechar
  await page.waitForTimeout(3000);
} catch (err) {
  const debugImg = `${OUT_DIR}/evidencia-debug.png`;
  await page.screenshot({ path: debugImg, fullPage: true }).catch(() => {});
  console.error(`Falha na execução: ${err.message}`);
  console.error(`Print de diagnóstico salvo em: ${debugImg}`);
} finally {
  await browser.close();
}