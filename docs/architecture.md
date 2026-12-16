# Arquitectura del frontend

## Objectiu i estat

### Denúncies admin (#324)

`AdminReportsRepository` i els models de denúncia són Dart pur de `features/admin/`.
El mapper i `HttpAdminReportsRepository` utilitzen el transport admin compartit i validen
la resolució completa abans de confirmar-la. Els ViewModels de llista/detall gestionen
paginació, filtres, R14/R15, escriptura única i reconciliació; els widgets no fan HTTP.
`AdminShellScreen` coordina les invalidacions de Reports/Users/Backlog/Alertes amb les
revisions existents. Una invalidació d’escriptura pertany a la sessió i sobreviu a la ruta,
mentre que les respostes visuals s’ignoren després de dispose. `AdminDetailRefreshBinding`
agrupa refrescos externs fins que la fitxa queda lliure. Es reutilitzen les fitxes i
confirmacions admin amb guard de secció/ruta activa. [Contracte i proves](admin-reports.md), DP-108.

### Denúncies (#174)

`ReportTarget` i `ReportRepository` són Dart pur dins `features/reports/`.
`HttpReportRepository` resol la identitat amb el validador de protocol sense estat
`ProfileApi`, fixa el context autenticat i només confirma el 201 esperat. No reutilitza
estat ni repositoris de Perfil. `ReportViewModel` gestiona motiu, enviament únic i errors
sense `BuildContext`; `ReportScreen` crea/allibera el ViewModel i l’esborrany.
La composició injecta el repositori real i connecta callbacks del perfil i la fitxa
al navegador de la secció. No es duplica l’estat d’inscripcions ni es modera contingut
al client. [Contracte i proves](report-content.md), DP-107.

### Alertes de text (#329)

`AdminEvent` transporta motiu, puntuació i data del backend; el mapper en valida el
protocol i preserva la diferència entre anàlisi vigent i alerta retinguda sense data.
`AdminTextModerationNotice` només presenta aquestes dades i es reutilitza a la cua
prioritària, Backlog i detall. Els repositoris/ViewModels existents conserven paginació,
ordre i sessió; no es duplica l’estat ni s’analitzen textos al frontend.
[Estats, proves i límits](admin-text-alerts.md), DP-105.

### Alertes d’imatges (#331)

`AdminImageAnalyzer` exposa una tasca cancel·lable local; `AdminImageScanViewModel`
valida el resultat i només confirma el flag retornat per `AdminImageScansRepository`.
L’adaptador HTTP comparteix els guards admin. La pantalla reutilitza la cua paginada
i la fitxa de #337. Un worker NSFWJS amb model incorporat es construeix a
`tool/admin_image_scan/` i només s’inclou al panell; Dart l’aïlla amb import condicional.
Sense imports web al client natiu, ni inferència remota, ni canvis al backend.
[Flux, contracte, reproducció i límits](admin-image-alerts.md), DP-103.

### Compte desactivat (#322)

`AuthSessionViewModel`, a `features/auth`, és propietat d’`AuthGate`: observa el repositori,
exposa l’estat de sessió/avís i tanca Firebase sense permetre tornar al contingut privat si
el tancament falla. `AuthSessionAccess` proporciona un scope opac per sessió real i
`AuthSessionFailure` l’associa al rebuig; una resposta antiga no invalida un altre inici de sessió.
`ApiClient` conserva bearer i scope en un `ApiRequestContext` immutable per a les peticions
HTTP que reutilitzen un token; els repositoris delegats capturen el seu propi context vigent.
Observa el contracte HTTP i crida un callback injectat,
sense importar features. Els repositoris que retenien headers comparteixen aquest context.
`main.dart` connecta aquest callback amb l’adaptador Firebase. El repositori també propaga
els rebutjos de sincronització i impedeix repoblar la memòria cau des d’una sessió antiga.
La vista mostra l’avís i els controls, i la composició elimina les rutes privades de l’antic
compte, inclòs el xat del navegador arrel. [Guia i límits](deactivated-account.md), DP-102.

### Moderació d’usuaris (#340)

`AdminUsersRepository` i els models de compte/moderació són Dart pur dins `features/admin/`.
`HttpAdminUsersRepository` valida el protocol publicat de #339/#175. Comparteix amb el
repositori d’esdeveniments `AdminModerationApi` (bearer, vigència de sessió i errors tipats)
i els lectors bàsics de `admin_json.dart`, sense moure lògica admin a `core/`.
`AdminUsersViewModel` gestiona filtres/pàgines i `AdminUserDetailsViewModel` confirma les
mutacions abans de substituir l’estat. Un resultat desat amb `firebase-synced: false` no és
una fallada de la mutació ni provoca un altre POST. El detall relacionat es torna a llegir.
La composició injecta els repositoris al panell; la sessió verificada delimita tot l’estat
privilegiat. Cada secció conserva el seu navegador. Una moderació de compte invalida les
fitxes antigues del Backlog i en refresca la llista conservant els filtres.
[Contracte i límits](admin-users.md), DP-101.

### Backlog de moderació (#337)

`AdminEventsRepository` i els models de moderació són Dart pur dins `features/admin/`.
L'adaptador HTTP usa el bearer admin i valida el protocol publicat; no depèn del catàleg mòbil.
`AdminBacklogViewModel` gestiona filtres/pàgines i `AdminEventDetailsViewModel` confirma
les accions amb el servidor. Un navegador intern conserva la llista sota la fitxa i el
shell conserva la secció amb un `IndexedStack`; perdre sessió/rol elimina aquests estats.
Vegeu [Backlog admin](admin-backlog.md), incloent el filtre sense alertes de DP-100.

### Web d'administració (#334)

`lib/main_admin.dart` és una segona entrada Flutter Web en aquest repositori. Compon
`app/admin/` i la feature `admin/` amb models/contractes purs, adaptadors Firebase/HTTP,
ViewModel de sessió i pantalles. Comparteix `core/`, tema i ARB amb l'app; el menú admin
és independent de `MainShell`. No carrega l'onboarding ni el catàleg mòbil. L'accés
només s'autoritza amb `GET /admin/me` i mai amb un rol desat al dispositiu. Cada canvi
de compte invalida les respostes pendents. Vegeu [accés i desplegament](admin-web.md).

