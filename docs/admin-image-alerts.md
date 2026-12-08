# Alertes d’imatges — #331 / US #307

El panell admin mostra les activitats no oficials pendents amb alertes automàtiques,
ordenades pel servidor, i una segona cua «Imatges pendents». Aquesta segona consulta
permet detectar contingut que encara no té cap alerta. Ambdues cues són paginades;
obrir una fitxa i tornar conserva la cua. Aprovar/Retirar reutilitza la fitxa de #337,
amb R14, confirmació i motiu. Cap probabilitat provoca una retirada automàtica.

## Contracte real

Consultat en `api-aprop` a `origin/feature/content-moderation-328-330@d02d504`:

- `GET /admin/events/unofficial?status=Pending&flagged=true&pageNum=0&pageSize=20`:
  alertes de text o imatge, en l’ordre de risc del servidor.
- Mateixa ruta amb `image-scanned=false` i sense `flagged`: imatges pendents.
- `POST /admin/events/{id}/image-scan`: `{image: URL exacta, predictions: [{class-name,
  probability}, …]}`. S’envien les cinc classes Drawing/Hentai/Neutral/Porn/Sexy.
  La resposta és un `UnofficialEvent` complet amb `image-scanned`, `image-warning`,
  `image-warning-label`, `image-risk-score` i `image-scanned-at`.
- La classificació/llindar és del servidor. El frontend comprova identitat, URL i
  confirmació d’anàlisi; no interpreta probabilitats com una decisió moderadora.
- 409 indica canvi de portada o estat: actualitzar abans de repetir. Un desament
  ambigu també requereix actualitzar, sense repetir automàticament el POST.
- 401/403 de sessió/rol tanquen el contingut privilegiat; el 403 d’activitat pròpia
  es tracta com R14, sense confondre’l amb pèrdua de permisos.

L’absència dels camps d’anàlisi significa desconegut, mai «segur». Un servidor antic
que ignori el filtre d’imatges es detecta per la resposta. Sense el desplegament de
#328/#330 no es presenta una integració real com a completada.

## Arquitectura i recursos

Models i contractes purs a `features/admin/`. `AdminImageScanViewModel` coordina
l’adaptador local cancel·lable i `AdminImageScansRepository`. El repositori HTTP
reutilitza `AdminModerationApi`. Els serveis s’injecten a `app/admin/`; no es modifica
el catàleg ni el backend. `AdminBacklogViewModel` conserva la paginació del servidor.

`tool/admin_image_scan/` fixa NSFWJS 4.4.0, TensorFlow.js 4.22.0, esbuild 0.28.2 i
Playwright 1.65.2 amb lockfile. MobileNetV2 i els pesos estan incorporats al worker,
servits pel mateix panell. La inferència usa CPU en un Web Worker, sense bloquejar
el fil de Flutter. Es reutilitza el model; cancel·lar una inferència termina el worker.
No s’envien imatges a cap classificador remot ni es persisteixen al navegador.

L’adaptador web usa `dart:js_interop`, amb implementació no disponible per a natiu.
El bridge rep només URL; descarrega sense cookies, token, memòria cau ni referrer.
Redueix a 224×224 abans de transferir els píxels al worker. El buffer s’allibera
quan acaba. Una fallada CORS, de descodificació, del model o per temps excedit deixa
la imatge pendent i no envia cap resultat al servidor.

Imatges sense analitzar o amb alerta s’oculten amb desenfocament reversible, també
al detall del Backlog/Usuaris. Mostrar/Ocultar és una decisió local del moderador,
no canvia cap flag. Canviar la URL o rebre un nou resultat torna a ocultar la imatge.

## Construcció i prova

Node 22.13.0 i npm 10/11 (motor declarat per NSFWJS):

