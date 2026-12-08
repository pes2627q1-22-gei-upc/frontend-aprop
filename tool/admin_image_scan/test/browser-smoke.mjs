// Real MobileNet inference, without Firebase, backend writes or remote classifier.
import {createServer} from 'node:http';
import {readFile} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
import {chromium} from 'playwright';
import assert from 'node:assert/strict';
const root = new URL('../dist/', import.meta.url);
const server = createServer(async (req,res) => {
  try {
    if (req.url === '/') { res.setHeader('content-type','text/html'); return res.end('<script type="module" src="/admin/admin_image_scan/bridge.js"></script>'); }
    if (req.url === '/dart_adapter.js' && process.env.DART_ADAPTER_JS) { res.setHeader('content-type','text/javascript'); return res.end(await readFile(process.env.DART_ADAPTER_JS)); }
    if (req.url === '/neutral.png') { res.setHeader('content-type','image/png'); return res.end(await readFile(fileURLToPath(new URL('../test/neutral.png', import.meta.url)))); }
    const name = req.url.split('/').at(-1);
    if (!['bridge.js','classifier_worker.js'].includes(name)) {res.writeHead(404); return res.end();}
    res.setHeader('content-type','text/javascript'); res.end(await readFile(new URL(name,root)));
  } catch (_) {res.writeHead(500); res.end();}
});
await new Promise(r => server.listen(0,'127.0.0.1',r));
const origin = `http://127.0.0.1:${server.address().port}`;
const browser = await chromium.launch({executablePath:process.env.CHROME_BIN || (process.platform === 'darwin' ? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' : undefined),headless:true});
try {
  const page = await browser.newPage();
  const network = [], errors = [];
  page.context().on('request',req => network.push(req.url()));
  page.on('pageerror',error => errors.push(error.message));
  await page.goto(origin);
  await page.waitForFunction(() => !!globalThis.apropImageScanner);
  const result = await page.evaluate(async () => JSON.parse(await apropImageScanner.startScan(`${location.origin}/neutral.png`).result));
  assert.equal(result.ok,true,JSON.stringify(result));
  assert.equal(result.predictions.length,5);
  assert.deepEqual(new Set(result.predictions.map(p => p.className)),new Set(['Drawing','Hentai','Neutral','Porn','Sexy']));
  assert.ok(result.predictions.every(p => Number.isFinite(p.probability) && p.probability >= 0 && p.probability <= 1));
  assert.ok(network.every(url => url.startsWith(origin)),JSON.stringify(network));
  assert.deepEqual(errors,[]);
  if (process.env.DART_ADAPTER_JS) {
    await page.addScriptTag({url:`${origin}/dart_adapter.js`});
    await page.waitForFunction(() => !!globalThis.apropInteropSmoke, {timeout:30000});
    const dart = JSON.parse(await page.evaluate(() => apropInteropSmoke));
    assert.equal(dart.ok,true,JSON.stringify(dart));
    assert.equal(dart.classes.length,5);
    console.log('Compiled Dart adapter integration passed.');
  }
  console.log('Real local-model inference passed; five classes, no external requests; nested admin asset path works.');
} finally { await browser.close(); await new Promise(r => server.close(r)); }