Organitzem el projecte per funcionalitats i separem presentació, estat i dades amb un patró MVVM. Aquesta estructura orienta la implementació de la tasca #77 i les funcionalitats següents. Ja existeixen l’arrencada, el tema, el menú, l'accés amb comptes de demostració i la llista d'activitats amb dades de demostració i capçalera fixa.

La qualitat depèn de respectar les responsabilitats i revisar els canvis, no del nombre de carpetes. No creem implementacions fictícies, dependències o capes que encara no necessitem.

Les tasques #75 i #82 afegeixen el detall i les inscripcions compartides entre llista i detall. Vegeu `docs/activity-details.md` i `docs/event-enrollment.md` per seguir els fluxos i integrar l'agenda. La història #31 (tasca #93) permet crear activitats no oficials des d'Inici; vegeu `docs/create-activity.md`.

## Responsabilitats

| Ubicació | Responsabilitat |
| --- | --- |
| `lib/main.dart` | Arrencar l’aplicació i triar la implementació del repositori d'accés. |
| `lib/app/aprop_app.dart` | Configurar l’aplicació i passar les dependències a la navegació. |
| `lib/app/navigation/` | Porta d'accés (`AuthGate`), menú, navegació i connexió amb les pantalles. |
| `lib/app/theme/` | Colors, tipografia i estils compartits. |
| `lib/core/widgets/` | Components genèrics compartits entre funcionalitats. |
| `features/activities/models/` | Models de dades en Dart, preferentment immutables. |
| `features/activities/repositories/` | Contractes per obtenir o modificar dades; sense transport ni widgets. |
| `features/activities/data/` | Implementacions dels repositoris, dades de demostració i, més endavant, adaptadors del backend. |
| `features/activities/presentation/screens/` | Pantalles que mostren l’estat i reben interaccions. |
| `features/activities/presentation/view_models/` | Estat de la pantalla i coordinació de les accions amb els repositoris. |
| `features/activities/presentation/widgets/` | Targetes i components propis de les activitats. |
| `features/auth/` | Inici de sessió, registre i sessió, amb les mateixes capes que `activities/`. |
| `features/assistant/` | Conversa amb l'assistent cultural («Assistent»), interpretació de consultes i recomanació d'activitats. |
| `features/profile/` | Perfil propi, edició de detalls i preferències de Configuració, amb les mateixes capes i repositoris per compte. |
| `features/push/` | Notificacions push (#265): registre del mòbil al backend i pushes rebuts o tocats; només Android. Vegeu [Notificacions push](push-notifications.md). |
| `features/attendance/` | «Com va anar?» (#64): respostes d’assistència compartides per l’Agenda i les valoracions; el «Sí», el «No» i «sense resposta» es llegeixen de `GET /events/{id}/enrollment` (#319, DP-068). |
| `features/activity_chat/` | Xat de cada activitat entre les persones apuntades (#148): missatges, enviament i refresc periòdic. Vegeu [Xat de l’activitat](activity-chat.md). |
| `features/notifications/` | #130 reutilitza la bústia i la fitxa compartida per a recomanacions, amb categories traduïdes i sense autoinscripció ([flux](recommendation-notifications.md)). Bústia d’Avisos, filtres, lectura i respostes d’amistat confirmades mitjançant el contracte compartit de Perfil, separats de l’enviament de notificacions. |
| `assets/images/` | Fotografies i imatges de contingut. |
| `assets/branding/` | Logotip i recursos d’identitat d’AProp!. |
| `assets/icons/` | Icones de tercers que no ofereix Material, com el logotip de Google. |
| `test/features/activities/` | Proves del model de presentació i la UI d’activitats. |
| `test/features/assistant/` | Proves del model (R12), repositori de demostració, ViewModel i pantalla de l'assistent. |
| `test/features/activity_chat/` | Proves del repositori HTTP, el ViewModel (refresc, pausa, paginació, límit en runes) i la pantalla del xat. |
| `test/features/auth/` | Proves dels ViewModels, validacions, repositori de demostració i pantalles d'accés. |
| `test/app/` | Proves del recorregut complet de l'aplicació, com entrar, registrar-se i tancar la sessió. |

El xat d’una activitat s’obre des de la fitxa: `MainShell._openActivityChat` posa `ActivityChatScreen` al navegador arrel, per sobre de la barra inferior, com el xat de l’Assistent.

`AuthGate` mostra `LoginScreen` si no hi ha sessió, `VerifyEmailScreen` si l'usuari encara no ha verificat el correu i `MainShell` si tot és correcte; el detall és a [Accés i sessió](#accés-i-sessió).

`MainShell` receives the signed-in user, sign-out action and the shared activity/enrollment repository contracts from `AuthGate`. It owns `ActivitiesViewModel` and the account's shared `EnrollmentViewModel`. Each of the five sections has a nested `Navigator` inside the existing `IndexedStack`; the single bottom navigation bar remains outside those navigators. Section roots own their AppBars. `NavigatorPopHandler` sends system back actions only to the active section. Switching sections preserves each history; popping a detail reveals the original list and scroll position.

**Pestanyes (#273, DP-060):** la secció 0 («Inici») mostra `DiscoverScreen` amb la capçalera «AProp!», el «+» (`_openCreateActivity`) i la lupa (`_openDiscoverySearch`); la secció 2 («Mapa») mostra `ActivitiesScreen`. El botó «Assistent» surt a totes dues.

**Xat a pantalla completa (#261):** `MainShell._openAssistant` manté `/assistant` al navegador de la pestanya des d’on s’obre (Inici o Mapa) i amaga `bottomNavigationBar` mentre espera que aquesta ruta acabi. `_isAssistantOpen` és estat local de presentació, no estat del ViewModel ni del repositori. El bloc `finally` restaura la barra si el shell continua muntat, tant amb la fletxa com amb el retorn del sistema o una drecera de l’assistent. No es crea un navegador global ni es desmunten les seccions, els filtres o els ViewModels compartits. Obrir una fitxa recomanada conserva el flux sense barra fins que es tanca el xat (DP-048); les fitxes obertes des de les seccions mantenen la navegació habitual. El camp de consulta continua utilitzant el redimensionament i l’àrea segura de `Scaffold`/`SafeArea`, també amb el teclat obert. Les proves de `test/app/assistant_navigation_test.dart` cobreixen retorn, desplaçament, teclat, dreceres, resposta tardana i fi de sessió; `assistant_flow_test.dart` cobreix conversa, fitxa i inscripció compartida.

**Dictat de l’assistent (#124 / #369):** `AssistantViewModel` rep per constructor (obligatori) un `SpeechRecognizer` (contracte a `repositories/`); `DeviceSpeechRecognizer` (a `data/`) adapta `speech_to_text`, el crea `MainShell` i les proves usen un fake. La pantalla conserva la transcripció editable fins que s’envia; s’envia amb `by-voice: true` només si no s’ha modificat, i si la persona l’ha reescrit va com a text escrit (`by-voice: false`). El locale de reconeixement prioritza l’idioma actiu de l’app, després `ca` quan el dispositiu el té instal·lat, i si no el locale predeterminat del servei. Android declara `RECORD_AUDIO` i la consulta del `RecognitionService`; la inicialització passa `androidNoBluetooth` per evitar una petició innecessària de `BLUETOOTH_CONNECT` (el connector només comprova la concessió del micròfon, així que és una mesura inofensiva, no la causa de cap error). El dictat va entrar a develop amb la PR #88 (tasca #124), però es va perdre en reescriure's l'historial de develop; la #369 el restaura. iOS declara l’ús del micròfon i del reconeixement de veu. Un resultat d’inicialització denegat es mostra com a estat de permís.

`ActivitiesScreen` (Mapa tab, #274) shows the full-screen map with `MapFilterBar` floating on top (search field and filter chips); if Google Maps cannot be drawn, the list takes the map's place. Its `ListenableBuilder` observes the list ViewModel. `ActivityCard` invokes a callback, the screen forwards the activity ID through `onActivitySelected`, and `MainShell` opens `activityDetailsRoute`. Features do not import app navigation. Header callbacks remain disabled until their features are implemented.

`ActivityDetailsScreen` receives an activity ID and repository contract, creates and disposes `ActivityDetailsViewModel`, and renders its loading, error, not-found or loaded state. It reloads if its ID or repository changes. `ActivityRepository.getActivityById` returns null for a missing event and throws on a data-access failure. Detail loading does not depend on a previously loaded catalogue. The same entry point can be wired to Agenda, map, search or notifications through callbacks. See [the integration guide](activity-details.md).

## Flux de dades

### Activitats retirades — #323

`ActivityState` representa l'estat rebut del servidor; retirada, cancel·lació i inscripció són
conceptes separats. El mapper compartit descodifica `state`. `EnrollmentViewModel` propaga els
estats terminals confirmats sense eliminar la inscripció, i `EnrollmentAction` en presenta l'efecte.
La composició refresca l'Agenda/mapa quan coneix una retirada nova. Els avisos reutilitzen l'estat
del context sense inventar un tipus de notificació; conserven el text original amb el motiu
quan el tipus intern de moderació no és al catàleg configurable. La part administrativa reutilitza
`AdminEventDetailsViewModel` i `HttpAdminEventsRepository.withdraw` de #337, sense duplicar el diàleg.
Vegeu [contracte i proves](withdrawn-activities.md), DP-096.

### Talaia — Taiga #111

L'importador del backend exposa Talaia a través dels repositoris de catàleg, mapa i inscripcions.
El mapper compartit identifica el namespace reservat `talaia:` abans de normalitzar categories i
assigna `ActivitySource.external`. La UI només consulta aquest valor del model; no coneix tags
JSON ni crea peticions externes. `ActivitySourceLabel` i `ActivityMarkerKind.external` mantenen la
procedència entre pantalles, sense duplicar catàleg ni estat d'inscripció.
Vegeu [contracte i proves](talaia-events.md) i DP-094.

### Historial d'experiència — Taiga #220

`XpHistoryRepository`, a `features/profile`, separa la lectura paginada de l'historial propi del
perfil i del càlcul de nivell. `HttpXpHistoryRepository` reutilitza `ProfileApi` per fixar bearer
i compte; `xp_history_json_mapper.dart` valida el protocol i converteix les accions públiques.
`XpHistoryViewModel` conserva el snapshot i els estats de consulta/continuació; el refresc invalida
les continuacions antigues. No es calcula l'XP total ni es modifiquen perfils, inscripcions o avisos.

`main.dart` injecta HTTP a través d'`APropApp` i `AuthGate`; Demo té historial buit per defecte.
`ProfileScreen` emet un callback, i `MainShell` obre `/profile/xp-history` al navegador de Perfil.
`XpHistoryScreen` crea/allibera el ViewModel i el substitueix si canvien repositori o compte.
Vegeu [Historial d'experiència](xp-history.md) i DP-093.

```text
Pantalla i widgets
       │ mostren estat i envien accions
       ▼
    ViewModel
       │ depèn d’un contracte de repositori
       ▼
Contracte de repositori
       ▲ implementat per
       │
Repositori de demostració / Repositori del backend
```

La composició a `app/` tria i injecta la implementació del repositori. Així podrem substituir les dades de demostració sense reescriure els widgets. No hi ha encara un gestor d’estat extern ni un client HTTP incorporats; afegirem les dependències quan les utilitzem.

## Regles de dependència

1. Els widgets no contenen dades hardcoded del catàleg, peticions HTTP ni regles de negoci. Les dades d’exemple viuen a `data/`.
2. Els ViewModels reben el contracte del repositori pel constructor. No reben `BuildContext`, no creen widgets i no instancien el repositori concret.
3. Models i contractes no depenen de Flutter, de la navegació ni del format JSON d’una API. La conversió del backend a models pertany a `data/`.
4. Les implementacions de dades no importen pantalles ni ViewModels.
5. `core/` no importa `features/` ni `app/`. Un component específic d’activitats es queda a `activities/presentation/widgets/`.
6. Les funcionalitats no importen `app/`; la navegació i la composició connecten les funcionalitats des d’`app/`.
7. Entre funcionalitats es poden compartir models i contractes explícits. No s’importa la pantalla, el ViewModel o el repositori concret d’una altra funcionalitat per reutilitzar el seu estat.
8. `EnrollmentRepository` és la font compartida d'inscripcions per usuari. Llista i detall comparteixen un `EnrollmentViewModel`; l'agenda consumeix el mateix contracte des del seu propi `AgendaViewModel` (vegeu `docs/calendar.md`). No mantenim booleans independents en cada pantalla.

L’estat visual local, com l’índex del menú actual, pot utilitzar `setState`. La càrrega d’activitats, els errors i les accions del catàleg es coordinaran des del ViewModel. Qui creï un recurs que requereixi alliberament també ha de gestionar-ne el cicle de vida.

## Implementació de la tasca #77

Afegirem els fitxers a mesura que els implementem, amb noms consistents:

```text
activities/models/activity.dart
activities/repositories/activity_repository.dart
activities/data/demo_activity_repository.dart
activities/presentation/view_models/activities_view_model.dart
activities/presentation/screens/activities_screen.dart
activities/presentation/widgets/activity_card.dart
activities/presentation/widgets/activity_badges.dart
activities/presentation/widgets/activities_header.dart
```

La UI segueix el mockup aprovat: capçalera, controls de filtratge, selector de vista i targetes amb fotografia, informació i procedència. Les activitats d’usuaris incorporen informació de la persona creadora quan correspongui. Els controls pendents es mostren desactivats i «Llista» és la vista seleccionada. Evitem anticipar tot el model conceptual del sistema.

Cal revisar els criteris de Taiga per delimitar què implementa #77 i què correspon a altres tasques: mapa, filtres, inscripcions, detall, assistent i perfil. La presència d’un control en el mockup no implica que la seva funcionalitat estigui acabada.

## Accés i sessió

La història d'inici de sessió, registre i tancament de sessió es troba a `features/auth/`:

```text
auth/models/app_user.dart
auth/models/auth_failure.dart
auth/repositories/auth_repository.dart
auth/data/demo_auth_repository.dart
auth/presentation/view_models/login_view_model.dart
auth/presentation/view_models/register_view_model.dart
auth/presentation/view_models/auth_validators.dart
auth/presentation/view_models/auth_failure_message.dart
auth/presentation/view_models/verify_email_view_model.dart
auth/presentation/screens/login_screen.dart
auth/presentation/screens/register_screen.dart
auth/presentation/screens/verify_email_screen.dart
auth/presentation/widgets/password_field.dart
auth/presentation/widgets/auth_submit_button.dart
auth/presentation/widgets/google_sign_in_button.dart
auth/presentation/widgets/auth_secondary_action.dart
auth/presentation/widgets/auth_link_prompt.dart
auth/presentation/widgets/auth_status_message.dart
app/navigation/auth_gate.dart
```

`AuthRepository.authStateChanges()` és l'única font de la sessió: emet l'usuari actual en subscriure-s'hi i cada canvi posterior. `main.dart` crea el repositori, `APropApp` el passa a `AuthGate` i aquest decideix què es mostra. Per això les pantalles no naveguen en iniciar o tancar la sessió. L'única excepció és `RegisterScreen`, que es tanca després d'un registre correcte perquè quedi visible la pantalla que `AuthGate` ja mostra a sota.

Les operacions del repositori llancen `AuthFailure` quan l'error es pot explicar a l'usuari. Cada implementació hi tradueix els seus errors, i els ViewModels els converteixen en missatges en català. Els ViewModels també validen els camps abans de cridar el repositori i guarden l'error de cada camp. Quan l'usuari modifica un camp, se n'esborra l'error i també el missatge general; tot es torna a comprovar en enviar el formulari.

Criteris de Taiga aplicats: confirmació de contrasenya en el registre; contrasenya de mínim 8 caràcters amb majúscula, minúscula, número i caràcter especial; nom d'usuari únic; inici de sessió amb nom d'usuari o correu; i rebuig de credencials incorrectes.

L'aplicació queda bloquejada fins que l'usuari verifica el correu. El registre envia el correu de verificació i, mentre `AppUser.emailVerified` és fals, `AuthGate` mostra `VerifyEmailScreen` en lloc de l'app, també en tornar a iniciar la sessió o obrir l'aplicació. La pantalla permet comprovar de nou la verificació, tornar a enviar el correu i tancar la sessió, per si l'usuari s'ha equivocat de correu. Per no reenviar el correu sense parar, el botó d'enviar espera 60 segons en obrir la pantalla i després de cada enviament correcte (Firebase rebutja els reenviaments més seguits). `DemoAuthRepository` no envia cap correu: la comprovació simula que l'usuari ha obert l'enllaç.

Cada pantalla crea el seu ViewModel amb el repositori que rep i l'allibera en tancar-se. `LoginScreen` obre `RegisterScreen` amb el mateix repositori. El tancament de sessió és a Perfil → Configuració; el ViewModel espera la confirmació d'Auth i presenta un error si falla.

Integració pendent:

- `FirebaseAuthRepository`, amb accés per correu i amb Google, que substituirà `DemoAuthRepository` a `main.dart`.
- Verificació amb Firebase: enviar el correu amb `sendEmailVerification`, comprovar-la amb `reload` i escoltar `userChanges` (`authStateChanges` no avisa de la verificació). Després de verificar cal demanar un token nou perquè el backend vegi `email_verified`.
- El backend ha de rebutjar les peticions d'usuaris sense el correu verificat; el bloqueig del frontend no n'hi ha prou.
- Alta de l'usuari al backend en registrar-se i consulta del perfil, amb el nom d'usuari, en iniciar la sessió.
- Un endpoint del backend que obtingui el correu a partir del nom d'usuari, o que faci ell mateix l'inici de sessió.
- Primer accés amb Google: una pantalla per triar el nom d'usuari. Per això `AppUser.username` pot ser nul.
- El token de Firebase per a les peticions autenticades de la resta de funcionalitats.

La recuperació de contrasenya és una altra història i no forma part de l'Sprint 1.

## Enrollment — Taiga #82

`EnrollmentRepository` is a pure-Dart contract with `enroll(...)` and `watchEnrolledActivityIds(userId)`. The latter emits an initial immutable snapshot and subsequent confirmed changes. Enrollment is idempotent and expresses an intention to attend; attendance, reminders and unenrollment remain separate operations.

`AuthGate` owns the shared activity and demo enrollment repositories unless callers inject alternatives through `APropApp`. It retains them across sign-outs and disposes only repositories it creates. `MainShell`, keyed by account ID, owns an `EnrollmentViewModel` for the signed-in user, loads it and disposes it when the account changes. The list and detail route receive that same ViewModel.

`EnrollmentAction` renders initial, loading, pending, confirmed and retry states for both surfaces. List cards expose independent image/title navigation and enrollment actions. Confirmed plans are never cleared by a failed refresh, and a write is not displayed as successful before confirmation. Pending responses cannot notify a disposed ViewModel or another account.

Calendar integration must use the same repository instance and user ID through its own ViewModel; it must not import the activity presentation ViewModel. The demo repository is memory-only and validates event IDs against the catalogue. The authenticated backend adapter and calendar wiring are tracked in DP-010; no API endpoints or DTOs have been assumed.

## Avisos — Taiga #86

`NotificationRepository` és el contracte en Dart pur per consultar els avisos rebuts, confirmar-ne la lectura i respondre una sol·licitud. `HttpNotificationRepository` rep `ApiClient` i el contracte `ActivityDetailsRepository`; obté el UUID real de `/users/me`, valida la identitat sol·licitada i consulta `/notificationtypes` i la bústia. El mapping JSON és a `data/notification_json_mapper.dart`; models i ViewModel no coneixen HTTP ni IDs de tipus. `DemoNotificationRepository` conserva exemples separats per compte, sense modificar inscripcions. A l’Sprint 2, #164/#193 integren les respostes d’amistat amb HTTP i un contracte compartit amb Perfil; els límits del servidor es conserven a DP-066.

`AuthGate` crea o rep el repositori compartit, i `MainShell` l'injecta a `NotificationsScreen`. La pantalla crea i allibera el seu `NotificationsViewModel`. Els widgets no fan peticions ni contenen avisos de demostració. El ViewModel ordena i filtra, controla les operacions pendents i només confirma lectura/resposta després de l'èxit del repositori. Un error de recàrrega conserva els avisos ja carregats.

La navegació surt per `onActivitySelected` i `onPersonSelected`; la feature no importa cap pantalla ni ViewModel d'una altra feature. La fitxa s'obre amb la ruta i les inscripcions compartides. La composició aporta el callback de perfil quan la destinació està disponible; respondre una petició no depèn d’aquell callback. Cada filtre conserva el desplaçament i tornar d'una fitxa conserva l'estat. `TickerMode` atura les animacions de les seccions no visibles sense destruir-ne els navegadors.

Els colors addicionals de les etiquetes s'injecten des d'`AppTheme` amb `NotificationBadgeTheme`. La fila de filtres es pot desplaçar en pantalles estretes o amb text ampliat. Vegeu `docs/notifications.md` per seguir els fitxers i les proves.

El context d’activitats/persones es consulta una vegada per ID únic i refresc, amb màxim quatre peticions
simultànies. L’avís conserva la seva referència si el context falla o ja no existeix; un tipus desconegut
continua a «Tots». La lectura comprova destinatari i confirma `POST /read` abans de canviar la UI. Aquesta
comprovació al client no substitueix l’autorització pendent al servidor. Identitat, errors, límits i
dependències de generació/zona horària es documenten a `docs/notifications-backend.md`, DP-039/DP-023.

## Descobreix i cerca — Taiga #96

La descoberta i la cerca viuen dins de `features/activities/`, reutilitzant `ActivityCard`, `EnrollmentAction` i el detall. `DiscoveryRepository` declara `getFeed` i `searchActivitiesPage`; `DiscoveryFeed` i `ActivitySearchPage` són snapshots immutables en Dart pur, amb estats de disponibilitat per secció, total de cerca i continuació. Els ViewModels no coneixen HTTP, JSON, widgets ni `BuildContext`.

`HttpDiscoveryRepository` comprova el compte amb `/users/me`, fixa el bearer i consulta preferències/recomanacions i populars en paral·lel. Les dues seccions poden fallar separadament; preferències buides són un estat propi. No es fabriquen propostes personalitzades des del catàleg. `DiscoverViewModel` conserva la secció confirmada que ha fallat i actualitza la resta. Errors d’autenticació continuen globals. Demo manté els exemples del mockup.

`ActivitySearchViewModel` espera 350 ms mentre s’escriu i permet enviar immediatament. Cerca des de 0, total del servidor, continuacions serialitzades, deduplicació per ID, error/reintent de pàgina i invalidació per revisió. Canviar/esborrar la consulta o sortir invalida respostes; refrescar també invalida una continuació pendent. Les pantalles creen/alliberen els ViewModels i la UI reutilitza `ActivityListPagination`.

`AuthGate` injecta el repositori a `MainShell`, que compon Descobreix, `/discover/search` i les rutes de detall dins del mateix navegador de secció. Tornar conserva consulta, pàgines i scroll. Les dues pantalles reben el mateix `EnrollmentViewModel`; apuntar-se es confirma amb la font compartida d’Inici, detall i Agenda. «Persones» s’incorpora a #162; el test d’interessos conserva el seu flux separat. Vegeu `docs/discovery-backend.md`, DP-041/DP-024 per al contracte i els límits del ranking del servidor.

### Cerca de persones — Taiga #162

`UserSummary`, `UserSearchPage` i el contracte `UserSearchRepository` viuen a `features/profile/`, perquè representen dades públiques d’usuaris. Els adaptadors HTTP i Demo són a `profile/data/`; Demo reutilitza les mateixes identitats que `DemoPublicProfileRepository`.

La presentació es manté al cercador existent de `features/activities/`: `ActivitySearchScreen` crea/allibera `ActivitySearchViewModel` i `UserSearchViewModel`, i els observa amb un `Listenable` compartit. Només importa models/contractes de Perfil, no pantalles, ViewModels o adaptadors d’una altra feature. Cada cerca té estat i revisions pròpies; la consulta visible es comparteix en canviar de mode i s’invalida l’estat d’aquell mode només si ha canviat. `UserSearchResults` mostra resum, files accessibles i continuació, sense crides HTTP ni càrrega de perfils per fila.

`main.dart` injecta l’adaptador HTTP passant per `APropApp` → `AuthGate` → `MainShell`. El callback `onUserSelected` obre el perfil públic dins del mateix navegador de secció, amb comprovació de ruta activa; el cercador queda muntat. El resultat propi obre la pestanya Perfil i conserva la pila d’origen. Els `PageStorageKey` dels resultats conserven el scroll. La selecció de persones només s’habilita amb repositori i destinació de perfil disponibles. Vegeu [el contracte i els recorreguts](user-search.md).

## Perfil propi i Configuració

**Preferències d’avisos (#132):** `ProfileSettings` representa la privacitat; `NotificationPreferences`
és un snapshot immutable independent dels avisos rebuts i dels filtres d’Avisos. El mateix contracte
`ProfileSettingsRepository` consulta i modifica tots dos recursos amb mètodes explícits.
`ProfileSettingsViewModel` manté càrrega/error separats i reutilitza el guard d’escriptura i el reintent
de #199; la UI no manté booleans de negoci. Un error dels avisos no impedeix editar la privacitat,
ni a l’inrevés. L’adaptador mapeja IDs de `/notificationtypes` pels noms del protocol, conserva IDs
desconeguts i valida la lectura de `/users/me/settings` posterior al PATCH parcial. No es confon
un 200 de `UserProfile` amb la confirmació d’`allowed-notif-types`. Vegeu [la guia](notification-settings.md), DP-084.

**Visibilitat dels plans (#199):** es reutilitzen `ProfileSettingsScreen` i `ProfileSettingsViewModel`
(els noms de Configuració al projecte), sense afegir pantalles paral·leles. `SettingsPreferenceTile`
representa el valor confirmat, progrés textual i error amb reintent. La intenció fallida es guarda al
ViewModel, no al widget; el reintent repeteix aquell valor. Els errors de preferència són independents
dels d’idioma/compte. Des de #376, l'idioma no activa el bloqueig global:
el ViewModel conserva la cua d'última elecció i l'adaptador HTTP serialitza
idioma, privacitat, avisos i antelació per no sobreescriure Settings al servidor.
Cada torn fixa la sessió abans d'esperar i inclou lectura, escriptura i confirmació;
també s'allibera si falla. La UI no crea cap cua ni fa peticions.
`HttpProfileSettingsRepository` comprova identitat i valor retornats pel PATCH. L’accés a plans aliens
continua depenent de `plans-visible` i de l’autorització del servidor, no del switch local d’un altre
compte. Vegeu [el flux i els límits](plan-visibility.md), DP-078.

`features/profile/` té models i contractes en Dart pur, adaptadors Demo/HTTP, ViewModels i presentació. Comparteix models i contractes d’Auth/activitats; no importa els seus widgets ni ViewModels. L’adaptador HTTP reutilitza el mapper d’activitats de la capa de dades. `ProfileRepository` separa metadades, activitats creades, edició i avatar; les inscripcions no s’interpreten com assistència. `ProfileCapabilities` indica els camps i col·leccions disponibles. `ProfileSettingsRepository` declara les preferències suportades i si són persistents.

`AuthGate` crea/injecta els dos repositoris i els conserva durant l’execució. `MainShell`, identificat pel compte, crea i allibera `ProfileViewModel`, com ja fa amb el catàleg i les inscripcions; el refresca en entrar a Perfil perquè reflecteixi activitats creades des d’Inici. `ProfileScreen` conserva només la pestanya local i observa aquest ViewModel. El panell d’edició comparteix el mateix estat; cap perfil no es duplica dins d’un widget.

`ProfileSettingsScreen` crea/allibera el seu `ProfileSettingsViewModel`; les escriptures se serialitzen per evitar sobreescriure snapshots concurrents. Idioma, tema i serveis no disponibles es mostren explícitament pendents. El callback de tancament de sessió ara retorna `Future<void>` i es confirma/gestiona sense navegar des del ViewModel. `MainShell` compon la ruta `/profile/settings`, les fitxes i el diàleg de copiar el nom d’usuari al navegador de Perfil.

`ProfileApi` captura el bearer de cada operació i valida l’UUID real i l’UID del compte contra `/users/me`. Les escriptures i la consulta de creades retenen aquelles capçaleres; no s’inventen UUID ni s’envia `X-User-ID`. Els DTOs es converteixen només a `data/`. El ViewModel conserva les col·leccions si falla una recàrrega i fusiona una col·lecció que arriba tard amb els detalls confirmats; els callbacks després de `dispose` s’ignoren.

`ProfileImagePicker` retorna bytes immutables o `null` en cancel·lar. `GalleryProfileImagePicker` encapsula `image_picker`; `MainShell` l’injecta només si el repositori suporta avatar. Un fitxer recuperat després d’una interrupció d’Android no es puja automàticament a un compte diferent. `ApiClient.postMultipart` comprova el límit del cos complet quan s’indica i permet retenir les capçaleres de l’operació. `ContentImage` és el component compartit per portades i avatars, sense enviar tokens al servidor d’imatges.

L’autoria usa IDs, mai noms; crear una activitat i compartir el perfil utilitzen el nom/username confirmats del `ProfileViewModel`. Colors de nivell centralitzats a `AppTheme` mitjançant `ProfilePalette`. Quan `/users/me` informa el contracte de nivells, el perfil propi dibuixa les cinc insígnies i la barra; sense aquests camps només es mostra l’XP. El perfil aliè no mostra la secció. Decisions DP-032/DP-033/DP-040 i guia a `docs/profile-backend.md`.

## Filtres d’Inici — Taiga #87

`ActivityFilters` i `ActivityDateRange` són valors immutables en Dart pur. `ActivitiesViewModel` conserva
el catàleg i és l’únic propietari dels filtres confirmats. `getActivitiesPage(filters: …)` aplica la
consulta a la font abans de paginar. Canviar-la buida les pàgines anteriors i invalida respostes antigues;
actualitzar sense canviar-la conserva les dades si falla.

`ActivitiesScreen` obre els panells reutilitzables Dates/Categories. Cada panell té un esborrany local;
només Aplicar retorna una selecció confirmada. La pantalla aplica el mateix valor als resultats de
`ActivitiesMapViewModel`, sense duplicar-lo ni tornar a demanar la zona. La ruta modal cobreix la barra
inferior i es retira quan desapareix el compte propietari. Widgets i ViewModel respecten les capes
existents; no s’afegeixen paquets ni repositoris concrets a presentació.

Les fonts diferents i metadades incompletes del mapa continuen a DP-029; l’abast provisional del
filtratge i el contracte pendent es registren a DP-035/DP-038. `getFilterCategories()` carrega les opcions
de la mateixa font: el ViewModel en gestiona càrrega/error/reintent i el panell només conserva l’esborrany.
L’adaptador HTTP resol les etiquetes a IDs reals, combina consultes d’una categoria com OR (màxim quatre
simultànies), elimina IDs d’activitats duplicats i conserva totes les categories d’una activitat en un
snapshot immutable. Cap crida HTTP ni mapping d’IDs als widgets. Vegeu `docs/inici-server-filters.md`.

## Llista paginada d'Inici

`ActivityRepository.getActivitiesPage` retorna un `ActivityPage` immutable amb el lot i la continuació,
amb índex inicial 0. HTTP, Demo i Combined comparteixen aquest contracte; `getActivities()` es conserva
per als consumidors existents. La pantalla no coneix el repositori concret.

`ActivitiesViewModel` manté cursor, catàleg carregat i projecció local, diferencia errors de càrrega,
refresc i continuació, i invalida respostes anteriors quan es refresca. La pantalla conserva les targetes
i el desplaçament en afegir pàgines. `ActivityImage` resol la presentació d'assets i `Activity.imageUrl`
a llista, fitxa i previsualització del mapa. Vegeu `docs/inici-list-backend.md` i DP-037. La integració
dels filtres al servidor queda fora d'aquesta primera tasca.

## Recursos i dependències

Els recursos van a `assets/`, fora de `lib/`. Les fotografies de demostració i l’avatar són a `assets/images/`, declarat a `pubspec.yaml`. S’han preparat amb la vista «Llista» aprovada com a referència; representen contingut fictici, no fotografies verificades d’esdeveniments reals. La procedència i els prompts es documenten a `docs/demo-assets.json`. `assets/branding/aprop_logo.png` és una còpia sense modificacions del logotip aprovat `output/logo/aprop-logo-oficial.png` de la carpeta PES i es conserva com a original. #262 afegeix `aprop_logo_transparent.png`, sense el fons crema opac i amb menys marge, per integrar-lo amb les superfícies clares de l’app. `APropLogo`, a `lib/core/widgets/aprop_logo.dart`, centralitza l’asset, l’ajust de proporcions i l’etiqueta accessible; Inici i Login el reutilitzen sense dependències de `core/` cap a `app/` o `features/`. `assets/branding/` ja està declarat a `pubspec.yaml`; no hi ha paquets nous. Vegeu `docs/branding.md` i DP-047. `assets/icons/google_g.png` és el logotip «G» de Google per al botó d'accés: s'ha retallat de `Theme=Light, Show text=No, Shape=Square` (PNG @4x) del paquet oficial `signin-assets.zip` de Google Identity i se n'ha tret el fons blanc, sense modificar-ne la forma ni els colors.

Afegim paquets només quan hi ha codi que els necessita i revisem també el lockfile. Els endpoints, DTO i credencials es configuraran amb el contracte real del backend; no els inventem per completar el frontend.

## Ampliació i revisió

Les futures funcionalitats tindran carpetes pròpies sota `features/` quan comencem a implementar-les, com ja fan `agenda/` i `profile/`. Seguim el mateix patró i compartim només el que té sentit. Si apareix lògica de negoci complexa o repetida entre ViewModels, podem afegir casos d’ús després de revisar la necessitat.

La interfície de l’aplicació és en català. Revisem els mockups, la llegibilitat, els estats de càrrega/buit/error i les interaccions abans de marcar una tasca com a completada. Les proves comproven comportaments; una PR amb dades de demostració ha d’indicar explícitament la integració pendent.

### Acceptació d’amistat — Taiga #164

`ReceivedFriendRequest` i `FriendRequestResolution` són models immutables en Dart pur de Perfil.
`FriendshipRepository` és la font compartida de sol·licituds rebudes i confirmacions, separada dels
snapshots de perfil i de les notificacions. `CachedFriendshipRepository` agrupa les lectures i respostes
per compte/sol·licitud, conserva només resultats confirmats i publica un stream per compte; un GET antic
no pot reintroduir una sol·licitud resolta. Els adaptadors HTTP/Demo defineixen l’accés a les dades.

`main.dart` injecta una mateixa instància HTTP a `APropApp` i `HttpNotificationRepository`. La composició
la passa per `AuthGate` i `MainShell` als ViewModels de Perfil i Avisos. Al mode Demo, `AuthGate` crea i
allibera una instància compartida; els perfils projecten el recompte des de la base i les acceptacions,
sense increments acumulatius. Els ViewModels s’alliberen de les subscripcions al `dispose`.

La pantalla de perfil només invoca `performFriendAction`; el seu ViewModel distingeix enviament,
sol·licitud rebuda, acceptació, amistat confirmada i error/reintent. Les confirmacions actualitzen el
botó i les targetes de la bústia; els dos perfils recarreguen els comptadors del servidor. Si una càrrega
o edició ja està en curs, el refresc queda pendent; no s’incrementen comptadors als widgets o ViewModels.
La visibilitat dels plans continua depenent exclusivament de `plans-visible`.

Avisos comparteix només models i el contracte de Perfil, mai el seu ViewModel. La lectura i l’acceptació
són escriptures independents: un error de lectura no desfà una amistat confirmada. La reconciliació
entre avisos i sol·licituds usa participants i data exacta; el text lliure no dona permisos d’acció.
Vegeu [contracte, estat i límits](friend-requests.md), DP-064 i DP-066.

### Rebuig de sol·licituds — Taiga #193

S’amplia el flux de #164: el perfil exposa `rejectFriendRequest()` i totes dues respostes passen per
un únic mètode privat del seu ViewModel i el `FriendshipRepository` injectat. Avisos conserva el
mateix `respond(accept: false)`. Els widgets no decideixen ni transformen estats de domini.
El feedback de rebuig es deriva de les resolucions compartides, sense duplicar-lo en una bandera.

`ProfileHeader.secondaryAction` reserva una segona acció al costat de la principal i baixa Compartir
perfil a una fila pròpia. Només el perfil amb petició rebuda fa servir aquest paràmetre. Les dues
accions s’inhabiliten en enviar i no es sobreescriuen amb un refresc. Després de confirmar Rejected,
la targeta i el perfil es reconcilien; no es modifica amistat, comptadors ni permisos de plans.
Disseny/retorn després de rebutjar a DP-067; contracte i límits a [sol·licituds d’amistat](friend-requests.md).

### Targeta de sol·licitud rebuda — Taiga #168

`NotificationCard` delega exclusivament la presentació de la petició rebuda a
`FriendRequestNotificationActions`. La pantalla continua enviant els booleans de disponibilitat i
operació del ViewModel i reenviant el callback; ni el nou widget ni la targeta importen repositoris.
La lectura, els errors i les mutacions confirmades continuen sent estat del mateix ViewModel.

El component renderitza opcions pendents, progrés visible i resultat amb icona/text, adapta la fila
a una columna quan cal i afegeix etiquetes accessibles amb la persona remitent. La disponibilitat
visual i semàntica és la mateixa: mentre s’envia no es pot repetir l’acció. Només `friendRequest`
mostra els controls; els avisos socials genèrics no s’interpreten com a peticions. Guia i proves a
[Targeta de sol·licitud rebuda](notification-request-card.md).

### Avís d’amistat acceptada — Taiga #170

`AppNotification.friendRequestAccepted` representa l’avís que rep qui va enviar una sol·licitud,
quan l’altra persona l’accepta. És diferent de la petició rebuda que l’usuari acaba de resoldre.
`NotificationCard` reutilitza el missatge localitzat existent i afegeix «Veure perfil», amb etiqueta
accessible que identifica la persona. No té Acceptar/Rebutjar ni modifica l’amistat o comptadors.

Tant el cos com el botó passen per `NotificationsScreen._open`: lectura confirmada pel ViewModel,
comprovació de cicle de vida/compte/ruta i callback `onPersonSelected`. `MainShell` obre el perfil
al navegador d’Avisos; tornar conserva filtre, desplaçament i lectura. No s’afegeix cap repositori,
ViewModel o ruta duplicats. Si no s’injecta una destinació, no hi ha botó i el cos permet llegir.

El model tipat i Demo ja existien. L’adaptador HTTP manté Social genèric perquè el DTO no distingeix
l’acceptació. No s’interpreta el text ni s’infereix l’esdeveniment de l’amistat actual (DP-070).
Vegeu [contracte pendent i proves](accepted-friendship-notification.md).

### Eliminar una amistat — Taiga #195

`FriendshipRepository.removeFriend` i `watchRemovals` amplien la font compartida existent. Les
resolucions de sol·licituds es conserven com a historial de sessió; `confirmedFriendship` reflecteix
la relació actual i impedeix que una acceptació històrica restitueixi una amistat eliminada.
`CachedFriendshipRepository` comparteix eliminacions concurrents per compte/persona i serialitza
acceptació i eliminació de la mateixa relació. Només publica `FriendshipRemoval` després de confirmar.
Una lectura nova del servidor pot reconèixer una amistat restablerta (`reconcileFriends`);
es descarten abans les lectures anteriors al darrer canvi. Una nova petició rebuda després
d’eliminar continua sent consultable i una eliminació aliena no esborra una petició sortint.

`HttpFriendshipRepository` fixa compte i bearer amb `ProfileApi.own`, valida UUID/destinació i crida
`POST /users/{id}/unfriend`. `DemoFriendshipRepository` manté les confirmacions en memòria i els
adaptadors Demo de llista/perfils projecten aquests canvis sobre les dades d’exemple.

`FriendsListViewModel` permet eliminar només des de la llista pròpia. `PublicProfileViewModel`
permet gestionar la relació amb aquella persona. Tots dos exposen progrés i errors, filtren
respostes antigues i escolten les confirmacions; el perfil propi recarrega el recompte del repositori.
En eliminar, el perfil aliè amaga immediatament els plans i ignora lectures anteriors. Els comptadors
HTTP no es calculen restant una unitat al client: es tornen a consultar.

El diàleg i els botons són presentació reutilitzable (`friend_removal_action.dart`). La pantalla
comprova compte/instància/ruta després de confirmar; el ViewModel torna a validar la disponibilitat.
`MainShell` injecta la mateixa instància a llista i perfils, sense imports de navegació a la feature.
Ubicació de l’acció i abast de `ProfileScreen` a DP-076; guia a [Eliminar una amistat](remove-friend.md).

### Bloqueig personal — Taiga #179

`UserBlockingRepository` és el contracte de lectura i gestió dels bloquejos propis. La mateixa font
`FriendshipRepository` l’implementa per coordinar la transacció de bloqueig amb l’amistat i les peticions.
No es fa un segon POST per eliminar l’amistat: el backend ja ho garanteix en bloquejar.

`CachedFriendshipRepository` separa llista desconeguda, snapshots carregats i mutacions confirmades,
amb cache per compte, single-flight i serialització per persona. Les revisions reconcilien lectures
antigues de bloquejos i peticions. Desbloquejar només canvia el bloqueig; conserva l’absència d’amistat.
`HttpFriendshipRepository` valida el compte i la resposta; Demo reutilitza la mateixa política en memòria.

`BlockedUsersViewModel` observa snapshots i gestiona els desbloqueigs; `PublicProfileViewModel` consulta
l’estat propi i gestiona el menú. `ProfileSettingsViewModel` observa el recompte de la font compartida.
`MainShell` connecta Configuració, la llista i el perfil conservant-ne la navegació. Els widgets no fan HTTP.
Les targetes d’Avisos conserven el contingut, sense oferir Acceptar/Rebutjar sobre una persona bloquejada.

El bloqueig no implica ocultar contingut que el servidor encara no restringeix. Guia i límits a
[Bloquejar usuaris](user-blocking.md), decisions de presentació a DP-077.
