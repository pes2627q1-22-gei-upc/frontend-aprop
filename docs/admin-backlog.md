# Backlog d'activitats no oficials — Tasca #337 / US #335

## Abast

La secció Backlog de la web admin substitueix el contingut pendent de #334. Mostra
activitats no oficials paginades, cerca per títol/usuari/correu del creador, filtres
de revisió (pendents, revisades, retirades o totes) i d'alertes (amb, sense o totes).
La fitxa mostra portada, text íntegre, dates, ubicació, creador, revisió i denúncies.
No executa anàlisi de text ni d'imatges: correspon a #329/#331 i al backend.

## Arquitectura i navegació

- `AdminEventsRepository` és el contracte Dart, amb models immutables independents de Flutter.
- `HttpAdminEventsRepository` comparteix `ApiClient` i obté el bearer de la sessió Firebase admin.
  El mapper valida estats, identitats, dates, paginació i confirmacions de les mutacions.
- `AdminBacklogViewModel` conserva filtres, resultats, cursor i estats de càrrega/error;
  invalida respostes anteriors quan es refresca o es canvien filtres i evita càrregues duplicades.
- `AdminEventDetailsViewModel` gestiona consulta i accions confirmades. No construeix widgets.
- `AdminBacklogScreen` té un navegador dins la secció. Obrir/tancar la fitxa conserva la llista,
  cerca, filtres i posició. Canviar de secció també conserva la fitxa fins que es perd la sessió.
- `AdminSessionScreen` injecta el repositori al shell. Si un endpoint retorna 401/403,
  la sessió amaga el contingut privilegiat i exigeix tornar a verificar l'accés explícitament.
  El 403 específic de R14 només afecta l'acció; no revoca la sessió del moderador.
- Cada petició captura la versió de sessió i consulta que continuï vigent abans i després
  d'obtenir el token. Sortir, suspendre, revalidar o canviar de compte cancel·la les peticions
  encara no enviades i descarta els resultats antics, també si es torna al mateix moderador.
- Ca/es/en, tema clar/fosc i components Material existents, sense dependències noves.

## Contracte real consultat (backend sense modificar)

Branques publicades, encara pendents d'integració conjunta a `develop`:

- #333: `feature/admin-access-333`, autenticació i rol real de moderador.
- #336/#176: `feature/unofficial-review-336-176@6bc93a4`.
- #328/#330: `feature/content-moderation-328-330@149be6f`, camps i filtre d'alertes.
- #173/#177: `feature/reports-173-177`, denúncies retornades pel detall.

| Operació | Petició |
|---|---|
| Llista | `GET /admin/events/unofficial?status=Pending&q=…&pageNum=0&pageSize=20` |
| Amb alertes | La mateixa llista amb `flagged=true` |
| Detall | `GET /admin/events/{id}`, activitat a l'arrel + `reports` |
| Aprovar | `POST /admin/events/{id}/approve`, resposta d'activitat amb `review-status=Approved` |
| Retirar | `POST /admin/events/{id}/withdraw`, `{"reason":"…"}`; resposta amb `event`, `report-id`, `accepted-reports`, `notified-users` |

La llista retorna `events`, `total`, `pending-count`, `page-num` i `page-size`.
`pending-count` és el backlog global, no el recompte del filtre. Els estats de revisió
no es confonen amb `state` (`Active`, `Cancelled`, `Withdrawn`).
Les dates conserven l'instant UTC del servidor i es presenten al fus del navegador.
El detall del backend limita la llista de denúncies a les primeres 100; la pantalla
presenta els registres rebuts, sense afirmar que és un historial il·limitat.

## Sense alertes (DP-100)

`flagged=false` NO significa sense alertes al backend actual: significa no aplicar
el filtre. El client omet aquest paràmetre i descarta els registres amb `text-warning`
o `image-warning`, conservant el cursor de la pàgina original. No inventa cap total.
Si una pàgina queda buida, continua consultant fins a trobar coincidències o esgotar
les dades; cada interacció té un límit de cinc pàgines (100 activitats consultades).
Si encara queda cursor, ofereix carregar més i no declara buit el conjunt global.
Sense els camps d'alerta, el filtre informa que el contracte no està disponible.

## Accions i errors

- R14: les activitats pròpies mostren una explicació i no permeten aprovar/retirar.
  El backend continua sent qui autoritza definitivament cada operació.
- Aprovar només és possible quan la revisió és pendent i l'activitat no està retirada.
- Retirar exigeix diàleg i motiu no buit d'1–1000 punts de codi Unicode, retallat.
  Cancel·lar, tancar el diàleg o introduir un motiu invàlid no envia cap petició.
- Durant una mutació es desactiven les accions i el retorn de la fitxa. No hi ha
  actualització optimista ni reintents automàtics de POST.
- Una resposta confirmada actualitza la fitxa i refresca la llista amb els filtres actuals.
  Es tornen a consultar les denúncies després del canvi. Si falla aquesta lectura,
  es conserva l'estat confirmat i s'avisa que les denúncies necessiten una recàrrega.
- Si no es pot confirmar una mutació, no es mostra èxit i cal refrescar abans de repetir-la.
- Errors tipats: sessió/rol, activitat pròpia, inexistent, conflicte, entrada invàlida,
  contracte no desplegat, resposta invàlida i xarxa. Cap text intern del servidor a la UI.

## Verificació

Proves de transport HTTP, mapper, ViewModels, widgets i recorregut del shell admin.
Inclouen R14, confirmació/cancel·lació de retirada, límits Unicode, errors/reintent,
respostes antigues, doble pulsació, paginació sense alertes, navegació, pèrdua de rol
i amplada 320 amb text ×2 en ca/es/en. Les proves usen respostes simulades del
contracte publicat; no s'han fet escriptures de moderació al desplegament real.

La integració conjunta necessita fusionar/desplegar les branques de backend,
les seves migracions, CORS i un compte moderador designat per l'equip.

Resultat final (2026-12-07): 1450 proves superades (51 noves), format de 499 fitxers
sense canvis, anàlisi sense incidències, traduccions sincronitzades, APK debug i
compilacions web de l'app i del panell correctes. Captures amb fonts reals revisades
en clar i fosc. Revisions tècnica independent i de seguretat sense bloquejants.
