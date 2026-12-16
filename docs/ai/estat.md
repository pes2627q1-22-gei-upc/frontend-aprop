# Estat viu

> Llegir a l’inici; detalls a les guies de cada funcionalitat.

## Resolució de conflictes · Issue #376 (2026-12-16)

- A `feature/fix-376-settings-language-sync`, integrat `origin/develop@7a7b549`
  sense commit automàtic. Es conserven els registres de les dues branques.
- ViewModel: idioma fora del bloqueig global, errors independents, antelació
  d'avisos i guards d'exportació/sincronització automàtica de Calendar conservats.
- Repositori: cua de Settings conservada; guardat d'antelació incorporat al
  mateix torn serialitzat amb sessió fixada, lectura, PATCH i confirmació.
- Regressió de solapament idioma/antelació reproduïda abans del canvi; proves
  d'integració ampliades als quatre tipus d'escriptura.
- Resultat integrat verificat: 2122 proves superades amb cobertura i una captura
  opcional omesa; format de 609 fitxers, l10n, anàlisi i diff nets.
- Revisió independent aprovada; DP-078 actualitzada, DP-079/113 conservades.
  Resolució preparada a l'índex, pendent commit/push a la mateixa branca per
  actualitzar la PR existent. CI remota i revisió humana pendents.

## Tasca actual · Issue #376 (2026-12-15)

- Branca `feature/fix-376-settings-language-sync`, des de `origin/develop@49be7de`.
- La sincronització d'idioma no activa `isBusy`: continuen disponibles tema,
  preferències, navegació i accions de compte. Es conserven els guards de les
  altres operacions. L'última elecció d'idioma continua sent l'única que publica resultat.
- Errors d'idioma separats dels de compte, amb prioritat de l'acció explícita.
- `HttpProfileSettingsRepository` ordena idioma/privacitat/avisos: reserva el torn
  abans de resoldre identitat, fixa sessió i manté el read-back dins del torn.
  Una fallada allibera la cua sense permetre avançar una altra operació.
- Regressions reproduïdes abans del canvi. Suite completa final: 1987 proves
  superades i una captura opcional omesa, inclosos identitat/read-back i UI pendent.
- Anàlisi neta i format de 599 fitxers sense canvis; revisió independent aprovada.
- DP-078 actualitzada, sense DP nova. DP-079 continua limitant altres escriptors
  i sincronitzacions d'inici de sessió; aquesta issue no canvia el backend.
- Sense commit, push ni PR automàtics. Prova manual, CI i revisió humana pendents.

## Resolució de conflictes i CI · Issue #378 (2026-12-16)

- A `feature/fix-378-neutral-friendship-badge`, integrat `origin/develop@247044a`
  sense commit automàtic. L'únic conflicte és a aquest registre: es conserven
  les entrades de #378, #380, #382 i #384.
- PR #157: falla Tests & Coverage (run 49595753179), per overflow de 31 px
  a les targetes de Descobreix/cerca amb «Amistat», 320 dp i lletra al 200%.
  La resta de jobs obligatoris executats passen; Sonar queda omès pel test fallit.
- Reproduït el fallo localment. La targeta deixa que creador i distintiu passin
  a línies separades quan no hi caben, sense reduir la lletra ni retallar textos.
  Passen les 25 proves focals, inclosos els dos casos de CI i tres regressions
  ca/es/en de lectura sencera i navegació a 320 dp / 200%.
- Verificació final: 2103 proves superades amb cobertura i una captura opcional
  omesa; `ActivityCard` cobreix 68/69 línies. Format de 607 fitxers i anàlisi nets.
- Generats l10n idèntics a l'índex, sense conflictes ni errors al diff. Revisió
  independent aprovada; cap DP nova. Backend i workflow de CI sense canvis.
- Resolució preparada a l'índex, pendent commit/push de l'usuari a la mateixa
  branca. Cal tornar a executar la CI remota de la PR #157 i fer revisió humana.

## Tasca actual · Issue #378 (2026-12-15)

- Branca `feature/fix-378-neutral-friendship-badge`, des de `origin/develop@49be7de`.
- `actFriendBadge` fa servir «Amistat» (ca) i «Amistad» (es); «Friend» (en) ja és
  neutre. Regenerats els fitxers l10n, sense canviar claus o placeholders.
- La mateixa traducció arriba a les targetes de llista/mapa i a la fitxa via
  `FriendshipBadge`, sense deduir gènere, canviar amistats ni modificar el backend.
- Adaptades les expectatives existents de mapa i fitxa. Passen les 68 proves
  de targetes, detall, mapa, configuració d'idioma i canvi d'idioma a MainShell.
- Generació l10n correcta, format de 597 fitxers sense canvis, anàlisi i diff nets.
  Revisió independent sense bloquejants; ARB ca/es/en comprovats.
- Guies de fitxa i mockups actualitzades. Cap paquet ni decisió pendent nova.
- Sense commit, push ni PR automàtics. Revisió humana i CI remota pendents.

## Resolució de conflictes · Issue #380 (2026-12-15)

- A `feature/fix-380-permanent-event-end-date`, integrat `origin/develop@65cc07f`
  sense commit automàtic. L'únic conflicte és a aquest registre: es conserven
  les entrades de #380, #382 i #384.
- Es mantenen la prioritat de la fi explícita, l'exclusió permanent/fi i l'horari
  diari, juntament amb la lectura de notes d'horaris del backend de develop.
- Regressió d'integració reproduïda en ca/es/en: el parser nou treia el rang
  diari del servidor de la nota i #380 encara no en recuperava l'hora final.
  Corregida la lectura del rang, mantenint `endsAt` nul·la i la nota independent.
- Resultat integrat verificat: 2100 proves superades i una captura opcional omesa;
  format de 606 fitxers, anàlisi i diff nets. Revisió independent aprovada.
- Resolució preparada a l'índex, pendent commit/push a la mateixa branca per
  actualitzar la PR existent. CI remota i revisió humana pendents.

## Tasca actual · Issue #380 (2026-12-15)

- Branca `feature/fix-380-permanent-event-end-date`, des de `origin/develop@49be7de`.
- `activityHasEnded` respecta la fi explícita encara que l'activitat porti el flag
  permanent; conserva el dia de fi sencer i les permanents sense fi no acaben.
- `CreateActivityViewModel` exclou permanent i fi en tots dos sentits i normalitza
  edicions antigues conservant la fi explícita. L'horari diari d'una permanent
  es conserva com a text independent de la data de fi, també en editar inici/nota.
- Proves de model, formulari, payload de creació/edició i fitxa amb dates passades,
  actuals i futures. Regressions reproduïdes abans del canvi; revisió independent
  sense bloquejants després de comprovar també la conservació de l'horari.
- Format de 597 fitxers sense canvis, anàlisi neta i suite completa final amb
  1987 proves superades i una captura opcional omesa. Diff sense errors.
- DP-082 aclarida segons la issue, sense tancar-la ni afegir DP, paquets o contractes.
  [Comportament i proves](../create-activity.md). Cap canvi al backend.
- Sense commit, push ni PR automàtics. Prova manual, CI remota i revisió humana pendents.

## Resolució de conflictes · Issue #382 (2026-12-15)

- A `feature/fix-382-filter-sheet-clipping`, integrat `origin/develop@d576bb0`
  sense commit automàtic. L'únic conflicte és a aquest registre: es conserven
  les entrades de #382 i de #384, ja integrada a develop.
- `ActivityFilterSheet` manté el Material dins del viewport; es conserven els
  filtres actuals i tots els canvis recents de develop.
- Resultat integrat verificat: 25 proves de pintura, filtres i flux d'Inici
  superades; format de 606 fitxers, anàlisi i diff nets. Revisió independent aprovada.
- Resolució preparada a l'índex, pendent commit/push a la mateixa branca per
  actualitzar la PR existent. CI remota i revisió humana pendents.

## Tasca actual · Issue #382 (2026-12-15)

- Branca `feature/fix-382-filter-sheet-clipping` des de `origin/develop@49be7de`.
- `ActivityFilterSheet` incorpora Material transparent dins del scroll perquè
  selectedTileColor/tinta de les files es retallin al viewport, sense pintar
  darrere de la capçalera ni del peu fixos.
- Regressió visual reproduïda abans del canvi en Categories/Municipis i clar/fosc.
  4 proves noves comparen píxels fora del viewport en dues posicions de scroll i
  comproven que Aplicar manté la selecció. Passen juntament amb les 20 proves
  existents de filtres (24 en total), incloent cerca i text ampliat.
- Cap dependència, canvi de negoci o backend. No canvia DP-104 ni cal una DP nova:
  el retall és el comportament esperat explícitament a la issue.
- Format correcte, anàlisi neta i revisió independent sense bloquejants.
- Documentació a `docs/activity-filters.md`. Sense commit/push automàtics;
  revisió humana i CI remota pendents.

## Resolució de conflictes · Issue #384 (2026-12-15)

- A `feature/fix-384-settings-selected-state`, integrat `origin/develop@96b8f10`
  sense commit automàtic. L'únic conflicte és a `docs/profile.md`: es conserven
  tant els selectors de #384 com les estadístiques accessibles de #387.
- `_ChoiceRow` manté el tema compartit i 48 dp; es conserven els controls nous
  d'antelació d'avisos i sincronització de Calendar de develop.
- Resultat integrat verificat: 2077 proves superades i una captura opcional omesa;
  format de 605 fitxers, anàlisi i diff nets. Revisió independent aprovada.
- Resolució preparada a l'índex, pendent commit/push a la mateixa branca; no cal
  una PR nova si ja n'hi ha una d'oberta. CI remota i revisió humana pendents.

## Tasca actual · Issue #384 (2026-12-15)

