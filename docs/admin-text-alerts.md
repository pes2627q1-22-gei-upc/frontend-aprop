# Alertes de text — Tasca #329 / US #306

La portada «Alertes» del panell admin conserva la cua prioritària compartida amb
#331: esdeveniments no oficials pendents amb alerta de text **o** imatge, en l’ordre
que retorna el servidor. La #329 hi incorpora el context de l’alerta de text:
motiu, puntuació de risc i data de comprovació. El mateix component es reutilitza
al Backlog i a la fitxa, accessible també des de Usuaris.

## Contracte real i límits

Consultat en lectura a `api-aprop origin/develop@8e9ab36`, amb #328/#330 ja integrades:

- `GET /admin/events/unofficial?status=Pending&flagged=true&pageNum=0&pageSize=20`.
  La cua combina text/imatge i està ordenada per risc al servidor; es preserven
  l’ordre i el cursor. No s’aplica una segona ordenació per pàgina al frontend.
- `GET /admin/events/{id}` retorna la mateixa evidència al detall.
- Els retorns d’Aprovar/Retirar també inclouen el mateix DTO d’esdeveniment.
- `text-warning` és el flag autoritatiu. `text-warning-reason` és text lliure del
  servidor; `text-risk-score` és un número de 0 a 1 o null, i `text-checked-at` és
  un timestamp amb fus o null.
- Una edició del títol/descripció deixa `text-checked-at` a null, però pot conservar
  el flag, motiu i puntuació anteriors (`ResetTextModeration`). No s’han de presentar
  com a evidència vigent del text nou.

No hi ha endpoint de reanàlisi manual de text. Actualitzar només rellegeix el servidor.
L’anàlisi del títol/descripció correspon al backend quan es crea/edita una activitat;
una fallada no bloqueja la creació. La UI no incorpora cap classificador, diccionari,
llindar local, servei extern ni retirada/aprovació automàtica.

## Estats mostrats

| Dades retornades | Presentació |
|---|---|
| Flag true i data vigent | Motiu, puntuació i data; recordatori de revisar el context |
| Flag true sense data | Alerta sense anàlisi vigent; s’oculten motiu i puntuació retinguts |
| Flag false i data vigent | «Text analitzat sense alerta» al detall |
| Flag false sense data | «Text pendent d’anàlisi» al detall |
| Flag absent | Estat no disponible, sense fabricar una anàlisi |
| Motiu buit/absent amb alerta vigent | Text explícit indicant que el servidor no ha proporcionat motiu |
| Metadades malformades | Error de resposta tipat i reintent existent |

Al llistat només s’afegeix el bloc quan hi ha alerta de text, per mantenir compactes
les activitats amb alerta només d’imatge. El detall informa de tots els estats. Obrir
la fitxa rellegeix l’evidència; tornar conserva la llista/filtres. El botó Actualitzar
refà la consulta i retira els avisos que ja no corresponguin al resultat retornat.

L’absència d’alerta no declara la legalitat ni la seguretat del contingut. Aprovar i
Retirar continuen passant pels fluxos humans existents de #337, amb R14 i confirmacions.

## Arquitectura i presentació

`AdminEvent` incorpora tres camps opcionals i `hasCurrentTextAnalysis` (Dart pur).
`adminEventFromJson` valida tipus, puntuació finita 0–1 i timestamp. Una comprovació
amb data exigeix flag i puntuació; els DTO antics sense els camps continuen sent
llegibles, però no s’hi inventa cap evidència.

`HttpAdminEventsRepository` i els ViewModels existents transporten el mateix model;
no hi ha un segon estat de moderació ni un repositori/endpoint duplicat.
`AdminTextModerationNotice` és un widget de presentació sense xarxa, amb tema compartit,
espais flexibles, icona/text i etiquetes ARB ca/es/en. Les pantalles només el componen.
La sessió verificada delimita les peticions i elimina el contingut privilegiat en perdre accés.

El motiu es pinta amb `SelectableText`, sense HTML, Markdown, enllaços ni execució de
contingut. Es conserva l’idioma del servidor; actualment el filtre lèxic de backend
escriu els motius en català. La puntuació es localitza i s’arrodoneix visualment a dues
xifres decimals, sempre sobre 1, sense utilitzar-la per decidir el flag o reordenar.
La data segueix el format local compartit del panell.

DP-105 registra la presentació provisional sense mockup admin aprovat, la precisió
visual i l’idioma del motiu. No s’han modificat backend, permisos ni dependències.

## Proves i validació

Proves de DTO i HTTP per a llista/detall/retorn d’aprovació, contracte de prioritat,
paginació sense escriptures automàtiques, rang/tipus/metadades incompletes, DTO antics,
respostes tardanes i sessió finalitzada. Proves de widget per als estats vigent/pendent/
desconegut, motiu absent, text amb aparença HTML, refresc, navegació, errors/reintent,
idiomes ca/es/en, clar/fosc i 320 px amb text doble.

Les fixtures són sintètiques i només viuen a les proves. Falta comprovar el recorregut
al desplegament amb un moderador real; les proves no moderen comptes ni activitats reals.


Verificació local final: **1686 proves amb cobertura** (29 noves; 215 admin), format de
554 fitxers sense canvis, anàlisi neta i compilacions APK debug/web mòbil/web admin
correctes. Revisió tècnica independent sense bloquejants i vigilància de decisions
completada (DP-105). Captures Flutter amb fonts reals de la cua en clar/fosc revisades
a `PES/output/frontend/task-329-alerts-{light,dark}.png`. Commit funcional `9489191`,
PR #128 oberta; revisió humana i validació real pendents.

La resolució amb `develop@9723730` conserva les millores de paginació, filtres i
avisos de les PR #125/#126/#127. DP-104 es manté per al filtre de municipis;
la decisió d’alertes de text passa a DP-105 amb les seves referències actualitzades.
La publicació de la resolució i la seva nova CI continuen pendents.


Verificació de la resolució amb `develop@9723730`: **1709 proves amb cobertura**,
format de 555 fitxers sense canvis, anàlisi neta, APK debug i webs mòbil/admin correctes.
Revisió independent sense bloquejants; sense commit/push de la resolució ni canvis de backend.
