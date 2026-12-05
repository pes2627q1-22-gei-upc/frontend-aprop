# Historial d'experiència · Taiga #220 / història #68

## Ús

Perfil ofereix «Historial d'experiència» sota la barra d'XP. Obre una pantalla amb l'acció,
els punts i el dia en què s'han concedit, de més recent a més antiga. La fletxa torna al Perfil
conservant la seva pestanya i desplaçament. Canviar de secció conserva la ruta de l'historial.
Només existeix l'accés al compte propi; els perfils públics no exposen aquest historial.

La primera consulta té càrrega, buit o error amb reintent. Arrossegar refresca; un error de refresc
conserva els registres anteriors. «Carregar més registres» demana la pàgina següent. Si falla,
es manté la llista i es reintenta la mateixa pàgina. No s'actualitzen punts ni es concedeix XP
des d'aquesta pantalla. Els colors provenen del tema i tots els textos són als ARB ca/es/en.

## Contracte consultat

Backend `api-aprop@2b2ccfa`, només llegit. Fonts: `user_handler/xp_history.go`, `xp_service`,
`xp_model/xp.go`, `postgres/xp_repository.go` i `queries/xp.sql`.

- GET `/users/me/xp-history?pageNum=0&pageSize=20`, autenticat amb bearer Firebase.
- Pàgines des de zero, mida màxima 100. Resposta: `items`, `total`, `page-num`, `page-size`.
- Cada registre: `action`, `points` (enter positiu), `earned-at` (RFC3339 amb zona).
- Accions públiques: `interest-test`, `attendance`, `rating`, `event-creation`, `other`.
- Ordenació del servidor: dia descendent i ID intern descendent. No exposa aquell ID al client.
- El backend desa un dia (`SQL DATE`), no l'hora de l'acció. La UI representa aquell dia UTC.

`HttpXpHistoryRepository` captura bearer i valida el Firebase UID/UUID propi amb `ProfileApi.own`.
La consulta d'historial conserva les mateixes capçaleres. No s'envia un altre usuari ni `X-User-ID`.
JSON invàlid, metadades de paginació incorrectes i errors d'autenticació/xarxa són errors;
no es transformen en una llista buida. Una acció desconeguda conserva punts i data amb etiqueta genèrica.

Sense IDs estables, dos registres amb les mateixes dades poden ser vàlids i es conserven tots dos.
Si `total` canvia en una continuació, el ViewModel refresca la primera pàgina per evitar barrejar
offsets anteriors i nous. El total de registres no s'utilitza com a XP total del perfil.

## Arquitectura

`XpHistoryEntry` i `XpHistoryPage` són models immutables en Dart pur; `XpHistoryRepository` és
el contracte injectat. El mapper i HTTP viuen a `data/`. `DemoXpHistoryRepository` permet fixtures
per compte i és buit per defecte: no reconstrueix premis a partir dels comptadors del perfil.

`XpHistoryViewModel` gestiona snapshots, paginació, duplicats de peticions i errors separats.
Un refresc invalida les continuacions pendents. Dispose o canviar de compte impedeixen que una
resposta antiga modifiqui la pantalla. `XpHistoryScreen` crea/allibera el ViewModel i només el pinta.

`main.dart` injecta HTTP mitjançant `APropApp` i `AuthGate`. `ProfileScreen` emet un callback;
`MainShell` obre `/profile/xp-history` al navegador existent de Perfil i evita obrir-la dues vegades.
No hi ha nous paquets, canvis al backend ni imports d'app des de features. Presentació a DP-093.

## Verificació

Proves de contracte HTTP/Demo, accions futures, dates invàlides, autenticació i bearer fixat;
ViewModel amb càrrega, buit, errors/reintent, continuacions, refresc i dispose; widgets ca/es/en
a 390 px i 320 px/text ×2, tema clar/fosc i canvi de compte; recorregut d'app amb HTTP simulat
Perfil → historial → canvi de secció → retorn, conservant estat.

Resultat local del 2026-12-05: **1289 proves superades, 34 de noves**. Després de l'ajust visual
final, 16 comprovacions d'interfície, recorregut i render superades, i suite completa repetida
amb el mateix resultat. Anàlisi sense incidències, format de 454 fitxers sense canvis,
`git diff --check` i compilació d'APK debug correctes. Revisió tècnica independent aprovada.
Captures amb Roboto i fixtures revisades a
`PES/output/frontend/task-220-history-{light,dark,empty,error}.png`.

No s'han fet peticions autenticades a Render, escriptures al backend, migracions, commit ni push.
Backend intacte a `2b2ccfa`. Cal prova amb compte real/Android, CI i revisió humana abans de
fusionar la PR. La ubicació de l'accés i la presentació sense mockup específic són a DP-093.