```bash
cd tool/admin_image_scan
npm ci --ignore-scripts
npm test
npm run build
npm run smoke       # Chrome local a macOS; CHROME_BIN permet indicar-ne un altre
cd ../..
FLUTTER_BIN=../.tools/flutter/bin/flutter sh tool/build_admin_web.sh --base-href=/admin/
python3 -m http.server 8080 --directory build
```

Obrir `http://localhost:8080/admin/`. Configurar Firebase/API seguint `admin-web.md`.
Els recursos del classificador es copien exclusivament a `build/admin/admin_image_scan/`;
no entren a `build/web`, als assets Flutter ni a l’APK. El `flutter run` estàndard
usa l’host mòbil i no inclou aquests scripts: per provar l’anàlisi cal l’host admin.
Els bundles i avisos de llicència es versionen i la CI en comprova la reproductibilitat.
No cal Node per servir el panell ja construït.

La prova de navegador executa també l’adaptador Dart compilat (pont JS real),
usa una imatge geomètrica generada, el model real i un servidor
local, comprova cinc classes i absència de peticions externes. No autentica comptes
ni desa flags reals. Les proves Dart cobreixen contracte, errors, cancel·lació,
sessió, permisos, estats, navegació, blur i 320 px/text doble en ca/es/en i clar/fosc.

## Validació pendent amb l’equip (DP-103)

- Fusionar/desplegar #328/#330 i les dependències admin amb un moderador de prova.
- Servir els fitxers JS com a JavaScript i permetre workers del mateix origen en CSP.
  No usar un CDN extern per al model.
- Les portades han de permetre lectura CORS anònima des del domini admin. La UI no
  intenta saltar CORS ni adjunta tokens de Firebase a dominis d’imatges.
- Validar els límits provisionals de 8 MiB/30 s i la presentació sense mockup admin
  aprovat. S’analitza explícitament una imatge alhora; no hi ha escaneig massiu ocult.
- L’alerta és un senyal probabilístic, no determina legalitat. Revisió humana abans
  d’aprovar/retirar; el resultat no identifica menors ni altres propietats personals.

Fonts tècniques: [NSFWJS](https://github.com/infinitered/nsfwjs),
[interop web de Dart](https://dart.dev/interop/js-interop),
[llicència TensorFlow.js](https://github.com/tensorflow/tfjs/blob/master/LICENSE).


Verificació local de #331: 1564 proves Flutter (40 noves), 7 proves JS, adaptador
Dart compilat i model real a Chrome, format/anàlisi nets i compilacions APK/webs
correctes. Revisió tècnica independent i de seguretat sense bloquejants; la validació
real del desplegament i la revisió humana continuen pendents.


## Resolució de PR #124 i correcció de CI

La combinació amb `develop@6df81f4` conserva #322 (protecció de sessió), #323
(retirada), #337 i #340, amb els textos i decisions dels dos pares.

Els tres avisos del Quality Gate original es corregeixen sense desactivar regles:

- La instal·lació del navegador a CI usa `node node_modules/playwright/cli.js install
  --with-deps chromium`. Executa Playwright 1.65.2 instal·lat per `npm ci --ignore-scripts`
  i fixat al lockfile, sense resolució ni instal·lació implícita de paquets amb `npx`.
- `pump` marca `void run(job)` com a tasca en segon pla intencionada. `run` ja captura
  els errors i completa la tasca amb `job.finish`; no es canvia la gestió de fallades,
  cancel·lació o temps límit ni se suprimeix cap avís del classificador.

El resultat del Quality Gate de GitHub s’ha de tornar a comprovar després de publicar
la resolució. Les comprovacions locals no substitueixen aquesta nova execució remota.


Verificació local de la resolució: **1657 proves Flutter amb cobertura**, 7 proves JS,
smoke Chrome amb model i adaptador Dart compilat reals, format/anàlisi nets i
compilacions APK/webs correctes. Revisió tècnica i de seguretat independents sense
bloquejants. Publicació de la resolució i nova execució de CI/Sonar pendents.
