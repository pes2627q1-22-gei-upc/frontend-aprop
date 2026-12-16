import {build} from 'esbuild';
import {mkdir, readFile, writeFile} from 'node:fs/promises';
await mkdir('dist', {recursive:true});
for (const name of ['bridge','classifier_worker']) {
  await build({entryPoints:[`src/${name}.js`], outfile:`dist/${name}.js`,
    bundle:true, format:'esm', platform:'browser', target:'es2022',
    minify:true, legalComments:'linked'});
}
// All runtime dependency licences, including the bundled MobileNet weights.
const names = ['nsfwjs','@tensorflow/tfjs','@tensorflow/tfjs-core',
  '@tensorflow/tfjs-backend-cpu','@tensorflow/tfjs-backend-webgl',
  '@tensorflow/tfjs-converter','@tensorflow/tfjs-data','@tensorflow/tfjs-layers',
  'seedrandom','long','buffer','base64-js','ieee754'];
let notices = 'AProp! admin image classifier — third-party notices\n\n';
for (const name of names) {
  const root = `node_modules/${name}`;
  const pkg = JSON.parse(await readFile(`${root}/package.json`, 'utf8'));
  let license;
  for (const file of ['LICENSE','LICENSE.txt','LICENSE.md','license','license.txt']) {
    try { license = await readFile(`${root}/${file}`, 'utf8'); break; } catch (_) {}
  }
  if (!license && name === 'seedrandom') license = (await readFile(`${root}/seedrandom.js`, 'utf8')).split('*/')[0] + '*/';
  if (!license && name.startsWith('@tensorflow/')) license = await readFile('licenses/TENSORFLOW_LICENSE', 'utf8');
  if (!license) throw Error(`Missing licence: ${name}`);
  notices += `===== ${name} ${pkg.version} =====\n${license}\n\n`;
}
await writeFile('dist/THIRD_PARTY_NOTICES.txt', notices);
