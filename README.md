# AProp! · Frontend

Aplicació mòbil per descobrir i planificar activitats culturals a Catalunya. Projecte de FiveGuys per a PES, FIB–UPC.

## Estat actual

iOS / IPA (**Taiga #289, història #222**): preparació del flux de compilació a
`tool/build_ios.sh`. **IPA de desenvolupament generada, signada, instal·lada i arrencada
al dispositiu autoritzat. Firebase/OAuth i Maps configurats localment; perfil vàlid fins
al 16/12/2026. Pendent validació funcional manual; no és distribució App Store/TestFlight.** [Requisits i procediment](docs/ios-build.md).

Denúncies admin (**Taiga #324, història #44**): cua paginada amb filtres d’estat/tipus,
fitxa completa i resolució amb motiu/confirmació. Acceptar retira l’activitat o desactiva
el compte a través del backend; els resultats incerts requereixen consultar abans de repetir.
[Contracte, arquitectura i comprovacions](docs/admin-reports.md) · DP-108.

Denúncies (**Taiga #174, història #41**): menú al perfil aliè i a activitats no oficials
alienes, motiu obligatori i enviament autenticat als endpoints reals. Inclou validació
Unicode, confirmació, duplicats i errors sense retirar ni bloquejar contingut.
[Contracte, arquitectura i comprovacions](docs/report-content.md) · DP-107.

La tasca #322 gestiona comptes desactivats: el rebuig explícit del backend o Firebase bloqueja
l’accés, tanca la sessió i mostra un avís ca/es/en. Els errors normals de permisos o xarxa
no impliquen desactivació. [Flux, arquitectura i comprovacions](docs/deactivated-account.md).

Talaia (**Taiga #111, història #100**): els esdeveniments importats mostren «Extern» i «Font: Talaia»
a llista, previsualització del mapa, fitxa i Agenda, amb pin d'estrella i llegenda. Utilitzen el catàleg
i les inscripcions existents, sense accés directe al servei extern.
[Contracte, arquitectura i proves](docs/talaia-events.md) · DP-094.

Historial d'experiència (**Taiga #220, història #68**): des de Perfil, sota la barra d'XP,
s'obre una llista privada amb l'acció, els punts i el dia de concessió. Consulta
`GET /users/me/xp-history` amb autenticació i paginació; inclou càrrega, buit, errors amb
reintent i refresc que conserva les dades confirmades. Textos ca/es/en i tema clar/fosc.
[Contracte, arquitectura i proves](docs/xp-history.md).

Preferències d’avisos (**Taiga #132**): Configuració mostra Recordatoris, Avisos socials,
Recomanacions i Cancel·lacions segons els tipus reals del servidor. Càrrega independent, confirmació
per lectura, progrés i reintent al mateix control; els avisos rebuts es conserven. La persistència
real necessita corregir el retorn anticipat de `UpdateSettings` al backend (DP-084).
[Contracte, proves i missatge per al backend](docs/notification-settings.md).

Visibilitat dels plans (**Taiga #199**): Configuració conserva el valor confirmat de «Mostrar els meus
plans» mentre desa, mostra l’estat de compartició i permet reintentar un error al mateix control.
Consulta i PATCH autenticats, sense superposar escriptures d’idioma i privacitat. El perfil aliè només
carrega plans quan `plans-visible` ho permet. [Flux, proves i pendent del backend](docs/plan-visibility.md).

Cerca de persones (**Taiga #162**): el selector «Activitats / Persones» del cercador compartit consulta `GET /users` amb autenticació, paginació, total real, càrrega, buit i error/reintent. Cada fila obre el perfil públic existent; tornar conserva consulta, mode, resultats, pàgines i desplaçament. Accessible des d’Inici i Mapa després de #273/#274. Interfície en ca/es/en, sense paquets nous ni canvis al backend. [Contracte, arquitectura i proves](docs/user-search.md).

Logotip (**Taiga #262**): Inici i l’accés comparteixen `APropLogo`, amb un PNG transparent que s’integra
amb el fons crema, conserva la composició de la marca i evita el rectangle de la imatge original.
Detalls i comprovacions a [la guia de marca](docs/branding.md).

Base Flutter amb tema compartit, accés amb compte i navegació inferior entre Inici, Agenda, Descobreix, Avisos i Perfil. L'aplicació s'obre amb l'inici de sessió, que permet entrar o crear un compte (a Firebase, amb correu o Google; al mode demo, també amb nom d'usuari). Fins que no es verifica el correu, l'aplicació mostra la pantalla de verificació en lloc del contingut. Un cop dins, Inici mostra una capçalera fixa amb el logotip, els controls i la vista «Llista» seleccionada, seguida d'una llista paginada d'activitats del backend, o del repositori de demostració quan s'injecta. Inclou estats de càrrega, error amb reintent i llista buida. Perfil mostra el perfil propi i dona accés a Configuració.

A Android i web l'accés utilitza Firebase Auth, amb correu i Google; cal generar els fitxers locals de configuració abans de compilar (vegeu [la guia de Firebase](docs/firebase-auth.md)). El primer accés amb Google demana un nom d'usuari. A iOS també s'utilitza Firebase amb la configuració local de la [guia iOS](docs/ios-build.md). A les proves injectades amb `DemoAuthRepository`, l'accés és de demostració en memòria: `laiasoler` o `laia@aprop.cat`, contrasenya `Aprop2026!`. Aquest compte és fictici i no és una credencial de Firebase. La sincronització amb el backend necessita `API_BASE_URL`; sense URL es fa servir l'adaptador local descrit a la guia.

La llista d'Inici consumeix pàgines del backend des de la pàgina 0, amb «Carregar més activitats», actualització arrossegant, reintents sense perdre targetes i fotos remotes a llista/fitxa/previsualització del mapa. Dates i Categories es passen al servidor abans de paginar; la selecció múltiple combina consultes amb IDs de `/categories`. L'ordre estable, les dates desconegudes i la verificació en producció tenen límits explícits a DP-037/DP-038. Vegeu [la guia d'integració de la llista](docs/inici-list-backend.md) i [la dels filtres al servidor](docs/inici-server-filters.md).

Event details (**Taiga #75**) open when an event image or title is tapped. The screen loads the selected event by ID, shows its description and source or creator, and handles loading, missing events and errors with retry. Bottom navigation remains available; each section keeps its navigation history and returning to the list preserves its scroll position.

Enrollment (**Taiga #82**) works from list cards and event details: «M’hi apunto» → «Apuntant…» → «Apuntat ✓». Both views share the same state, duplicate taps are ignored, and failed requests display an error and allow retry. Demo enrollments are isolated by account and survive sign-out/sign-in during the same app run; they are lost when the application restarts. The shared repository exposes confirmed activity IDs to the calendar.

Agenda (**Taiga #39 / #84**) shows a monthly calendar of the user's own plans: a dot on days with plans, today outlined and the selected day in green. Selecting a day lists its plans immediately, with a specific message for empty days and loading/error states with retry; a plan's image or title opens its details inside Agenda.

Descobreix i cerca (**Taiga #96**) consulta `/events/recommended` per a «Per a tu», `/events/popular` per a «Destacats» i `/events/search` per a la cerca paginada des de 0, amb total real i «Carregar més activitats». Preferències buides es diferencien dels errors i no bloquegen els destacats. Un refresc fallit conserva les seccions/resultats confirmats, amb avís i reintent. Les targetes, detall i inscripcions continuen compartits amb Inici/Agenda. Demo conserva les seleccions dels mockups. «Persones» s’incorpora a #162; el test d’interessos té el seu flux separat. Contracte i límits de ranking a DP-041/DP-024 i [la guia HTTP](docs/discovery-backend.md).

Avisos (**Taiga #86**) consumeix la bústia HTTP del UUID real retornat pel perfil autenticat. Conserva els filtres «Tots», «Social», «Recordatoris» i «Recomanacions», ordre cronològic i agrupació per data. Els tipus es consulten a `/notificationtypes`, sense deduir-los d’IDs fixos. Obrir un avís confirma la lectura al servidor abans de navegar al detall compartit, sense apuntar-hi l’usuari. Inclou càrrega, buit global/per filtre, error, reintent i actualització. Un avís no desapareix si la seva activitat o persona ja no està disponible; els tipus desconeguts es conserven a «Tots». A l’Sprint 2, **#164** permet acceptar sol·licituds des de la targeta social o el perfil aliè. Un repositori d’amistat compartit confirma la resposta al servidor, reconcilia Avisos i recarrega els comptadors reals dels perfils; el distintiu diu «Amiga/Amic». Les sol·licituds pendents es consulten també amb `/users/me/friend-requests`, perquè enviar-les encara no genera un avís automàtic al backend. Vegeu [el flux d’amistat](docs/friend-requests.md) i DP-066. Generació automàtica, push, autorització per destinatari i política de zona horària necessiten confirmació/backend; Render no ha respost durant la verificació (DP-039). Vegeu [la integració d’Avisos](docs/notifications-backend.md) i [el traspàs al backend](docs/notifications-backend-handoff.md).

Targeta de sol·licitud (**Taiga #168**): `NotificationsScreen` conserva el flux compartit de #164/#193 i reutilitza un component de presentació amb Acceptar/Rebutjar, progrés visible, resultat amb icona/text i errors amb reintent. Controls accessibles amb el nom del remitent i disposició adaptable a text ampliat en ca/es/en. Vegeu [el renderitzat i els estats](docs/notification-request-card.md).

Avís d’amistat acceptada (**Taiga #170**): la targeta del model `friendRequestAccepted` mostra la persona i «Veure perfil», sense accions per respondre. Confirma la lectura abans de navegar i conserva l’estat d’Avisos en tornar. Interfície i proves amb Demo/HTTP simulat; identificar aquestes acceptacions a la bústia HTTP real continua pendent d’un subtipus estructurat del backend (DP-070). Vegeu [abast i traspàs](docs/accepted-friendship-notification.md).

Rebuig d’amistat (**Taiga #193**, sobre la #164): «Rebutjar» a Avisos i al perfil, confirmació HTTP compartida i feedback «Sol·licitud rebutjada». Les dues accions de la petició queden desactivades durant l’enviament; si falla es poden reintentar. Rebutjar no canvia comptadors, no bloqueja la persona ni fa públics els plans. Textos ca/es/en i proves d’estat, HTTP, pantalla i navegació. Vegeu [el flux i la dependència de branca](docs/friend-requests.md), DP-067.

Eliminar una amistat (**Taiga #195**, història #53): acció a la llista pròpia d’amics i al menú del perfil aliè, amb el mateix diàleg de confirmació. `POST /users/{id}/unfriend` confirma l’eliminació; el repositori compartit reconcilia llista, distintiu i recàrrega de comptadors, sense recuperar plans privats des de respostes antigues. Errors amb reintent, controls ca/es/en i cap gestió de les amistats d’altres persones. Vegeu [flux, contracte i proves](docs/remove-friend.md), DP-076.

Bloqueig personal (**Taiga #179**, història #45): menú del perfil amb Bloquejar/Desbloquejar i gestió a Configuració → Usuaris bloquejats, amb recompte carregat, confirmació, progrés, buit i error/reintent. Usa els endpoints existents de bloqueig i la mateixa font d’amistat; bloquejar elimina la relació i invalida peticions, desbloquejar no les restaura. No promet ocultar activitats, xats ni avisos. Vegeu [contracte, abast i dependència de #195](docs/user-blocking.md), DP-077.

Perfil i Configuració (**Taiga #230**) consulten el compte autenticat amb `GET /users/me`, editen nom/nom d’usuari/biografia amb `PATCH /users/me`, pugen l’avatar de la galeria amb `POST /users/me/avatar` i consulten `GET /users/me/created-events`. «Mostrar els meus plans» es desa al servidor; la resta de preferències d’avisos es mostren pendents. Les operacions esperen confirmació i els errors de les activitats creades no amaguen el perfil. El mode HTTP mostra comptadors i XP reals i, si el servidor envia el contracte de nivells, les insígnies i la barra; no dedueix assistència ni llindars absents. Historial confirmat, municipi, llistes d’amistats, Calendar, test, idioma/tema i eliminació continuen pendents. #164 integra l’acceptació d’amistat i l’actualització dels comptadors del perfil. El mode Demo conserva els exemples i l’edició local. Vegeu [la integració de Perfil](docs/profile-backend.md), [els mockups](docs/profile.md) i DP-040.

Date and category filters (**Taiga #87**) work in Inici with draft selection, Apply/Clear, inclusive day ranges and multiple categories. Applying a new selection requests page zero with those filters; further pages and refresh retain them. Category options come from the repository, with loading/error/retry states. The applied selection is shared by Map/List and survives returning from details or switching sections. The map still filters locally because its endpoint lacks filter parameters and category metadata; unknown categories are reported with an action to open the filtered list (DP-029/DP-038). See [the filtering guide](docs/activity-filters.md). Location filtering and voice input inside the assistant remain disabled. The map/list selector is available. Tapping «Apuntat» opens an unenrollment confirmation (DP-027). Event chat, creator profiles and original-source links remain unavailable. With API configuration, main.dart injects HTTP adapters for catalogue, enrollment and assistant. Demo adapters remain available; contract gaps and production verification are tracked separately (DP-010, DP-016, DP-037).

L’assistent cultural («Assistent», fig. 10) s’obre des del botó flotant d’Inici. La tasca **#261** amaga la barra de navegació inferior durant el flux del xat: l’espai queda disponible per als missatges i el camp de consulta. La fletxa i el retorn del sistema recuperen Inici amb la barra, els filtres i el desplaçament conservats. Les dreceres a altres seccions també restauren la barra. La conversa i les inscripcions continuen als ViewModels compartits, inclòs el retorn de la fitxa d’una recomanació. Les fitxes obertes des del xat mantenen aquest flux sense barra (DP-048); les obertes des de les seccions habituals conserven el menú. Detall a [l’arquitectura](docs/architecture.md).

Crear activitat (**Taiga #31**): el botó «Crear activitat» d'Inici obre un formulari per publicar una activitat no oficial amb títol, descripció, una categoria, data i hora d'inici, municipi, indicacions i preu opcionals, i una imatge de portada (una plantilla per defecte que es pot canviar). En publicar s'obre la fitxa, la persona creadora hi queda apuntada i l'activitat surt a la llista amb «Publicat per». Funciona amb dades de demostració; consulta [la guia](docs/create-activity.md).

Mapa (**Taiga #21**, pestanya Mapa a pantalla completa des de la #274): mostra les activitats en un mapa de Google, amb la cerca i els filtres en xips a sobre, amb marcadors diferents per a les oficials, les d'usuaris i les d'amistats, agrupats amb un número quan són a prop. Tocar-ne un mostra una targeta amb «Veure activitat». Sense clau de Google Maps el mapa surt en gris; consulta [la guia](docs/inici-map.md).

See [the event details guide](docs/activity-details.md), [the enrollment walkthrough](docs/event-enrollment.md) and [the calendar guide](docs/calendar.md) for the implementation flows.

Vegeu també la [guia d'Avisos](docs/notifications.md), amb el flux del codi, les proves i els límits de la demostració.

## Estructura

```text
lib/
  main.dart
  app/
    aprop_app.dart
    navigation/
    theme/
  core/
    widgets/
  features/
    activities/
      models/
      repositories/
      data/
      presentation/
        screens/
        view_models/
        widgets/
    assistant/
      (mateixes capes que activities/)
    auth/
      (mateixes capes que activities/)
    notifications/
      (mateixes capes que activities/)
assets/
  images/
  branding/
  icons/
test/
  widget_test.dart
  app/
  features/
    activities/
    assistant/
    auth/
    notifications/
docs/
  architecture.md
```

Llegeix [les regles d’arquitectura](docs/architecture.md) abans d’afegir codi. Els fitxers `.gitkeep` permeten conservar les carpetes encara buides a Git i es poden retirar quan hi hagi fitxers reals.

## Desenvolupament

Executa les ordres des de l’arrel del repositori, on hi ha `pubspec.yaml`:

```bash
flutter pub get
flutter devices
flutter run -d ID_DEL_DISPOSITIU
```

Substitueix `ID_DEL_DISPOSITIU` per l’identificador del teu Android. Per revisar la interfície ràpidament al navegador:

```bash
flutter run -d chrome
```

Els mapes necessiten una clau de Google Maps: a Android, a `android/local.properties`; a la web, a `web/maps_key.js` (executa amb `--web-port 5000`). Sense clau el mapa no es veu. Vegeu [Google Maps](docs/google-maps.md).

Android i iOS són els objectius mòbils. La web és una eina de desenvolupament i no substitueix la comprovació en mòbil.

Abans de publicar una PR:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Col·laboració

Treballa en una branca de funcionalitat i obre la PR cap a `develop`, amb revisió d’un altre membre. Utilitza el número real de Taiga; per a la llista, **#77**. Explica quines parts funcionen amb dades de demostració i quina integració continua pendent. La carpeta creada no implica que la funcionalitat estigui implementada.

## Web d’administració (#334)

Entrada independent `lib/main_admin.dart`, mateix repositori i Flutter Web/MVVM.
Login Firebase + comprovació real amb `GET /admin/me`, 403, error/reintent i menú
Alertes · Backlog · Usuaris · Denúncies. Les eines de moderació són tasques posteriors.
`flutter run -d chrome -t lib/main_admin.dart --web-port 7357` obre el panell;
`sh tool/build_admin_web.sh` compila a `build/admin/` sense publicar-lo.
Requereix desplegar backend #333, CORS/domini Firebase i un compte amb rol assignat.
[Arquitectura, contracte, comprovacions i pendents](docs/admin-web.md) · DP-097.

### Backlog de moderació — Taiga #337

Llista paginada amb cerca, filtres de revisió i alertes, fitxa amb creador i denúncies,
aprovació i retirada amb confirmació/motiu. Les accions estan protegides per rol al
servidor i per R14; la UI no simula cap operació. El filtre sense alertes usa el
contracte existent amb paginació local (DP-100). Requereix desplegar les dependències
de backend #333, #336/#176, #328/#330 i denúncies #173/#177.
[Flux, arquitectura, contracte i proves](docs/admin-backlog.md).

### Alertes de text — Taiga #329

Context de les alertes automàtiques de text a la cua prioritària, Backlog i fitxa:
motiu, puntuació i data del servidor. Diferencia anàlisi vigent/pendent/desconeguda
i preserva revisió humana, permisos i paginació. Sense classificador ni llindar al
frontend. [Contracte, arquitectura i estats](docs/admin-text-alerts.md) · DP-105.

### Alertes d’imatges — Taiga #331

Alertes prioritàries i cua d’imatges pendents al panell admin, amb NSFWJS local,
resultat confirmat pel servidor i blur reversible. El model es distribueix només
amb el panell. [Construcció, proves i requisits de desplegament](docs/admin-image-alerts.md).
DP-103: model/límits provisionals i validació conjunta amb #328/#330 pendent.

### Moderació d’usuaris — Taiga #340

La secció Usuaris del panell admin permet cercar per usuari/nom/correu, filtrar per estat
i denúncies pendents i carregar més resultats. La fitxa mostra dades del compte, esdeveniments
i denúncies; desactivar requereix confirmació i motiu, i reactivar també demana confirmació.
Es respecten R14 i la protecció d’altres moderadors, sense canvis anticipats ni POST automàtics
en reintentar una lectura. Requereix desplegar backend #339/#175 i les seves dependències.
[Contracte, límits i proves](docs/admin-users.md) · DP-101.

### Recomanacions rebudes — Taiga #130

Avisos › Recomanacions reutilitza la bústia HTTP i la fitxa compartida. Les categories es tradueixen
amb el formatador comú; consultar una recomanació només confirma la lectura i conserva l'estat
d'inscripció. La generació automàtica d'aquests avisos continua pendent de #129 al backend.
[Flux, contracte i proves](docs/recommendation-notifications.md).

### Activitats retirades — Taiga #323

`Withdrawn` es mostra com «Retirat» a la fitxa, l'Agenda i els avisos amb context, diferenciat de la
cancel·lació. Es conserva el pla i es bloquegen les accions de participació. La retirada administrativa
reutilitza #337 i el contracte publicat `POST /admin/events/{id}/withdraw`, amb confirmació i motiu.
L'avís al creador conserva el motiu; la prova contra el desplegament requereix integrar backend.
[Contracte, flux i proves](docs/withdrawn-activities.md) · DP-096.