- Branca `feature/fix-384-settings-selected-state` des de `origin/develop@7386d6d`.
- `_ChoiceRow` deixa d'imposar colors propis al SegmentedButton d'idioma/tema:
  hereta `AppTheme.segmentedButtonTheme` en clar i fosc i conserva 48 dp.
- Regressió reproduïda en els colors seleccionats abans del canvi; 4 proves noves
  mesuren Material/text reals, contrast AA, selecció després de canviar idioma/tema
  i pantalla de 320 dp amb lletra al 200%.
- 42 proves de Configuració, idiomes, tema i perfil correctes. Sense dependències,
  canvis de dades, controladors o backend; cap decisió nova respecte DP-007/087.
- Format de 598 fitxers correcte, anàlisi neta i revisió independent sense bloquejants.
- Documentació a `docs/profile.md`. Sense commit/push automàtics; revisió humana
  i CI remota pendents.

## Tasca actual #368 · Dia previst a l'Agenda

- Branca `fix/agenda-llarga-durada-368` des de `origin/develop@0834570`.
- Les activitats de més de 14 dies i les permanents vigents es col·loquen al dia d'avui
  (o al dia d'inici si encara no han començat) i es pot triar o canviar el dia des de la targeta.
- El dia triat es desa localment per compte. El backend encara no el guarda (DP-112).
- El calendari marca els dies amb plans amb un cercle suau i un punt de 7×7 px.
- Format i anàlisi nets. PR cap a `develop`. Sense prova a l'emulador en aquest canvi.

## Tasca actual · Issue #387 (2026-12-15)

- Branca `feature/fix-387-profile-rating-label`, creada des de `origin/develop@7386d6d`.
- `ProfileHeader` passa les estadístiques sota l'avatar a partir del 125% inclòs,
  en lloc d'esperar més del 150%. Correcció compartida pel perfil propi i públic,
  sense reduir la lletra ni canviar dades, ViewModels, repositoris o backend.
- Regressió reproduïda abans del canvi; 11 proves noves amb Roboto real comproven
  ca/es/en al 125/130/150%, text normal i pantalla estreta. En conjunt passen les
  28 proves de capçalera i pantalles de perfil propi/públic (inclòs text al 200%).
- Format de 598 fitxers sense canvis, `flutter analyze` net i diff correcte.
- Revisió independent sense bloquejants; cap dependència ni DP nova: el llindar
  és el proposat explícitament a la issue. Documentat a `docs/profile.md`.
- Sense commit, push ni PR automàtics; revisió humana i CI remota pendents.

## Seguiment CI PR #131 · Tasca #289 (2026-12-11)

- Branca `feature/ios-ipa-289`, commit de l'usuari `865021e` ja pujat.
- Actions passa format/l10n/anàlisi, tests/cobertura, APK, web/admin i classifier.
  Únic check fallit: SonarCloud Code Analysis, cobertura nova 15,7% (mínim 80%).
- Causa: 120 línies de proves Python classificades com a producció i configurador
  Python sense informe de cobertura. El mapa té 85,7% de cobertura nova.
- Correcció local: proves directes del configurador i CLI, cobertura Python en
  venv temporal al job Sonar, informe XML importat i exclusió només de tests Python.
  Es mantenen llindars i anàlisi del codi productiu; cap canvi a Dart, Swift o IPA.
- 24 proves Python correctes; 33/34 línies i 11/12 branques del configurador cobertes.
  YAML i diff comprovats, revisió independent sense bloquejants. DP-110.
- Sense commit/push automàtics. Cal pujar la correcció a la mateixa branca i comprovar
  el nou Quality Gate; no es declara que el check remot ja passi.

## Tasca actual #289 · Generació IPA iOS / US #222

- Branca `feature/ios-ipa-289` des de `origin/develop@0834570`, amb PR #130 integrada.
- Xcode 27.2/SDK iOS i CocoaPods 1.17 instal·lats. Es fa servir `DEVELOPER_DIR`
  sense canviar el selector global. Archive release sense firma i després archive signat correctes.
- Firebase iOS registrat al projecte existent sense canviar els IDs Android/web;
  fitxers locals ignorats, OAuth derivat i accés real activat a `main.dart`.
- Es conserven totes les versions originals de paquets i pubspec.lock: l'actualització
  Auth 7.1.0 es descarta perquè falla Android. Google Maps necessita CocoaPods;
  es fixa aquesta opció al pubspec amb locks natius, eliminant el lock SPM residual.
  Cap patch a la pub cache. APK debug final correcte amb Auth original.
- Maps inicialitza amb clau iOS local aportada pel responsable; pendent de prova funcional. Push continua
  només Android. Firma Personal Team i perfil de dispositiu verificats; sense prova
  funcional al telèfon encara. Certificat creat amb autorització de l'usuari.
- Script check/archive/ipa, export local (mai upload), rebutja artefactes antics,
  configuració absent i OAuth invàlid. DP-109/026/020/085/072 relacionades.
- Verificat final: 1889 proves Flutter (una captura opcional omesa), 14 proves Python,
  anàlisi neta, APK debug i archive release iOS (67,9 s, sense firma) correctes.
  Revisió independent sense bloquejants de codi. Versions Dart originals conservades.
- iPhone físic emparejat i disponible. Build natiu signat correcte i validat amb
  codesign; perfil inclou el dispositiu i caduca 2026-12-16. Equip de firma a
  Signing.xcconfig ignorat; no es fixa el compte personal al projecte compartit.
- El responsable confirma Google Cloud configurat i aporta la clau iOS. Es desa
  només a Maps.xcconfig ignorat; OAuth coincideix amb Firebase. Build release
  amb Maps correcte i instal·lat a l'iPhone. IPA `build/ios/ipa/aprop.ipa` exportada amb mètode debugging (18,8 MB), firma
  estricta i perfil verificats; payload instal·lat i arrencada confirmada per devicectl.
  Perfil vàlid fins al 16/12/2026; només desenvolupament al dispositiu autoritzat.
  Login/Maps/permisos/foto/Calendar amb compte real pendents de prova manual.
- El responsable aclareix dos projectes: Firebase `aprop-919ec`; Maps
  `aprop-fiveguys` (`natural-client-512213-k8`). Les consultes prèvies a Firebase
  no diagnostiquen l'autorització Maps. No es canvien claus ni serveis.
- Correcció local del mapa des de `origin/feature/fix-mapa-ios@4812468`
  (també ba2c64b): càmera iOS sense límit mundial, creació en primera visibilitat
  i zones vàlides per al backend. S'importen només codi/proves del mapa sense
  commits/merge ni canvi de branca; es preserva la preparació iOS de #289.
- 46 proves focalitzades correctes i revisió independent sense bloquejants.
  Suite completa: 1898 proves correctes (una captura opcional omesa), anàlisi neta.
  Nova IPA amb la correcció exportada i signatura/clau/bundle/perfil verificats.
  Després de reconnectar per cable, la instal·lació i l'arrencada de la IPA
  corregida són correctes. Pendent verificació física del mapa per l'usuari.
- L'usuari confirma que el mapa ja funciona; falta obrir activitats tocant pins.
  2026-12-11: guard DP-045 només reconeixia PlatformViewRenderBox i rebutjava
  RenderUiKitView com a overlay. Regressió reproduïda, corregida i 47 proves mapa
  correctes; també 3 de navegació i anàlisi neta. Revisió independent sense
  bloquejants. IPA actualitzada exportada, verificada, instal·lada i arrencada;
  pendent confirmació física de targeta → fitxa.
- [Requisits, ordres i criteris de tancament](../ios-build.md). Sense commit, push ni
  PR automàtics. Generació/installació/arrencada completades; resta acceptació funcional humana.

## Registre de la tasca #324 · Denúncies admin / US #44

- Branca `feature/admin-reports-324` des de `origin/develop@ac79218`, amb #174 integrada
  per PR #129. Cap commit/push automàtic ni canvi de backend. Stashes previs conservats.
- Cua paginada amb filtres d’estat/tipus, detall i resolució amb motiu/confirmació,
  contra GET `/admin/reports`, GET del detall i POST `/resolve` reals.
- Contracte backend `origin/develop@8a299f2` consultat en lectura; R14/R15, conseqüències
  de retirada/desactivació, Firebase parcial i resultats incerts sense repetir POST.
- Guards de sessió, rol, secció/ruta activa; refresc coordinat de totes les cues admin
  i invalidació de sessió que sobreviu a la ruta del detall. Sense dades demo al producte.
- UI ca/es/en i clar/fosc. DP-108 per a presentació sense mockup específic.
  [Guia completa](../admin-reports.md).
- **Verificat:** **1889 proves superades amb cobertura** (74 noves; captura addicional
  executada amb fonts reals), format de 586 fitxers sense canvis, anàlisi neta, APK debug
  i webs mòbil/admin (`--base-href=/admin/`) correctes. ARB originals conservats, ca/es/en coherents.
- Revisions tècnica/de seguretat independents sense bloquejants després de corregir i provar
  invalidació en sortir, refresc durant escriptures i confirmacions des de seccions ocultes.
  Revisió de decisions sense contradiccions; DP-108 situada entre les obertes.
- Sis captures reals Flutter (llista, detall i confirmació, clar/fosc) revisades a
  `PES/output/frontend/task-324-*.png`. Cap moderació real. Pendent validació desplegada,
  revisió humana, CI de GitHub i commit/push/PR de l’usuari.

## Registre de la tasca #174 · Denunciar / US #41

- Branca `feature/report-content-174`, commit funcional `2e60ec4`, resolució `f2f4c11`;
  integrada amb PR #129 (`ac79218`) per l’equip.
  Resolució local amb `origin/develop@1ea8dc3` sense commit/push automàtics;
  incorpora les correccions de perfil, notificacions, dates, teclat i municipis.
  Backend només consultat a `8e9ab36`; cap canvi.
- Formulari al perfil aliè i fitxa no oficial aliena, amb servei real injectat,
  motiu d’1–1000 punts Unicode, context de sessió fixat, 201 confirmat, duplicats i errors.
- Sense denúncies de demostració, moderació automàtica, paquets nous ni canvis de backend.
  Es preserven els dos stashes previs. #324 (bústia admin) és una tasca separada.
- DP-107: presentació sense mockup específic. [Guia i contracte](../report-content.md).
- **Verificat:** 58 proves focals i suite completa de **1738 proves superades amb cobertura**;
  format de 562 fitxers sense canvis, anàlisi neta, APK debug i webs mòbil/admin correctes.
- Revisions tècnica i de seguretat independents sense bloquejants. Captures Flutter amb fonts
  reals en clar/fosc revisades a `PES/output/frontend/task-174-form-{light,dark}.png`.
- ARB ca/es/en originals conservats amb 17 textos nous per idioma. No s’han creat denúncies reals;
  validació desplegada i revisió humana pendents.
- Resolució: es conserven DP-105 (alertes de text) i DP-106 (municipis); el formulari
  passa a DP-107. ARB dels dos pares íntegres; generats des del conjunt combinat.
  Verificació posterior al merge: **1815 proves amb cobertura**, format de 572 fitxers
  sense canvis, anàlisi neta, APK debug i webs mòbil/admin correctes. Revisió independent
  sense bloquejants. Resolució preparada a l’índex, pendent de commit/push de l’usuari.

## Registre de la tasca #329 · Alertes de text admin / US #306

- Branca `feature/admin-text-alerts-329` des de `origin/develop@ce800b8`, amb #331 i
  les tasques admin anteriors integrades. Commit funcional `9489191`, PR #128 oberta.
  Resolució preparada amb `origin/develop@9723730`, que incorpora les PR #125/#126/#127;
  es conserva DP-104 per als filtres i el context de text passa a DP-105.
- Model i mapper incorporen motiu, puntuació i data reals del backend. Component de
  presentació compartit a Alertes/Backlog/detall; sense repositori, ViewModel,
  endpoint, classificador o llindar duplicat. No s’hi incorporen dependències.
- La cua comuna de text/imatge conserva filtre de pendents, ordre i paginació del
  servidor. Aprovar/Retirar continuen als fluxos existents, amb R14 i confirmacions.
- Una edició pot retenir una alerta antiga amb `text-checked-at: null`: s’indica que
  falta una anàlisi vigent i no s’exposen motiu/risc retinguts com a vigents.
- UI ca/es/en i tema clar/fosc; motiu en text pla, puntuació 0–1 localitzada i data
  compartida. Motiu absent, anàlisi pendent/desconeguda i sense alerta diferenciats.
- Contracte consultat de `api-aprop origin/develop@8e9ab36`; backend només fetch/lectura.
  Cap dada demo al producte, credencial ni moderació real. Stashes preservats.
- DP-105: presentació sense mockup admin aprovat, precisió i idioma original del
  motiu; validació conjunta pendent. [Guia completa](../admin-text-alerts.md).
- **Verificat:** **1686 proves amb cobertura** (29 noves; 215 admin), format de 554
  fitxers sense canvis, anàlisi neta, ARB/generats coherents, APK debug i webs mòbil/admin
  correctes. Revisió tècnica independent sense bloquejants i revisió de decisions sense
  noves entrades més enllà de DP-105. Captures Flutter amb fonts reals revisades en clar/fosc
  a `PES/output/frontend/task-329-alerts-{light,dark}.png` (fixtures, no servidor real).
- Resolució amb `develop@9723730` verificada: **1709 proves amb cobertura**, format de
  555 fitxers sense canvis, anàlisi neta, APK debug i webs mòbil/admin correctes. Revisió
  independent sense bloquejants; correcció menor de l’estat documental aplicada.
  Pendent commit/push de la resolució, nova CI, revisió humana i validació desplegada.

## Registre de la tasca #331 · Alertes d’imatges admin / US #307

- Branca `feature/admin-image-alerts-331`, des de `origin/feature/admin-users-340@e55d24a`.
  Reutilitza #337/#340; la resolució de PR #124 incorpora `origin/develop@6df81f4`,
  amb #337, #323, #340 i #322 ja integrades. No es modifica backend ni els stashes.
- Cua prioritària paginada d’alertes i cua d’imatges pendents; anàlisi local explícita
  amb NSFWJS/MobileNetV2 en worker. Backend confirma el flag per a la mateixa URL.
- Model i runtime locals només al paquet admin; sense servei de classificació extern,
  tokens a imatges ni persistència local. Blur reversible al llistat i fitxa, amb
  restabliment davant portada/resultat nou; cancel·lació, R14 i guards de sessió.
- Contracte consultat de `content-moderation-328-330@d02d504`: `/image-scan` i
  `image-scanned=false`. No es canvien llindars ni es retira automàticament cap activitat.
- **Verificat:** **1564 proves Flutter** (40 noves), 7 proves JS, model real i adaptador
  Dart compilat provats a Chrome amb imatge geomètrica i sense peticions externes.
  Format/anàlisi nets, APK debug, web mòbil i admin amb `--base-href=/admin/` correctes.
- Revisió tècnica i de seguretat independents sense bloquejants després de corregir
  i provar el cas d’error de paginació que podia ocultar un rebuig de sessió del POST.
- DP-103: model/límits 8 MiB/30 s/presentació provisionals; validació conjunta amb
  backend desplegat i imatges amb CORS pendent. [Guia completa](../admin-image-alerts.md).
- CI ampliada: JS, bundles reproduïbles i smoke real amb el pont Dart–JS.
  Captures Flutter de fixtures a `PES/output/frontend/task-331-alerts-{light,dark}.png`.
- Commit funcional `325c79c`, resolució `8581e15`; PR #124 integrada a develop amb
  `ce800b8`. Resolució amb `develop@6df81f4` i
  correcció dels tres avisos de Sonar preparades localment. Verificació: **1657 proves
  Flutter amb cobertura**, 7 proves JS i smoke Chrome amb model/adaptador Dart reals;
  format de 551 fitxers sense canvis, anàlisi neta, APK debug i webs mòbil/admin correctes.
  Revisions tècnica i de seguretat independents sense bloquejants. No es canvien regles
  ni exclusions de Sonar. Resolució publicada i fusionada; validació real pendent.
  A la darrera consulta de GitHub, format/web/classificador correctes i proves/APK en curs;
  cal confirmar el Quality Gate final quan acabin les comprovacions.

## Registre de la tasca #322 · Compte desactivat / US #42

- Branca `feature/deactivated-account-322` creada des de `origin/develop@dc56ff9`.
  La PR #123 incorpora ara `origin/develop@bb8cdd1`, amb #337, #323 i #340 ja integrades.
  Es conserva la protecció de sessió i es combinen documentació i traduccions dels dos pares.
- Nou ViewModel de sessió al gate; desactivació explícita per 403 del backend o `user-disabled`
  de Firebase. Elimina contingut/rutes privades, tanca sessió i mostra avís amb retorn al login.
- Reintenta el tancament si falla, sense reobrir accés. Scopes d’identitat impedeixen tancar
  un altre compte/inici de sessió. No es fa fallback a perfil guardat després d’un rebuig.
- Firebase es tanca abans de netejar Google en segon pla. Verificat el canvi de compte durant
  aquesta neteja i la consulta de perfil antiga que acaba després de sortir.
- Contracte backend #339/#175 consultat només en lectura a `2da1f24`; cap canvi de backend,
  credencial, compte real moderat o dependència nova. DP-102 oberta; [guia](../deactivated-account.md).
- Context autenticat immutable per a les operacions que retenen bearer; la regressió de
  múltiples peticions confirma que una resposta d’A no s’atribueix al compte B ni a un login nou.
- **Verificat:** **1475 proves superades amb cobertura** (55 noves), format de 497 fitxers
  sense canvis, anàlisi neta, APK debug i webs mòbil/admin correctes.
- Revisió tècnica independent i de seguretat sense bloquejants després de corregir caché antiga,
  propagació de rebutjos d’operacions de compte, neteja Google i context entre peticions.
- Captures del propi avís, mode fosc i error de tancament revisades a
  `PES/output/frontend/task-322-{ca-light,en-dark,ca-error}.png` (fixtures).
- Backend només consultat i stashes preservats. Pendent validació real desplegada.
  Commit funcional `3d0c842`. Resolució amb `develop@bb8cdd1` preparada
  localment i verificada: **1617 proves superades amb cobertura**, format de 537 fitxers
  sense canvis, anàlisi neta, APK debug i webs mòbil/admin correctes. Revisions tècnica i de
  seguretat independents sense bloquejants; traduccions dels dos pares íntegres.
  Resolució publicada amb `52b6231` i integrada amb PR #123 (`6df81f4`); sense canvis de backend.

## Registre de la tasca #340 · Moderació d’usuaris admin / US #338

- Branca `feature/admin-users-340` des de `origin/feature/admin-backlog-337@d85974f`;
  #337 i #323 ja estan integrades a `origin/develop@33b8991`. La PR #122 incorpora
  aquests canvis conservant la moderació d’usuaris i totes les traduccions.
- Secció Usuaris amb cerca/filtres/paginació i fitxa amb compte, esdeveniments i denúncies.
  Desactivar amb confirmació/motiu i reactivar amb confirmació; R14 i protecció de moderadors.
- Contracte backend publicat `feature/user-moderation-339-175@2da1f24`, només lectura.
  Cap dada demo al producte, compte real moderat, secret, paquet nou ni canvi de backend.
- Transport admin compartit, resultat confirmat abans de canviar estat, avís de sincronització
  Firebase pendent i relectura explícita després d’una operació amb resultat ambigu.
- La sessió verificada delimita el contingut i les peticions; el Backlog es refresca després
  de moderar un compte, sense conservar una fitxa d’esdeveniment antiga.
- DP-101: el detall relacionat retorna com a màxim 50 esdeveniments/50 denúncies sense cursor;
  s’indica el límit. [Contracte, arquitectura i comprovacions](../admin-users.md).
- **Verificat:** **1524 proves superades** (53 noves), format de 518 fitxers sense canvis,
  anàlisi neta, ARB ca/es/en coherents i originals conservats, APK debug i webs mòbil/admin correctes.
- Revisió tècnica independent i de seguretat sense bloquejants. Corregida i provada la
  reconciliació d’un POST ambigu: el GET confirmatori invalida Usuaris/Backlog sense repetir el POST.
- Captures Flutter del llistat, fitxa, confirmació i estat desactivat revisades en clar/fosc a
  `PES/output/frontend/task-340-*.png` (fixtures). Validació real pendent del desplegament.
- Commit funcional `e55d24a`, resolució `b236e13`; integrada amb PR #122 (`bb8cdd1`).
  Resolució amb `origin/develop@33b8991`
  preparada localment i verificada: **1562 proves superades**, format de 526 fitxers sense canvis,
  anàlisi neta, APK debug i webs mòbil/admin correctes. Revisió tècnica independent sense
  bloquejants; traduccions dels dos pares íntegres. Resolució publicada i fusionada;
  backend i stashes preservats.

## Registre de la tasca #323 · Retirada de NoOficial / US #43

- Branca `feature/withdrawn-events-323`, commit inicial `e975393` conservat.
  Actualització completada amb #337; integrada a `develop` amb PR #121 (`33b8991`),
  després de la PR #120 (`7ca098e`).
- La retirada admin reutilitza la implementació de #337; cap diàleg, repositori ni endpoint duplicat.
  El model Flutter diferencia `Active`, `Cancelled` i `Withdrawn` i propaga l'estat a fitxa,
  Agenda i avisos; conserva les inscripcions i bloqueja accions incompatibles.
- Contracte backend #176 publicat: inscrits amb `Cancelacio`, creador amb `Administracio`
  no configurable. La bústia preserva el text original i el motiu del creador sense inventar IDs/tipus.
- Proves noves del recorregut admin → API → app reiniciada → Agenda/avisos/fitxa, per a inscrit
  i creador; escriptures limitades a la retirada administrativa i la lectura de l'avís.
- DP-096 actualitzada amb el contracte disponible. [Guia completa](../withdrawn-activities.md).
  Backend només consultat (`origin/develop@840a400` i branca de moderació); cap canvi ni escriptura real.
- El xat ja obert es desmunta quan es confirma la retirada: s'atura el sondeig i no es poden
  enviar missatges nous. DP-096 identifica la comprovació equivalent pendent al servidor.
- **Verificat:** suite completa de **1509 proves superades**, format i anàlisi nets, APK debug
  i compilacions web mòbil/admin correctes. Revisió tècnica independent sense bloquejants.
  Captures del detall, Agenda i avisos amb motiu revisades amb fixtures de transport.
  Integrada amb PR #121; prova real conjunta pendent del desplegament.

## Registre de la tasca #337 · Backlog admin / US #335

- Branca `feature/admin-backlog-337` creada des d'`origin/develop@e2b5c7e`;
  #334 integrada amb PR #107 i #130 amb PR #106. Commit `f0ceff0`; PR #120 integrada.
  Combinació amb `origin/develop@dc56ff9` publicada amb `d85974f`, sense conflictes.
- Resolució del merge amb `dc56ff9`: es conserva DP-098 per al perfil i DP-099 per al tema;
  el backlog passa a DP-100 amb totes les referències actualitzades. Verificació: **1471 proves**,
  format de 502 fitxers sense canvis, anàlisi neta, ARB/generats coherents, APK debug i webs
  mòbil/admin correctes. Revisió tècnica independent sense bloquejants; CI de PR #120 en verd en la darrera consulta.
- Backlog paginat, cerca per títol/usuari/correu, filtres de revisió i alertes, fitxa amb
  autor, imatge, text, dates, ubicació i denúncies. Navegador intern que conserva la llista.
- Aprovar i retirar contra el contracte publicat de backend; confirmació amb motiu per retirar,
  R14, escriptures sense actualització optimista i recàrrega de denúncies després del canvi.
- Guard de consulta i sessió abans/després d'obtenir token; pèrdua de rol, logout, canvi de
  compte i revalidació del mateix compte no envien operacions antigues ni conserven dades privilegiades.
- DP-100: el filtre sense alertes recorre pàgines del contracte existent, sense totals ni buits falsos.
  No hi ha serveis simulats al producte. [Contracte, flux i proves](../admin-backlog.md).
- Verificació final: **1450 proves superades**, format de 499 fitxers sense canvis,
  anàlisi neta, ARB ca/es/en i generats sincronitzats, APK debug i webs mòbil/admin correctes.
  51 proves noves de transport, VM, UI i recorreguts. Captures Flutter amb fonts reals
  de backlog, fitxa i retirada revisades en clar/fosc a `PES/output/frontend/task-337-*.png`.
- Revisió tècnica independent i de seguretat completades; ajustos de reintent i token aplicats,
  incloent proves de logout/canvi de compte/revalidació i absència de POST tardà.
- Backend només consultat en branques publicades; desplegament conjunt de les dependències
  documentat a la guia. No s'han fet escriptures a Render ni canvis de backend.

## Registre de la tasca #334 · Base web admin / US #332

- Branca `feature/admin-login-334`, independent de #323 i des de develop.
- Flutter Web al mateix repositori, entrada `lib/main_admin.dart`, MVVM i composició
  `app/admin/`; tema/ARB/transport compartits. [Guia](../admin-web.md).
- Login Firebase (correu + Google), sense formulari de registre, verificació estricta amb
  `GET /admin/me` i menú lateral/calaix Alertes · Backlog · Usuaris · Denúncies.
- Contracte consultat de la branca backend `origin/feature/admin-access-333@0f7aad0`;
  backend local develop net a `2b2ccfa`. Només fetch/lectura; no canvis de codi backend.
- Cap fallback de demostració, rol local, compte creat ni acció administrativa simulada.
  La UI dels quatre mòduls queda pendent de les tasques següents. DP-097 oberta.
- #323 Flutter guardada en la seva branca; #174 es manté al stash, sense barrejar-les.
- **Verificat:** 68 proves focals noves i suite completa de **1323 proves superades**;
  format de 464 fitxers sense canvis, anàlisi neta i APK debug correcta.
- Compilacions web de l’app i del panell correctes; host admin sense Maps/manifest,
  provat amb `--base-href=/admin/`. CI ampliada per compilar també `main_admin.dart`.
- Revisió tècnica independent aprovada després de cobrir les carreres de suspensió
  i sortida. Secció triada conservada només per al mateix moderador verificat.
- Captures de login, escriptori, fosc i 403 revisades a
  `PES/output/frontend/task-334-admin-{login,desktop,dark,forbidden}.png` (fixtures).
- Pendent prova real conjunta amb #333 desplegada, domini/CORS i compte moderador.
  Integrada a `develop` amb PR #107, revisió humana i CI correctes després de resoldre el merge.
- Verificació del merge (2026-12-07): **1398 proves superades**, format de 483 fitxers sense canvis,
  anàlisi neta, ARB ca/es/en i generats sincronitzats, APK debug i compilacions web mòbil/admin correctes.
  Es conserven totes les traduccions de les dues branques i les decisions DP-093, DP-094 i DP-097.
  Revisió tècnica independent sense bloquejants; cap canvi al backend ni publicació de la resolució.

## Registre de la tasca #130 · Recomanacions a Avisos (història #18)

- Branca `feature/recommendation-notifications-130` creada des d'`origin/develop@c5337a4`.
  Actualitzada amb `origin/develop@ceab63a`, que ja incorpora #220 i #111 (PR #104 i #105).
- Reutilitza bústia, lectura, ViewModel i ruta de fitxa existents. Categories amb el formatador
  ca/es/en compartit; mateix disseny aprovat de targeta pulsable, sense botons d'inscripció.
- 17 proves noves focalitzades superades: UI i transport HTTP amb inscripcions reals simulades.
  Suite completa: **1272 proves superades**, anàlisi i APK debug correctes. Format de 445
  fitxers sense canvis i `git diff --check` correcte. [Abast, contracte i proves](../recommendation-notifications.md).
- Backend només consultat, net a `2b2ccfa`. Generació automàtica pendent de #129 (DP-039).
- Revisió tècnica independent sense bloquejants; observacions d'estat/documentació aplicades.
  Captures de fixtures renderitzades amb Flutter i revisades a
  `PES/output/frontend/task-130-recommendations-{ca-light,en-dark}.png`.
- Commit funcional `ed4b274`, PR #106 aprovada i amb les comprovacions anteriors correctes.
  Integrada a `develop` amb PR #106, després de resoldre el conflicte i passar la CI; recepció real pendent.
- Verificació de la combinació amb `ceab63a` (2026-12-07): **1330 proves superades**, format
  de 462 fitxers sense canvis, anàlisi sense incidències, traduccions regenerades sense diferències,
  `git diff --cached --check` i APK debug correctes. Revisió tècnica independent sense bloquejants.


## Registre inicial #323 · Retirada de NoOficial (part Flutter)

- Branca `feature/withdrawn-events-323` des d'`origin/develop@c5337a4`; backend net a `2b2ccfa`.
- El DTO `state` diferencia ara `Withdrawn` de `Cancelled`; mateix estat a fitxa, Agenda i avisos.
  Es conserva la inscripció i es bloquegen les accions. [Contracte i proves](../withdrawn-activities.md).
- 28 proves noves focalitzades superades; regressió de cancel·lació (11 proves) correcta.
  Suite completa: **1283 proves superades**, anàlisi i APK debug correctes. Format de 448 fitxers
  sense canvis i `git diff --check` correcte. DP-096 oberta.
- Revisió tècnica independent: corregides la cancel·lació tardana i l'assistència amb DTO antic;
  segona revisió sense bloquejants. Captures Flutter revisades a
  `PES/output/frontend/task-323-withdrawn-{detail,agenda,notices}.png` (fixtures, no servidor real).
- Abast pendent de #323: web d'administració i endpoint de retirada amb motiu/confirmació.
  No localitzats al workspace ni a l'organització; no s'han inventat ni modificat backend.
- Sense commit, push ni PR de #323. El borrador de #174 continua separat al stash.


## Sprint

- Frontend mòbil + web admin. Tasca activa #329 (US #306): context d’alertes de text al panell admin.
- #130, #111 i #220 ja estan integrades a `develop`.

## En curs

| Taiga | Tasca | Branca | Estat |
|---|---|---|---|
| #329 | [Web] Context d’alertes de text a la cua prioritària i fitxa (US #306) | `feature/admin-text-alerts-329` | PR #128 oberta; conflicte documental resolt; DP-105 (abans DP-104); 1709 proves, format/anàlisi/APK/webs correctes; pendent publicar resolució i validació real |
| #331 | [Web] Alertes d’imatges locals, persistència i blur (US #307) | `feature/admin-image-alerts-331` | Integrada a develop amb PR #124 (`ce800b8`), resolució `8581e15`; 1657 proves Flutter + 7 JS; pendent confirmar CI final i validació real (DP-103) |
| #322 | [FE] Avís de compte desactivat i tancament de sessió (US #42) | `feature/deactivated-account-322` | Integrada a develop amb PR #123 (`6df81f4`); 1617 proves amb cobertura, anàlisi/APK/webs correctes; DP-102 i validació real pendents |
| #340 | [Web] Moderació d’usuaris, fitxa i Desactivar/Reactivar (US #338) | `feature/admin-users-340` | Integrada a develop amb PR #122 (`bb8cdd1`); 1562 proves, anàlisi/APK/webs correctes; DP-101 i validació real pendents |
| #337 | [Web] Backlog no oficials, filtres, detall i Aprovar/Retirar (US #335) | `feature/admin-backlog-337` | Integrada a develop amb PR #120 (`7ca098e`); backlog DP-100 |
| #323 | [FE/Web] Retirada de NoOficial i estat Retirat (US #43) | `feature/withdrawn-events-323` | Integrada a develop amb PR #121 (`33b8991`); DP-096 i validació real pendents |
| #334 | [Web] Base admin, login Firebase i verificació de permisos (US #332) | `feature/admin-login-334` | Integrada a `develop` amb PR #107; revisió humana i CI correctes |
| #130 | [FE] Recomanacions a Avisos i navegació a la fitxa sense autoinscripció (història #18) | `feature/recommendation-notifications-130` | Integrada a `develop` amb PR #106; 1330 proves i CI correctes |
| #111 | [FE] Mostrar Extern al mapa, llista i Agenda (història #100) | `feature/talaia-events-111` | Integrada a `develop` amb PR #105; 1313 proves (24 noves), format, anàlisi i APK correctes; DP-094 |
| #220 | [FE] XpHistoryScreen + XpHistoryViewModel amb càrrega, buit i error + tests (història #68) | `feature/xp-history-220` | Integrada a `develop` amb PR #104; 1289 proves (34 noves), anàlisi, format i APK correctes; DP-093 |
| #321 | [Mejora] Pujar la foto de portada en crear o editar una activitat: «Puja una foto» obre la galeria i la portada (foto o plantilla) es puja amb `POST /events/{id}/image`; si falla, l’activitat es desa igualment i es diu. DP-019 actualitzada | `feature/fix-foto-portada` | Implementada amb proves; PR cap a `develop` pendent; falta provar-la amb el backend real (S3) |
| #320 | [Bug] Activitats cancel·lades: l’app llegeix `state` del backend i les mostra «Cancel·lada» a la fitxa i l’Agenda després de tornar a obrir l’app; si el servidor rebutja la inscripció per cancel·lada, també. DP-069 resolta | `feature/fix-activitats-cancellades` | Implementada amb proves; PR cap a `develop` pendent |
| #318 | [Mejora] Eliminar un amic des del seu perfil (comentari del professor): el botó «Amiga/Amic ⌄» obre «Eliminar amistat» amb la mateixa confirmació, sense el menú ⋮ | `feature/fix-eliminar-amic-perfil` | Implementada amb proves; PR cap a `develop` pendent |
| #319 | [Mejora] «Hi he anat» llegeix la resposta desada al backend (`has-attended` de `GET /events/{id}/enrollment`): el «No» ja no es guarda només al mòbil. DP-068 resolta | `feature/fix-assistencia-backend` | Implementada amb proves; PR cap a `develop` pendent |
| #317 | [Mejora] Treure el botó «Assistent» del Mapa (comentari del professor): només surt a Inici i el botó «La meva ubicació» baixa a la cantonada | `feature/fix-assistent-mapa` | Implementada amb proves; PR cap a `develop` pendent |
| #315 | [Bug] Queda text sota el botó «Llegenda» del mapa: el panell de la llegenda no es podia desplaçar i quedava tallat en mòbils petits o amb la lletra gran; ara es desplaça, i el botó puja per deixar a la vista el logotip de Google | `feature/fix-llegenda-mapa` | Implementada amb proves i comprovada a l’emulador; PR cap a `develop` pendent |
| #313 | [Bug] Amb la ubicació activada, tocar un grup del mapa no l’amplia: el punt «ets aquí» passa per sota dels grups i dels marcadors i ja no se’n queda el toc | `feature/fix-grup-mapa-ubicacio` | Implementada amb proves i comprovada a l’emulador; PR cap a `develop` pendent |
| #311 | [Millora] Els avisos mostren el text que envia el backend («marc_v ha acceptat la teva sol·licitud d’amistat») en lloc dels genèrics | `feature/fix-text-avisos` | Implementada amb proves; DP-092 oberta (text només en català); PR cap a `develop` pendent |
| #288 | [Bug] La data no es veu a la llista d’esdeveniments: les targetes diuen «Diumenge 7 de desembre · 19.00 h» i no només «Diumenge» | `feature/fix-data-llista` | Implementada amb proves; l’assistent manté el format curt; PR cap a `develop` pendent |
| #300 | [Bug] La barra inferior no respon a les pantalles apilades (Cerca): tocar la pestanya on ja s’és torna a la seva pantalla principal | `feature/fix-navegacio-pestanya` | Implementada amb proves; PR cap a `develop` pendent |
| #201 | [FE] Flux OAuth de Google Calendar (`calendar.events`) i acció d’exportació a Agenda i Configuració + tests (història #57) | `feature/google-calendar-export-201` | PR #87 aprovada (VM única, `failed`, 401 de token Google); conflicte amb `develop` resolt. Pendent verificació amb dispositiu real i OAuth natiu (DP-085) |
| #214 | [FE] Insígnies dels 5 nivells i barra d’XP a ProfileScreen (història #65) | `feature/level-badges-214` | Integrada a develop amb PR #85; contracte #213 mapejat; perfil aliè sense la secció |
| #216 | [FE] Avís de pujada de nivell a `NotificationsScreen` + navegació al Perfil + proves (història #66) | `feature/avis-pujar-nivell` | Implementada amb dades de demostració; el backend no crea l'avís (#215, DP-091); PR cap a `develop` pendent |
| #208 | [FE] Targeta a Avisos › Recordatoris que porta a valorar l'esdeveniment + interruptor a Configuració + proves (història #62) | `feature/recordatori-valorar` | Implementada amb el contracte real (#207, PR #90 del backend); si l’activitat no es pot carregar, l’avís mostra un text genèric; DP-090 oberta; PR cap a `develop` en revisió |
| #218 | [FE] Distintiu actiu del perfil: «Decora», marc i títol segons el nivell triat amb `PATCH /users/me` `active-badge` (història #67) | `feature/insignia-activa` | Implementada i amb proves; DP-089 oberta; PR cap a `develop` pendent |
| #128 | [FE] Targeta de l'amic que s'apunta a `NotificationsScreen` amb enllaç a la fitxa + proves (història #17) | `feature/avis-amic-apuntat` | Implementada: els avisos Social amb amic i activitat del backend es mostren com a targeta; DP-088 oberta; PR cap a `develop` pendent; pendent revisió humana |
| #153 | [FE] Mode fosc: `AppTheme.dark` WCAG AA, tema reactiu a `APropApp` i selector Automàtic/Clar/Fosc a Configuració (història #29) | `feature/mode-fosc` | Implementada i amb proves; PR cap a `develop` pendent; DP-007 resolta i DP-087 oberta; pendent revisió humana |
| #280 | CI paral·lela, SonarQube Cloud amb cobertura LCOV i smoke test d’integració | `feature/ci-sonarcloud-280` | PR #60; CI verda (smoke test a l’emulador inclòs); pendent revisió humana |
| #276 | [FE] Notificacions push + configuració de Firebase (història #265) | `feature/notificacions-push`; avís a dalt de la pantalla a `fix/notificacio-flotant` | Integrada a develop amb PR #81; el canal d’importància alta, implementat i provat a l’emulador, pendent revisió humana; DP-072 oberta |
| #132 | [FE] Interruptors de notificacions a Configuració + ViewModel + tests (història #19) | `feature/notification-settings-132` | Commit funcional `d318f59` publicat; conflicte amb `origin/develop@bfff322` resolt; 1101 proves, anàlisi, format i APK correctes; revisió tècnica independent aprovada; persistència real a DP-084; sense commit/push del merge |
| #199 | [FE] Switch «Mostrar els meus plans» + ViewModel + tests (història #55) | `feature/show-my-plans-199` | Integrada a develop amb PR #78 (`dcecb75`); DP-078 oberta |
| #179 | [FE] Bloqueig al perfil + BlockedUsersScreen a Configuració + tests (història #45) | `feature/block-users-179` | Integrada a develop amb PR #77 (`d11d342`); DP-077 oberta |
| #212 i #266 | Arreglos generals de la prova a l’emulador: «Com va anar?» no pregunta abans d’hora i en mostra tres; zoom del mapa amb GPS lent; «00.00 h» als avisos; ajuda del diàleg d’eliminar; icona «Cerca persones» al Perfil | `fix/com-va-anar` (inclou `feature/mapa-zoom-ubicacio`) | Integrada a develop amb PR #76 (`ee9e34f`); DP-068 i DP-074 actualitzades |
| #282 | [FE] Icona de l’app, pantalla de càrrega i icona de les notificacions amb el logotip d’AProp! (història #281) | `feature/icona-app` (la de les notificacions, a `feature/notificacions-push`) | Implementada; provada a Android; iOS sense provar; pendent revisió humana |
| #266 | Mapa: zoom de 5 km a la persona en obrir-lo i límit d’allunyament | `feature/mapa-zoom-ubicacio` | Commit `d2357d1`; integrada a develop amb PR #76 |
| #195 | [FE] Eliminar amistat a la llista i perfil amb confirmació + tests (història #53) | `feature/remove-friend-195` | Integrada a develop amb PR #75 (`a5ed55f`); DP-076 oberta |
| #183 | [FE] Targeta d’avís de cancel·lació a `NotificationsScreen` + tests (història #47) | `feature/avis-cancel-lacio` | Integrada a develop amb PR #74; DP-071 oberta |
| #170 | [FE] Targeta d’amistat acceptada a NotificationsScreen amb navegació al perfil + tests | `feature/accepted-friendship-notification-170` | Integrada a develop amb PR #72; classificació HTTP pendent (DP-070) |
| #181 | [FE] Botó i diàleg de cancel·lació a la fitxa per a qui l’ha creada + reflex visual a l’Agenda i el catàleg + tests (història #46) | `feature/cancel-lar-activitat` | Integrada a develop amb PR #71 (`085a03a`); DP-069 oberta |
| #168 | [FE] Targeta de sol·licitud amb Acceptar/Rebutjar a NotificationsScreen + tests | `feature/friend-request-notification-card-168` | Integrada a develop amb PR #70 (base `c7f4895`); verificació del merge: 856 proves, anàlisi, format i APK correctes |
| #193 | [FE] Acció «Rebutjar» a Avisos i perfil + tests | `feature/reject-friend-request-193` | Integrada a develop amb PR #68; DP-067 oberta |
| #164 | [FE] Acceptar en avís social i perfil + comptadors/distintiu reactius + tests | `feature/accept-friend-request-164` | Integrada a develop amb PR #66; DP-066 oberta |
| #212 | [FE] Targeta «Com va anar?» a `AgendaScreen` (fig. 13) + `AgendaViewModel` + tests (història #64) | `feature/confirmar-assistencia` | Integrada a develop amb PR #69; DP-068 oberta |
| #160 | [FE] Botó d'acció d'amistat al perfil aliè + integració al ViewModel + tests | `feature/boto-amistat` | Integrada a develop amb PR #63; DP-064 oberta |
| #162 | [FE] Vista y `UserSearchViewModel` integrada en el buscador de Descobreix (fig. 16) + navegación al perfil conservando estado + tests | `feature/user-search-162` | Integrada a develop amb PR #64 |
| #148 | [FE] Xat de l'activitat | `feature/xat-activitat` | Integrada a develop amb PR #59; correccions de la revisió (límit en runes, refresc sense encavalcar-se i pausat en segon pla, proves d'estats, documentació); DP-062 oberta |
| #197 | [FE] `FriendsListScreen` + `FriendsListViewModel` connectada des de `ProfileScreen` + tests (història #54) | `feature/llista-amics` | Integrada a develop amb PR #65; DP-065 oberta |
| #274 | [FE] Mapa a pantalla completa estil Google Maps | `feature/mapa-pantalla-completa` | PR #58; correccions de la revisió (proves, xips de 48 px, documentació, codi sense ús); només mapa per decisió de l’usuari (DP-061) |
| #273 | [FE] Intercanviar Inici i Descobreix | `feature/intercanviar-inici-descobreix` | PR #57; correccions de la revisió (marge de l'assistent, documentació, proves); DP-060 oberta |
| #28 | [FE] Canviar idioma (ca/es/en) | `feature/change-language-28` | Implementada (ARB + gen-l10n, selector a Configuració, `language` al backend, `?lang=`); DP-001 resolta; DP-054 i DP-055 obertes; pendent revisió humana i contracte backend |
| #261 | [FE] Amagar menú de navegació inferior en obrir el xat | `feature/fix-261-chat-navigation` | PR publicada a 1e89723; conflictes amb develop resolts; 532 proves i anàlisi correctes; sense commit/push del merge |
| #185 | [FE] Valoració d'1–5 estrelles a la fitxa i a l'Agenda | `feature/valorar-esdeveniment` | Implementada amb Demo; sense assistència ni #184 (DP-053); pendent revisió |
| #203 | [FE] Valorar l'organitzador (esdeveniments comunitaris) i actualitzar-ne la fiabilitat | `feature/valorar-organitzador-203` | PR oberta #50 (Demo DP-049); apilada sobre #45; pendent CI i revisió humana |
| #262 | [FE] Ajustar contrast i color del logotip respecte al fons | `feature/fix-262-logo-contrast` | Implementada; preparació de PR autoritzada; pendent CI i revisió humana |
| #277 | [FE] Perfil d'un altre usuari amb GET /users/{id} i privacitat dels plans (CA3) + tests | `feature/perfil-altre-usuari` | Implementada (HTTP i Demo); DP-063 oberta; pendent revisió humana |
| #117 | [FE] Acció i diàleg de confirmació a Configuració + tancament de sessió + tests (història #10) | `feature/eliminar-compte` | Integrada a develop amb PR #73; DP-075 oberta |

## Registre de la implementació #111 (abans del merge de les PR #104 i #105)

- Branca `feature/talaia-events-111` des de `7b5b7c1` (#220); `origin/develop@c5337a4`.
  La PR #104 de #220 era oberta: confirmar-ne el merge abans de preparar la PR #111 cap a `develop`.
- Backend net a `2b2ccfa`, només consultat. No s'han modificat backend ni importacions.
- `ActivitySource.external`, detecció del namespace reservat, etiqueta i pin compartits;
  ca/es/en i temes existents. No es confon el màxim UTC amb l'hora d'inici.
- [Contracte, recorregut i proves](../talaia-events.md). DP-006 actualitzada parcialment i DP-094 oberta.
- Verificació final: **1313 proves superades**, 24 noves; 53 focalitzades. Format de 459 fitxers
  sense canvis, anàlisi sense incidències, `git diff --check` i APK debug correctes.
- Revisió tècnica independent aprovada. Captures Flutter amb Roboto i icones revisades a
  `PES/output/frontend/task-111-{list,agenda}-{light,dark}.png` (fixtures de targetes).
- PR #104 encara oberta en la comprovació final: no obrir la de #111 cap a `develop` sense
  confirmar primer la fusió de #220. Sense commit, push ni PR de #111.
- Prova amb la importació real del servidor, CI i revisió humana pendents.

## Registre de la implementació #220 (abans del merge de la PR #104)

- Branca pròpia des d'`origin/develop@c5337a4`; backend `2b2ccfa` només consultat, sense modificar.
- Contracte #219: GET `/users/me/xp-history`, pàgines des de 0, `items`, `total`, `page-num`,
  `page-size`; cada registre té `action`, `points` i `earned-at`, sense ID o activitat.
- Models purs i contracte a Perfil, mapper/HTTP amb bearer i compte fixats, Demo explícit.
- ViewModel amb càrrega i continuació separades, reintent, refresc, invalidació i dispose.
- Accés sota la barra d'XP, navegador de Perfil conservat, ca/es/en i tema clar/fosc.
- Verificació final: **1289 proves superades**, 34 noves; 16 comprovacions d'interfície,
  recorregut i render superades després de l'ajust d'amplada. Format de 454 fitxers sense canvis,
  anàlisi sense incidències, `git diff --check` i APK debug correctes.
- Revisió tècnica independent aprovada, inclòs l'ajust final de les targetes. Captures Flutter
  amb Roboto i fixtures revisades a `PES/output/frontend/task-220-history-{light,dark,empty,error}.png`.
- Backend net a `2b2ccfa`; sense migracions, escriptures al servidor, commit ni push. Prova real
  amb compte/Android, CI i revisió humana pendents abans de fusionar.

## Context anterior (#132)

- Branca des de `origin/develop@dcecb75`; backend `4f98835` només consultat, sense canvis.
- L’usuari aprova representar els quatre tipus reals: Recordatoris, Social, Recomanacions i Cancel·lacions.
- `NotificationPreferences` independent de privacitat i bústia; mateix ViewModel i tile de #199, sense booleans de negoci a widgets.
- GET Settings/catàleg, PATCH parcial, preservació d’IDs desconeguts i confirmació per lectura amb bearer/identitat fixats.
- 32 proves noves i 43 de regressió superades; suite completa de 1041 proves, anàlisi, format i APK correctes; revisió independent aprovada.
- **Backend necessari:** `UpdateSettings` retorna abans de guardar `AllowedNotifications` si `Language` és no buit. L’error es detecta al frontend, no es simula persistència. DP-084 i missatge a `docs/notification-settings.md`.
- Sense nous paquets, endpoints, commits, push, migracions ni escriptures a Render.

## Resolució de conflictes de #132 (2026-11-22)

- `origin/develop@bfff322` incorpora PR #80: idioma inicial, test d'interessos, Agenda,
  assistent i categories. Es conserven els canvis entrants i els interruptors de #132.
- `ProfileSettings` conserva idioma i privacitat; les còpies preserven tots dos camps.
  Les preferències de lliurament continuen al snapshot independent `NotificationPreferences`.
- Es mantenen la cua de sincronització d'idioma, la tria pendent per compte i els guards
  d'escriptura amb privacitat/avisos. Prova de regressió de canvis successius i comptes diferents.
- DP-079..DP-083 pertanyen a PR #80. La decisió de #132 es renumera a DP-084 amb totes
  les referències de codi, prova i documentació, sense reutilitzar identificadors.
- Traduccions ca/es/en regenerades amb totes les claus de les dues branques.
- **1101 proves superades**, anàlisi sense incidències, format de 408 fitxers sense canvis,
  `git diff --cached --check` i APK debug correctes. Revisió tècnica independent aprovada.
- Sense commit ni push del merge; l'usuari actualitza la mateixa PR després de revisar.
  Backend intacte; CI, prova real de persistència i revisió humana pendents.

## Verificació #132 (2026-11-21)

- 32 proves noves: HTTP (12), ViewModel (10), widgets (9) i recorregut d’app (1).
- 31 proves focals inicials i 43 de regressió superades. Suite completa final: **1041 proves superades**.
- La revisió independent ha demanat netejar l’error d’un refresc fallit després d’un guardat confirmat;
  corregit i cobert amb regressió. Veredicte final: aprovar.
- ca/es/en a 390 px i 320 px amb text ×2, semàntica nativa, progrés accessible i controls de 48 px.
- `flutter analyze` sense incidències; format de 396 fitxers sense canvis; `git diff --check` correcte.
- APK debug compilada. Captures Flutter amb Roboto i dades simulades revisades a
  `PES/output/frontend/task-132-{configuracio,desactivats}.png`.
- Backend net a `4f98835`; cap canvi ni escriptura a Render. No es dona per resolta la persistència:
  cal el fix de `UpdateSettings` de DP-084 i la prova amb comptes reals. CI i revisió humana pendents.
- Sense commit ni push. Guia i missatge concret per al backend: `docs/notification-settings.md`.

## Context anterior (#199)

- Branca `feature/show-my-plans-199`, commit publicat `642bbd1`; merge local de `origin/develop@d11d342` sense commit. #179 ja integrada amb PR #77; es conserven bloquejos i privacitat de plans.
- Backend `4f98835` consultat sense modificar. GET/PATCH de `show-plans` existents; falta autorització a la consulta directa d’inscripcions alienes (DP-078 / DP-011).
- Es reutilitza la configuració existent: valor confirmat, estat textual, progrés, error i reintent de la mateixa intenció. Sense paquets ni endpoints nous.
- Repositori valida UUID i booleà confirmats. ViewModel separa errors i impedeix escriptures d’idioma/privacitat simultànies; canvi de compte/dispose ignoren resultats antics.
- Guia `docs/plan-visibility.md`; resolució del merge verificada i revisió independent aprovada, sense commit/push.

## Verificació #199 (2026-11-21)

- **23 proves noves**: HTTP (7), ViewModel (6), widgets (9) i flux de permisos entre repositoris/ViewModels (1).
- Conjunt focal de 31 proves superat. Suite completa: **972 proves superades** sobre la base de develop, sense la PR #179 encara pendent a l’inici.
- ca/es/en a 390 px i 320 px amb text ×2; semàntica nativa i superfícies de 48 px.
- Revisió independent aprovada després de restaurar el `liveRegion` del progrés. Widgets i render després de l’ajust: 10 proves superades.
- `flutter analyze` sense incidències; format de 381 fitxers sense canvis; `git diff --check` correcte; APK debug compilada.
- Captures Flutter amb Roboto i repositori simulat revisades a `PES/output/frontend/task-199-{comparticio-activada,error-reintent,comparticio-desactivada}.png`.
- Backend net a `4f98835`. Sense migracions ni escriptures a Render. Verificació amb dos comptes reals/Android, autorització de DP-078, CI i revisió humana pendents.

## Resolució de conflictes de #199 (2026-11-21)

- `origin/develop@d11d342` incorpora el bloqueig d’usuaris #179 amb PR #77.
- Conflictes textuals a `docs/ai/estat.md` i `docs/decisions-pendents.md`: es conserven les dues tasques,
  les verificacions anteriors i DP-077/DP-078 sense reutilitzar identificadors.
- `ProfileSettingsScreen` i el seu ViewModel conserven el switch confirmat, error/reintent i guards
  d’idioma/privacitat, juntament amb la navegació, recompte i font compartida de bloquejos.
- Traduccions ca/es/en regenerades amb totes les claus d’ambdues branques.
- **1009 proves superades**, anàlisi sense incidències, format de 390 fitxers sense canvis,
  `git diff --cached --check` i APK debug correctes. Revisió tècnica independent aprovada.
- Backend intacte; l’autorització pendent de DP-078 no es dona per resolta. Sense commit ni push de
  la resolució; l’usuari revisa i actualitza la mateixa PR. CI i revisió humana pendents.

## Context anterior (#179)

- Branca `feature/block-users-179`, commit publicat `52ee01b`; merge local de `origin/develop@ee9e34f` sense commit. #195 ja integrada amb PR #75; les millores de #212/#266 de PR #76 es conserven.
- Backend `4f98835` consultat sense canvis: GET bloquejats, POST block (201) i DELETE block (204).
- Contracte `UserBlockingRepository` i font compartida d’amistat; snapshots per compte, agrupació d’operacions, confirmacions autenticades i protecció de lectures antigues.
- Perfil, Configuració, llista de bloquejats i Avisos coordinats; bloquejar elimina amistat/peticions actives, desbloquejar no les recupera.
- Interfície ca/es/en, confirmació i reintent; cap paquet o endpoint nou, cap política d’ocultació de contingut inventada.
- Guia `docs/user-blocking.md`, presentació/abast i dependència a DP-077. Resolució del merge verificada i revisió tècnica independent aprovada, sense commit/push.

## Verificació #179 (2026-11-21)

- 37 proves noves: contracte HTTP i autenticació, errors/reintent, consultes antigues, concurrència,
  canvi de compte/dispose, peticions resoltes, comptadors i navegació de perfil/Configuració/llista.
- 269 proves de regressió del conjunt de perfils, notificacions i recorreguts superades. Suite completa:
  **970 proves superades**. Després de la neteja final, conjunt focal i render: 38 proves superades.
- Revisió independent aprovada després de corregir dues regressions: llegir avisos d’una persona
  bloquejada continua disponible, i un bloqueig conegut es conserva si falla una consulta posterior.
- ca/es/en a 390 px i 320 px amb text ×2, controls natius i superfícies de 48 px comprovats.
- `flutter analyze` sense incidències; format de 382 fitxers i `git diff --check` correctes.
- `flutter build apk --debug` correcte. Captures Flutter amb fonts Roboto i Demo revisades a
  `PES/output/frontend/task-179-{menu-perfil,confirmar-bloqueig,perfil-bloquejat,configuracio,usuaris-bloquejats,confirmar-desbloqueig,llista-buida}.png`.
- Backend net a `4f98835`; cap migració ni escriptura a Render. Prova amb dos comptes reals en
  Android, CI i revisió humana pendents. Sense commit/push.

## Resolució de conflictes de #179 (2026-11-21)

- `origin/develop@ee9e34f` incorpora #195 (PR #75) i els ajustos d’assistència, mapa/GPS tardà,
  horaris d’Avisos, ajuda d’eliminació de compte i cerca de persones des de Perfil (PR #76).
- Únic conflicte textual a `docs/ai/estat.md`: es conserven totes dues branques i els estats d’integració.
  `MainShell`, Configuració i `NotificationCard` mantenen tant #179 com els canvis de develop.
- Traduccions ca/es/en regenerades amb les claus d’ambdues branques. Cap funcionalitat descartada.
- **986 proves superades**, `flutter analyze` sense incidències, format de 386 fitxers sense canvis,
  `git diff --cached --check` i APK debug correctes. Revisió tècnica independent aprovada.
- Backend intacte. Sense commit ni push de la resolució; l’usuari revisa i actualitza la mateixa PR.

## Context anterior (#195)

- Branca independent `feature/remove-friend-195` des de `origin/develop@112d2f8`; backend `4f98835` consultat, sense modificar.
- HTTP real amb `POST /users/{id}/unfriend`, compte i bearer fixats amb `ProfileApi.own`, sense interpretar text lliure.
- `FriendshipRepository` compartit: eliminacions confirmades, operacions duplicades agrupades i acceptació/eliminació de la mateixa relació serialitzades.
- Llista pròpia i perfil aliè amb diàleg comú, progrés/error/reintent i ca/es/en. El perfil propi recarrega el recompte; plans antics i amistats eliminades no reapareixen per lectures tardanes.
- Interfície, models purs, repositoris HTTP/Demo i ViewModels separats; cap paquet ni endpoint nou.
- Guia `docs/remove-friend.md`. DP-076 documenta la ubicació de les accions i la interpretació de `ProfileScreen` a la tasca. Verificació local i revisió tècnica aprovades; sense commit/push.

## Verificació #195 (2026-11-21)

- **33 proves noves**: contracte HTTP i errors/reintent, bearer fix/compte/UUID, duplicats i serialització,
  sincronització de llista/perfils, refrescos antics, plans privats, dispose, confirmació/cancel·lació,
  canvi de compte, accessibilitat ca/es/en a 390 px i 320 px/text ×2 i els dos recorreguts d’app.
- Quatre regressions de revisió: nova petició rebuda després d’eliminar, petició sortint que es conserva
  en eliminar una altra persona, amistat restablerta al servidor i negatiu explícit posterior a l’acceptació.
- Dues fixtures anteriors ara injecten el mateix contracte als repositoris Demo i ViewModels; es conserven
  les comprovacions d’acceptació, rebuig i concurrència.
- Conjunt de perfils i recorreguts: 168 proves superades. Suite completa final: **933 proves superades**.
- `flutter analyze` sense incidències; format de 373 fitxers i `git diff --check` correctes.
- `flutter build apk --debug` correcte. Revisió tècnica independent aprovada després de les correccions.
- Captures Flutter amb Roboto i Demo revisades a `PES/output/frontend/task-195-{llista-amics,confirmacio,perfil-amiga,perfil-eliminat,llista-actualitzada,comptador-actualitzat}.png`.
- Backend intacte a `4f98835`; sense escriptures a Render. Verificació amb comptes reals/Android,
  CI i revisió humana pendents. Sense commit/push.

## Context anterior (#170)

- Branca `feature/accepted-friendship-notification-170`, commit publicat `df48032`; merge local de `origin/develop@085a03a` sense commit. #181 (cancel·lació, PR #71) preservada.
- `NotificationCard` afegeix «Veure perfil» només al model tipat `friendRequestAccepted`, amb nom accessible, ca/es/en i mida mínima de 48 px.
- Reutilitza model, formatador, lectura confirmada, ViewModel, callbacks i navegació existents; cap estat de negoci duplicat ni dependència nova.
- 14 proves noves; conjunt focal de 28 proves superat: targeta en 3 idiomes a 390/320 px, lectura/error/reintent, canvi de compte/dispose, retorn amb estat i guard HTTP.
- Backend `fb266a7` intacte. L’usuari confirma que no hi ha una altra branca: Social no identifica l’acceptació estructuradament. La classificació HTTP queda pendent a DP-070; no s’interpreta text lliure.
- Guia i missatge per al backend: `docs/accepted-friendship-notification.md`. Revisió tècnica independent aprovada; pendent revisió humana i CI.

## Verificació #170 (2026-11-21)

- 14 proves noves: targeta, ca/es/en, semàntica i 48 px; lectura confirmada, duplicats, ja llegit,
  error/reintent, destinació opcional, canvi de compte/dispose, retorn amb estat i guard HTTP.
- Conjunt focal de 28 proves superat; suite completa final: **870 proves superades**.
- Ajust d’una prova anterior de rebuig: tornar a fer visible el cos de la targeta abans de prémer-lo
  després de resoldre la petició. Es mantenen totes les assertions de navegació i comptadors.
- `flutter analyze` sense incidències; format de 362 fitxers sense canvis; `git diff --check` correcte.
- `flutter build apk --debug` correcte. Revisió tècnica independent aprovada, també per l’ajust del test.
- Captures Flutter amb fonts Roboto i Demo revisades a `PES/output/frontend/task-170-{avisos-acceptacio,perfil-amiga,retorn-avisos}.png`.
- Backend intacte. Sense escriptures a Render ni verificació amb comptes reals. Sense commit/push.

## Verificació #168 (2026-11-21)

- 18 proves noves: estats de la targeta, lectura independent, callbacks, errors/reintent,
  altres peticions disponibles i destinació de perfil opcional.
- Ca/es/en a 390 px i a 320 px amb text ×2; superfícies de 48 px, etiquetes amb remitent i focus natiu.
- Prova de Tab/Enter/espai: focus accessible i activació de totes dues accions.
- Suite completa de **843 proves** superada; anàlisi sense incidències i format de 350 fitxers sense canvis.
- Poliment visual final verificat tornant a passar els 18 tests d’interfície i 2 recorreguts de render.
- `flutter build apk --debug` correcte després de l’ajust visual final.
- Revisió tècnica independent: incidència de semàntica nativa corregida i segona revisió aprovada.
- Captures Flutter amb fonts Roboto i Demo revisades a `PES/output/frontend/task-168-avisos-{pendent,enviant-acceptar,enviant-rebutjar,acceptat,rebutjat}.png`.
- Cap escriptura a Render ni prova amb comptes reals; backend intacte, sense commit ni push.

## Verificació #193 (2026-11-21)

- 18 proves noves: ViewModel, HTTP amb/sense avís persistent, error/reintent, lectura independent,
  accions oposades concurrents, respostes antigues, dispose, comptadors/privacitat i recorreguts d’app.
- Widgets comprovats a 320 px amb text ×2 en català, castellà i anglès.
- Suite completa: **825 proves superades**. `flutter analyze` sense incidències; format de 347 fitxers sense canvis.
- `flutter build apk --debug` correcte. `git diff --check` correcte.
- Revisió tècnica independent aprovada, incloses les dues proves límit finals i la documentació.
- Captures Flutter amb Demo i fonts Roboto revisades a `PES/output/frontend/task-193-{perfil-pendent,perfil-rebutjat,avisos-rebutjat,comptador-propi}.png`.
- Backend intacte; no s’han executat escriptures a Render ni verificació amb comptes reals. Sense commit/push.

## Verificació #164 (2026-11-20)

- 26 proves noves: contracte HTTP, participants, microsegons, single-flight, resposta falsa, error/reintent,
  canvi de compte, dispose, refrescos antics, comptadors, errors de lectura separats i pantalla estreta.
- Recorregut d’app actualitzat: Avisos → perfil → acceptar → tornar a Avisos → Perfil propi, amb recompte reactiu.
- Suite completa: **760 proves superades**. `flutter analyze` sense incidències. Format de 323 fitxers sense canvis.
- Revisió tècnica independent: dues carreres corregides i cobertes amb regressions; segona revisió sense bloquejos.
- Captures Flutter amb fonts Roboto i Demo a `PES/output/frontend/task-164-{avisos-pendent,perfil-pendent,perfil-acceptat,avisos-acceptat,comptador-propi}.png`.
- Contrast del distintiu confirmat ajustat amb colors del tema; proves de pantalla i render tornats a passar.
- Compilació `flutter build apk --debug` correcta (`build/app/outputs/flutter-apk/app-debug.apk`). No s’han executat el backend, migracions ni escriptures autenticades a Render.

## Pendents / següents passos

1. L’usuari revisa #132 i fa commit/PR. CI i revisió humana pendents. Comunicar el fix de persistència DP-084 abans de validar el lliurament real d’avisos.
2. Backend/equip: autorització de consulta directa de plans aliens (DP-078), ja comunicada en #199.
3. Backend/equip: discriminador estructurat d’acceptació a la bústia (DP-070); després integrar el JSON real i comprovar el recorregut amb dos comptes al desplegament i Android.
4. Backend/equip: avís automàtic en enviar sol·licitud i política de zona de `request-date` (DP-066).
   Si cal historial resolt o lectura de sol·licituds després de reiniciar, falten aquests contractes.

## Resolució de conflictes amb develop (2026-11-20)

- `origin/develop@8b4b5dd` incorpora la llista d’amics #197 (PR #65) i el xat d’activitat #148 (PR #59).
- Es conserven tots els repositoris/callbacks d’ambdues branques; no es substitueix cap funcionalitat.
- DP-065 queda reservada a la llista d’amics. L’acceptació de #164 passa a DP-066 amb les seves referències.
- Traduccions ca/es/en regenerades després de combinar els ARB. Conjunt verificat: 807 proves superades, anàlisi sense incidències, format de 343 fitxers i APK debug correctes. Revisió tècnica independent sense bloquejos.
- El commit funcional `1bd9dc7` ja està publicat; la resolució del merge encara no té commit ni push; l’usuari actualitza la mateixa PR després de revisar-la.

## Resolució de conflictes de #168 (2026-11-21)

- `origin/develop@d2d5303` incorpora #212, confirmació d’assistència a Agenda (PR #69).
- Únic conflicte textual a `docs/ai/estat.md`: es conserven totes dues tasques i els estats d’integració actuals.
- La composició d’assistència, la condició per valorar i els seus tests es conserven tal com arriben de develop.
- La targeta de sol·licitud #168, focus/teclat, estats i callbacks es mantenen intactes.
- Traduccions ca/es/en regenerades amb les claus d’ambdues tasques. Conjunt verificat: 856 proves superades, anàlisi sense incidències, format de 359 fitxers i APK debug correctes. Revisió tècnica independent aprovada.
- Sense commit ni push de la resolució; l’usuari actualitza la mateixa PR després de revisar-la.

## Resolució de conflictes de #170 (2026-11-21)

- `origin/develop@085a03a` incorpora #181, cancel·lació d’activitats (PR #71).
- Conflictes a `docs/ai/estat.md` i `docs/decisions-pendents.md`: es conserven totes dues tasques i decisions.
- DP-069 es manté per a la cancel·lació; la dependència del subtipus d’acceptació passa a DP-070,
  amb totes les referències de codi, guia, README i arquitectura actualitzades.
- Lògica i proves de #170 i #181 preservades. Traduccions ca/es/en regenerades amb les claus d’ambdues branques.
- Conjunt verificat: **877 proves superades**, anàlisi sense incidències, format de 364 fitxers,
  `git diff --cached --check` i APK debug correctes. Revisió tècnica independent aprovada.
- Cap canvi al backend ni escriptura a Render. Sense commit ni push de la resolució;
  l’usuari actualitza la mateixa PR després de revisar-la.
