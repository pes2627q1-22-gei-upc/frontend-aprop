// TODO(DP-103): bounded, explicit scans; no cookies, bearer token or remote inference.
export const MAX_IMAGE_BYTES = 8 * 1024 * 1024;
export const SCAN_TIMEOUT_MS = 30000;
export function createScanner({fetchImage = fetch, decode = decodeImage,
  workerFactory = () => new Worker(new URL('./classifier_worker.js', import.meta.url), {type: 'module'}),
  timeoutMs = SCAN_TIMEOUT_MS} = {}) {
  const queue = [];
  let current = null, worker = null, serial = 0;
  function disposeWorker() { worker?.terminate(); worker = null; }
  function pump() {
    if (current || !queue.length) return;
    current = queue.shift();
    const job = current;
    job.timer = setTimeout(() => job.finish({ok:false, error:'timeout'}, true), timeoutMs);
    // run settles every failure through job.finish; queue pumping stays synchronous.
    void run(job);
  }
  async function run(job) {
    try {
      const url = new URL(job.url);
      if (!['http:', 'https:'].includes(url.protocol) || url.username || url.password) throw Error();
      const response = await fetchImage(url.href, {signal:job.abort.signal,
        credentials:'omit', referrerPolicy:'no-referrer', mode:'cors', cache:'no-store'});
      if (!response.ok || !response.body || Number(response.headers.get('content-length')) > MAX_IMAGE_BYTES) throw Error();
      const reader = response.body.getReader(), chunks = [];
      let size = 0;
      try {
        while (true) {
          const {done, value} = await reader.read();
          if (done) break;
          size += value.byteLength;
          if (size > MAX_IMAGE_BYTES || job.done) throw Error();
          chunks.push(value);
        }
      } finally { await reader.cancel().catch(() => {}); }
      if (!size) throw Error();
      const pixels = await decode(new Blob(chunks));
      if (job.done) return;
      job.phase = 'model';
      worker ??= workerFactory();
      worker.onmessage = ({data}) => {
        if (current !== job || data.id !== job.id) return;
        job.finish(data.ok ? {ok:true, predictions:data.predictions} :
          {ok:false, error:'model_unavailable'}, !data.ok);
      };
      worker.onerror = () => job.finish({ok:false,error:'model_unavailable'}, true);
      worker.postMessage({id:job.id, pixels}, [pixels.buffer]);
    } catch (_) {
      if (!job.done) job.finish({ok:false,error:job.phase === 'model' ? 'model_unavailable' : 'image_unavailable'}, true);
    }
  }
  return {startScan(url) {
    let resolve;
    const result = new Promise(r => resolve = r);
    const job = {id:++serial, url, done:false, phase:'image', abort:new AbortController(),
      finish(value, terminate = false) {
        if (job.done) return;
        job.done = true;
        clearTimeout(job.timer);
        job.abort.abort();
        if (current === job) {
          if (terminate) disposeWorker();
          if (worker) { worker.onmessage = null; worker.onerror = null; }
          current = null;
        } else {
          const i = queue.indexOf(job); if (i !== -1) queue.splice(i, 1);
        }
        resolve(JSON.stringify(value));
        pump();
      }};
    queue.push(job); pump();
    return {result, cancel() { job.finish({ok:false,error:'cancelled'}, true); }};
  }};
}
async function decodeImage(blob) {
  const bitmap = await createImageBitmap(blob, {resizeWidth:224,resizeHeight:224});
  try {
    const canvas = new OffscreenCanvas(224, 224);
    const context = canvas.getContext('2d', {willReadFrequently:true});
    context.drawImage(bitmap, 0, 0, 224, 224);
    return context.getImageData(0, 0, 224, 224).data;
  } finally { bitmap.close(); }
}
