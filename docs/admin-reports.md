# Denúncies de la web admin · Tasca #324 / US #44

## Flux

La secció **Denúncies** del mateix panell Flutter Web mostra una cua paginada, ordenada
pel servidor de més recent a més antiga. Per defecte mostra les pendents. Els filtres
**estat** (tots/pendent/acceptada/rebutjada) i **tipus** (tots/usuari/activitat) s’apliquen
al backend abans de paginar. No s’inventa un cercador lliure que l’API no admet.

Cada registre obre un detall amb motiu original, denunciant, data, origen d’ofici,
contingut denunciat i, si ja està resolt, decisió, motiu, data i moderador. Es pot obrir
la fitxa admin existent de l’activitat o de l’usuari; tornar conserva la secció, filtres
i pàgines. Les imatges reutilitzen el component admin amb blur reversible i sense bearer.

**Acceptar denúncia** i **Rebutjar denúncia** obren una confirmació amb motiu obligatori
d’1–1000 punts de codi Unicode, retallant espais exteriors. La confirmació d’acceptació
explica la conseqüència: deixar l’activitat retirada o el compte desactivat i les seves
activitats no oficials retirades. Rebutjar resol la denúncia sense aquestes mesures.
Tancar o cancel·lar el diàleg no envia res. No es fan POST separats de retirada/desactivació:
el servidor coordina la transacció i les notificacions.

Durant l’escriptura no es pot repetir l’acció ni tornar enrere. Una denúncia resolta és
de només lectura (R15), i el moderador no resol denúncies contra ell ni activitats seves
(R14). Si falten la destinació o la identitat de qui ha creat l’activitat, el registre
continua sent consultable però no autoritza una acció. Un 403 per R14 o per protecció
d’un altre moderador és un error de l’acció; no es confon amb pèrdua del rol admin.

## Contracte real

Consultat en lectura a `api-aprop origin/develop@8a299f2`: models `report_model`,
`moderation_model`, handlers `report_handler`/`admin_handler`, servei i transacció de resolució.

| Operació | Contracte |
|---|---|
| `GET /admin/reports` | `state`, `type`, `pageNum`, `pageSize`; buits ometen la restricció |
| `GET /admin/reports/{id}` | DTO complet de la denúncia |
| `POST /admin/reports/{id}/resolve` | `{"decision":"accept|reject","resolution":"motiu"}` |

Pàgines de 20 amb `reports`, `total`, `page-num`, `page-size`. Es comproven el cursor,
els IDs duplicats, el total i la coincidència amb el filtre. El DTO tipa `User`/`Event`
i `Pending`/`Accepted`/`Rejected`, amb persones nul·les quan s’han eliminat.

El POST només es confirma amb 200 i `report` del mateix ID/destinació, estat esperat,
motiu i moderador autenticat. Acceptar també confirma el compte desactivat o l’activitat
retirada dins el DTO. `deactivation` i `withdrawal` són opcionals quan l’objectiu ja tenia
aquest estat; si apareixen, es comproven destinació, ID de denúncia, comptadors i
`firebase-synced`. Un `false` de Firebase és un canvi confirmat amb advertiment, no una
ordre per repetir la desactivació. Rebutjar no accepta efectes de moderació inesperats.

401/403 de rol invaliden el gate; 404 indica denúncia absent; 409 exigeix refrescar perquè
ja ha estat resolta o ha canviat. Xarxa/resposta inesperada pot arribar després del commit
al servidor: es bloqueja una nova resolució fins a consultar explícitament l’estat.
No hi ha reintents automàtics de POST ni estat optimista de comptes/activitats.

## Arquitectura i cicle de vida

- `AdminReport`, filtres/pàgina/resultat i `AdminReportsRepository`: Dart pur a admin.
- Mapper i `HttpAdminReportsRepository`: DTO i transport real; mateix `AdminModerationApi`
  que la resta del panell, amb guard abans/després d’obtenir token i després de respondre.
- `AdminReportsViewModel`: consulta, filtres, paginació, errors i descart de lectures antigues.
- `AdminReportDetailsViewModel`: lectura, R14/R15, resolució única i reconciliació. El callback
  d’invalidació pertany al propietari de sessió i es produeix en acabar un POST, també si
  la ruta s’ha destruït o el resultat és incert; no publica resultat visual després de dispose
  i no afecta un altre compte o una sessió revalidada.
- `AdminReportsScreen` conserva el navegador i la llista. Les revisions del shell invaliden
  Reports/Users/Backlog/Alertes després de moderar. `AdminDetailRefreshBinding` agrupa invalidacions
  i espera que la fitxa acabi la seva lectura/escriptura, sense expulsar un POST pendent.
  També refresca les fitxes completes d’usuari/activitat obertes des de la denúncia.
- Els diàlegs són del navegador de la secció. Després de confirmar es comproven de nou
  sessió, ruta i secció activa, incloses les fitxes enllaçades. Logout o canvi de moderador
  elimina el contingut i els esborranys privats. No es persisteixen denúncies ni motius locals.
- Composició: bootstrap admin → `AdminApp` → `AdminSessionScreen` → `AdminShellScreen`.
  Sense repositori injectat no es mostra una integració de demostració.

Textos ca/es/en i temes clar/fosc compartits; disseny responsive amb controls que passen a
columna i contingut desplaçable. La presentació sense mockup específic és **DP-108**.
No hi ha paquets nous ni canvis de backend. La composició mòbil no es modifica; el tema i les traduccions continuen compartits.

## Verificació

Les proves cobreixen DTO/HTTP i conseqüències reals, motius Unicode, paginació, error/reintent,
R14/R15, Firebase parcial, filtres, confirmacions, navbar canviada amb diàleg obert,
resposta perduda seguida de retorn, refresc extern durant un POST, invalidació després de
dispose, canvi de sessió/rol, fitxes enllaçades i recorregut UI → adaptador HTTP → resolució.
També es comproven 320 px/text ×2/ca-es-en i captures Flutter amb fonts reals en clar/fosc.

Es fan servir fixtures i peticions interceptades: **cap denúncia, compte o activitat real
s’ha moderat**. Validació conjunta amb el servidor desplegat, compte moderador real,
revisió humana i CI de la PR pendents del lliurament a l’equip.

### Resultat local (2026-12-08)

- **1889 proves superades amb cobertura**, amb 74 proves noves i una captura visual
  addicional executada amb fonts reals (la captura s’omet per defecte a la suite).
- Format de 586 fitxers sense canvis i `flutter analyze` sense incidències.
- APK debug, web mòbil i web admin amb `--base-href=/admin/` compilades correctament.
- Revisions tècnica i de seguretat independents sense bloquejants; DP-108 documentada.
- Sis captures del llistat, detall i confirmació en clar/fosc revisades a
  `PES/output/frontend/task-324-*.png`.
- Backend i stashes conservats; sense commit, push ni PR automàtics.
