import * as tf from '@tensorflow/tfjs';
import {load} from 'nsfwjs/core';
import {MobileNetV2Model} from 'nsfwjs/models/mobilenet_v2';
let model;
async function getModel() {
  if (!model) {
    tf.enableProdMode();
    await tf.setBackend('cpu');
    await tf.ready();
    model = await load('MobileNetV2', {modelDefinitions:[MobileNetV2Model]});
  }
  return model;
}
self.onmessage = async ({data:{id, pixels}}) => {
  let image;
  try {
    const classifier = await getModel();
    image = tf.tidy(() => tf.tensor3d(pixels, [224,224,4], 'int32').slice([0,0,0], [224,224,3]));
    const predictions = await classifier.classify(image, 5);
    self.postMessage({id,ok:true,predictions});
  } catch (_) { self.postMessage({id,ok:false}); }
  finally { image?.dispose(); pixels.fill(0); }
};
