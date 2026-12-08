import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createScanner, MAX_IMAGE_BYTES} from '../src/scanner.js';
const image = () => new Response(new Uint8Array([1,2,3]), {status:200});
function fixture(options = {}) {
  const workers = [], calls = [];
  const scanner = createScanner({fetchImage:async (...args) => { calls.push(args); return image(); },
    decode:async () => new Uint8ClampedArray(224*224*4), workerFactory:() => {
      const worker = {terminate(){this.terminated=true;}, postMessage(message){this.message=message;}};
      workers.push(worker); return worker;
    }, ...options});
  return {scanner,workers,calls};
}
const tick = () => new Promise(resolve => setImmediate(resolve));
const read = async job => JSON.parse(await job.result);
test('images are fetched anonymously, model output preserved and worker reused', async () => {
  const {scanner, workers, calls} = fixture();
  const job = scanner.startScan('https://images.example.test/x.png');
  await tick();
  assert.equal(calls[0][1].credentials, 'omit');
  assert.equal(calls[0][1].mode, 'cors');
  assert.equal(calls[0][1].referrerPolicy, 'no-referrer');
  assert.equal(calls[0][1].headers, undefined);
  const predictions = [{className:'Neutral',probability:1}];
  workers[0].onmessage({data:{id:workers[0].message.id,ok:true,predictions}});
  assert.deepEqual(await read(job), {ok:true,predictions});
  const second = scanner.startScan('https://images.example.test/y.png'); await tick();
  assert.equal(workers.length,1); second.cancel(); await read(second);
});
test('CORS, HTTP, decode and oversized images never produce a safe result', async () => {
  for (const options of [
    {fetchImage:async () => {throw Error('CORS');}},
    {fetchImage:async () => new Response('', {status:403})},
    {decode:async () => {throw Error('decode');}},
    {fetchImage:async () => new Response('x', {headers:{'content-length':String(MAX_IMAGE_BYTES+1)}})},
    {fetchImage:async () => new Response(new Uint8Array(MAX_IMAGE_BYTES+1))},
  ]) {
    const {scanner,workers} = fixture(options);
    assert.deepEqual(await read(scanner.startScan('https://image.test/x')), {ok:false,error:'image_unavailable'});
    assert.equal(workers.length,0);
  }
});
test('model failure is not saved and a subsequent scan can start', async () => {
  const {scanner,workers} = fixture(); const job = scanner.startScan('https://image.test/x'); await tick();
  workers[0].onerror(); assert.deepEqual(await read(job), {ok:false,error:'model_unavailable'});
  assert.equal(workers[0].terminated,true);
  const next = scanner.startScan('https://image.test/x'); await tick(); assert.equal(workers.length,2);
  next.cancel(); await read(next);
});
test('cancellation stops running inference and removes queued work', async () => {
  const {scanner,workers,calls} = fixture();
  const a = scanner.startScan('https://image.test/a');
  const b = scanner.startScan('https://image.test/b');
  b.cancel(); await tick(); a.cancel();
  assert.deepEqual(await read(a), {ok:false,error:'cancelled'});
  assert.deepEqual(await read(b), {ok:false,error:'cancelled'});
  assert.equal(calls.length,1); assert.equal(workers[0].terminated,true);
});
test('cancellation while decoding prevents worker start', async () => {
  let finish;
  const {scanner,workers} = fixture({decode:() => new Promise(resolve => finish=resolve)});
  const job = scanner.startScan('https://image.test/a'); await tick(); job.cancel();
  finish(new Uint8ClampedArray(4)); await tick();
  assert.equal(workers.length,0); assert.equal((await read(job)).error,'cancelled');
});
test('timeout aborts fetch and resolves even when a server never answers', async () => {
  let signal;
  const {scanner} = fixture({timeoutMs:10, fetchImage:(_, options) => {signal=options.signal; return new Promise(() => {});}});
  assert.deepEqual(await read(scanner.startScan('https://image.test/x')), {ok:false,error:'timeout'});
  assert.equal(signal.aborted,true);
});
test('invalid schemes and embedded credentials are never fetched', async () => {
  const {scanner,calls} = fixture();
  for (const url of ['data:image/png,x','file:///tmp/x','https://user:pass@image.test/x']) {
    assert.equal((await read(scanner.startScan(url))).error,'image_unavailable');
  }
  assert.equal(calls.length,0);
});
