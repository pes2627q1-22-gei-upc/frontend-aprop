# Compte desactivat — Tasca #322 / US #42

## Abast i contracte

L’app Flutter tracta dos senyals explícits:

- Backend: HTTP **403** amb JSON `{"error":"account deactivated"}`.
- Firebase: codi SDK **`user-disabled`**.

Contracte consultat en lectura a backend
`feature/user-moderation-339-175@2da1f24`: `auth_handler/error_mapper.go` per a
`POST /auth/sync` i `handlers/requester/requester.go` per a peticions de l’usuari autenticat.
El backend comprova l’estat de la BD encara que la sincronització de desactivació amb Firebase
hagi fallat. El frontend no desactiva comptes, no crea endpoints i no modifica backend.

Un 401, un 403 de permisos, una resposta malformada, un error de xarxa o un tancament ordinari
de sessió **no** proven una desactivació. No es dedueix d’una frase parcial ni d’un `null` de Firebase.
No s’inventa un motiu de moderació ni un canal de contacte que l’API no proporciona (DP-102).

## Flux i arquitectura

1. `ApiClient.captureContext()` captura junts bearer i scope opac abans/després d’obtenir
   el token. `ApiRequestContext` és immutable i només el pot crear el client al qual pertany.
   Les peticions HTTP directes de Perfil, Avisos, Descobreix i les operacions relacionades
   reutilitzen el seu context quan retenen un bearer; no l’assignen al scope actual.
   Els repositoris delegats (p. ex. amistats o activitats resoltes des d’Avisos) capturen
   el seu propi context vigent: no es passa transport pels contractes de domini. Una operació antiga
   s’atura amb error local de sessió canviada abans de continuar o publicar una resposta.
   Amb sessió monitorada no s’accepta un bearer retingut com a mapa solt. Observa respostes autenticades
   dels mètodes HTTP i multipart, també quan un repositori fa servir la resposta sense JSON.
   Només el rebuig explícit crida el callback injectat a `main.dart`.
2. `FirebaseAuthRepository` implementa `AuthSessionAccess`: comprova que el scope encara
   correspon al compte i emet `AuthSessionFailure`. El scope canvia quan s’acaba/canvia sessió,
   també en tornar a entrar amb el mateix UID. Els errors d’una sessió anterior s’ignoren.
3. `AuthSessionViewModel`, propietat del gate, bloqueja accés i elimina l’usuari de presentació
   abans d’esperar `signOut`. L’operació és idempotent; múltiples respostes no provoquen diversos
   tancaments. `AuthGate` elimina el shell i les seves rutes privades, també el xat del navegador arrel.
4. Firebase es tanca abans de la neteja de Google. Aquesta neteja és secundària, captura errors,
   no bloqueja tornar al login i comprova que no hi hagi un compte nou abans d’actuar.
5. Si Firebase no pot tancar la sessió, l’accés continua bloquejat i l’usuari pot reintentar.
   Quan s’ha tancat, l’avís roman fins a prémer «Tornar a iniciar sessió». No s’hi pot tornar
   amb el botó enrere ni es conserven esborranys de xat/pantalles privades de l’antic compte.

`user-disabled` també té un missatge propi als formularis d’accés amb correu i Google;
no es presenta com una contrasenya incorrecta. Si no hi havia sessió, no se’n fabrica una.
Les credencials incorrectes conserven el missatge genèric que no diferencia correu i contrasenya.

`HttpUserSyncRepository` tipa el mateix 403 a sync, actualitzacions i eliminació. L’adaptador
Firebase el propaga al gate per a totes aquestes operacions, incloent triar nom d’usuari i
eliminar el compte. Un rebuig no es substitueix per un perfil guardat.
Els scopes es comproven abans de publicar un usuari i abans/després dels awaits que actualitzen
la memòria cau; una consulta antiga no pot repoblar-la després de sortir i evitar una consulta
nova al servidor. El fallback offline existent es conserva per als errors que no proven desactivació.

Un canvi de sessió no pot cancel·lar una petició que el servidor ja estigui processant;
se’n descarta el resultat antic i s’impedeixen els passos següents amb el seu context.
No s’afegeix persistència local d’un bloqueig ni sondeig nou, i no s’esborra cap compte ni inscripció.
Tancar la sessió disposa els ViewModels privats i atura el sondeig del xat. Els textos de l’avís
són a ARB ca/es/en, amb el tema compartit i suport de text ampliat.

## Validació i dependències

- Transport: GET/POST/PUT/PATCH/DELETE/multipart, resposta crua, scope abans del token,
  errors no coincidents i peticions anònimes. Context lligat al client/sessió, canvi de
  sessió durant el token, operacions de diverses peticions i renovació de token dins la mateixa sessió.
- Adaptador Firebase: 403 amb perfil guardat, token deshabilitat en arrancar o durant sessió,
  operacions de compte rebutjades, compte nou/mateix UID, consulta antiga després de sortir
  i compte nou durant neteja de Google pendent.
- ViewModel: càrrega, desactivació, idempotència, tancament/reintent, advertiment persistent,
  respostes antigues i dispose. Es mantenen les proves de login/registre/verificació/idioma.
- App: avís des d’HTTP, retorn al login, errors de permisos/xarxa, canvi de compte, tancament
  del xat real d’activitat i aturada del seu sondeig sense desinscripció.
- Vista: ca/es/en, clar/fosc, 320 px i text 2×, estat de tancament i reintent.

Les proves fan servir transport/SDK simulats, no comptes reals de Firebase ni escriptures a Render.
Cal integrar/desplegar #339/#175 i validar el recorregut real amb un compte de prova acordat.
Sense un senyal explícit no s’afirma que un compte està desactivat; l’avís apareix quan el SDK
o una petició protegida ho confirma. Configuració iOS real continua fora d’aquesta tasca (DP-026).

Verificació final (2026-12-08): **1475 proves superades amb cobertura** (55 noves), format
sense canvis, anàlisi neta, APK debug i compilacions web mòbil/admin correctes. Revisió tècnica
independent i de seguretat sense bloquejants. Captures amb fixtures revisades en clar/fosc.
La branca es va crear des de develop; la resolució de la PR #123 incorpora
`develop@bb8cdd1`, amb les PR admin #120/#122 i #323 (#121) ja integrades.


Verificació de la resolució amb `develop@bb8cdd1` (2026-12-08): **1617 proves
superades amb cobertura**, format/anàlisi nets, APK debug i webs mòbil/admin correctes.
Revisions independents tècnica i de seguretat sense bloquejants; es conserven les
proteccions de #322 i les funcionalitats admin/retirada de develop. Sense commit/push
de la resolució ni modificacions al backend; validació real pendent.
