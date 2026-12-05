import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';

const pagesDir = path.resolve('src/pages');

function readPage(name) {
  return fs.readFileSync(path.join(pagesDir, name), 'utf8');
}

test('Paginated admin pages include Previous/Next pagination and error states', () => {
  for (const file of ['RefundsManager.jsx', 'SafetyCenter.jsx', 'AuditLogsViewer.jsx']) {
    const src = readPage(file);
    assert.match(src, /isError/, `${file} should handle query isError state`);
    assert.match(src, /Previous/, `${file} should render Previous pagination button`);
    assert.match(src, /Next/, `${file} should render Next pagination button`);
    assert.match(src, /setPage/, `${file} should update page state`);
  }
});

test('Admin pages do not hardcode legacy render.com socket URL or fake revenue/stats fallbacks', () => {
  const medicalOps = readPage('MedicalOpsCenter.jsx');
  assert.doesNotMatch(medicalOps, /mental-health-backend-5mt2\.onrender\.com/);
  assert.doesNotMatch(medicalOps, /today:\s*45/);

  const founderOs = readPage('FounderOS.jsx');
  assert.doesNotMatch(founderOs, /mental-health-backend-5mt2\.onrender\.com/);
  assert.doesNotMatch(founderOs, /amount:\s*1200/);

  const revenue = readPage('RevenueAnalytics.jsx');
  assert.doesNotMatch(revenue, />0%<\/div>/);

  const emotion = readPage('EmotionalIntelligence.jsx');
  assert.doesNotMatch(emotion, /76\.4/);
  assert.match(emotion, /isError/);

  const contentHub = readPage('ContentHub.jsx');
  assert.doesNotMatch(contentHub, /12,450/);
  assert.match(contentHub, /isError/);
});

test('Read-only/pending admin modules clearly disable unimplemented write actions', () => {
  const roles = readPage('RoleManagement.jsx');
  assert.match(roles, /Read-Only/i);
  assert.doesNotMatch(roles, /users:\s*2/);

  const broadcast = readPage('BroadcastCenter.jsx');
  assert.match(broadcast, /isError/);
  assert.match(broadcast, /disabled/);
});
