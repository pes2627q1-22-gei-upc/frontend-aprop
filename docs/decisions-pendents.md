# Decisions pendents

> **Quan llegir-ho:** abans de començar una tasca (per saber què no està decidit), quan facis un canvi sense
> estar-ne segur i en revisar una PR. Hi registren entrades tant els assistents d'IA com les persones.
> Les entrades antigues poden citar fitxers de documentació que ja no existeixen (`docs/ai/*`, PDFs, agents
> especialitzats o guies consolidades): són registre històric. La documentació vigent és a [README.md](README.md).

## Quan s'hi ha d'afegir una entrada

Sempre que es faci (o es deixi de fer) un canvi basat en un supòsit que ningú no ha confirmat:

- requisit o criteri d'acceptació ambigu o contradictori (Taiga, mockups);
- contracte del backend o d'un altre equip que encara no existeix;
- dependència, paquet o servei nou;
- desviació del mockup, de l'arquitectura o d'una convenció;
- dades, valors o noms deduïts (enums, llindars, textos);
- dubte de seguretat, privacitat o integritat.

**Al codi**, el punt afectat es marca amb `TODO(DP-NNN)` (no amb un `TODO` genèric). A la resposta a l'usuari,
s'indiquen quines DP s'han obert. Mai no es presenta un supòsit com a decisió presa.

## Format

```markdown
### DP-NNN · <Títol curt>
- **Estat:** oberta | resolta AAAA-MM-DD | descartada AAAA-MM-DD
- **Obert per:** AAAA-MM-DD · <persona o agent (eina, model)> · Taiga #<ID> si n'hi ha
- **Context:** <fitxers o pantalla afectats>
- **Dubte:** <què no se sap, en 1–2 línies>
- **Opcions:** A) … · B) …
- **Provisionalment:** <què s'ha fet mentrestant i on hi ha el `TODO(DP-NNN)`>, o «res, bloqueja la tasca»
- **Qui decideix:** equip | frontend | backend | PO (professor) | altre equip
- **Resolució:** <quan es tanqui: decisió + on queda (ADR, docs/, codi)>
```

Regles: numeració correlativa (no es reutilitza cap número); les noves van al final d'«Obertes». En resoldre una DP,
omple «Resolució», canvia'n l'estat, mou-la a «Resoltes» i substitueix els `TODO(DP-NNN)` del codi. Si la
resolució és d'arquitectura, crea un ADR a `docs/decisions/`.

## Obertes

### DP-001 · Internacionalització de la UI
- **Estat:** resolta 2026-11-19
- **Obert per:** 2026-10-16 · configuració IA (Cursor)
- **Context:** `lib/` (textos dins de les pantalles), skill `i18n-textos`
- **Dubte:** l'NFR demana textos en fitxers de traducció i ca/es/en; el mockup de Configuració només mostra ca/es; `AGENTS.md` prohibeix afegir paquets sense necessitat.
- **Opcions:** A) `flutter_localizations` + `intl` amb ARB (ca/es/en) · B) el mateix però només ca/es · C) ajornar-ho fins a la història «Canviar idioma»
- **Provisionalment:** UI només en català; cap paquet afegit.
- **Qui decideix:** equip
- **Resolució:** 2026-11-19 · decidit per l'usuari (#28 «Canviar idioma»): opció A, ca/es/en, català per defecte. `flutter_localizations` + `intl` amb ARB (`lib/l10n/app_{ca,es,en}.arb`, plantilla `app_ca.arb`, `l10n.yaml`, `flutter: generate: true`). Els límits que queden són a DP-054 i DP-055.

### DP-002 · Llibreria de migracions de BD
- **Estat:** resolta 2026-12-15
- **Obert per:** 2026-10-16 · configuració IA (Cursor)
- **Context:** `api-aprop/migrations/`, skill `migracio-bd`
- **Dubte:** la memòria diu «llibreria migrations», però no és a `go.mod`.
- **Opcions:** A) `golang-migrate/migrate` amb `embed` · B) una altra llibreria · C) un runner propi mínim amb `database/sql`
- **Provisionalment:** convenció de fitxers `NNNNNN_nom.up.sql` / `.down.sql`.
- **Qui decideix:** backend
- **Resolució:** 2026-12-15 · opció A, ja aplicada pel backend: `api-aprop` fa servir `github.com/golang-migrate/migrate/v4` (v4.20.1 al `go.mod` d'`origin/main`) amb la convenció `NNNNNN_nom.up.sql` / `.down.sql`.

### DP-003 · Mètode d'accés: Google o usuari i contrasenya
- **Estat:** resolta 2026-12-15
- **Obert per:** 2026-10-16 · configuració IA (Cursor)
- **Context:** `lib/features/auth/`, mockups (Incepció 2 §8), Taiga #7
- **Dubte:** els mockups preveuen l'accés amb Google; el codi i els criteris de #7 implementen usuari o correu + contrasenya.
- **Opcions:** A) tots dos via Firebase · B) només Google · C) només correu i contrasenya
- **Provisionalment:** comptes de demostració amb contrasenya; botó de Google desactivat.
- **Qui decideix:** equip / PO
- **Resolució:** 2026-12-15 · opció A, decisió de l'equip: accés amb Firebase per correu i contrasenya i amb Google (`FirebaseAuthRepository`, DP-026; primer accés amb Google, DP-025). Els comptes de demostració només queden per a l'execució sense backend.

### DP-004 · Claus de Firebase i Google Maps al client
- **Estat:** oberta
- **Obert per:** 2026-10-16 · configuració IA (Cursor)
- **Context:** `docs/ai/30-arquitectura.md`, ADR-0003
- **Dubte:** els PDFs diuen que totes les claus van al backend, però el login de Firebase i el SDK de Maps normalment s'executen al client amb claus restringides.
- **Opcions:** A) SDK al client amb claus restringides per app · B) tot via backend (proxy)
- **Provisionalment:** 2026-10-22: per al login s'ha seguit A amb Firebase Auth (vegeu DP-026). `flutterfire configure` genera `lib/firebase_options.dart` i `android/app/google-services.json` (projecte `aprop-919ec`). Es van versionar en un primer moment (repo privat), però el 2026-10-22 l'equip va decidir **no versionar-los**: són al `.gitignore`, la clau s'ha renovat (l'antiga queda a l'historial de la branca `feature/autenticacio`, però ja no és vàlida) i cada persona els genera amb `flutterfire configure` (`docs/firebase-auth.md`). Sense aquests fitxers l'app no compila. Pendent: restringir les claus noves (Android: paquet + SHA-1; navegador: `localhost:5000` i `aprop-919ec.firebaseapp.com`). 2026-10-26: la CI (`.github/workflows/ci.yml`) escriu versions de mostra dels dos fitxers (sense claus ni secrets de GitHub), perquè les proves i el build de depuració no es connecten a Firebase.
- **Qui decideix:** equip (cal un ADR)
- **Resolució:**

### DP-005 · Clau única dels esdeveniments oficials
- **Estat:** oberta
- **Obert per:** 2026-10-16 · configuració IA (Cursor)
- **Context:** `event_model.Event.Code`, UML R1 «(Oficial, codi)»
- **Dubte:** el `Code` de la Generalitat no és únic (es reutilitza), però el UML el fa servir com a clau.
- **Opcions:** A) clau composta (codi + data d'inici + espai) · B) ID propi + `UNIQUE` a una altra combinació · C) corregir el UML
- **Provisionalment:** ID intern assignat pel repositori.
- **Qui decideix:** backend
- **Resolució:**

### DP-006 · Contractes amb Talaia i Mobilicat
- **Estat:** oberta
- **Obert per:** 2026-10-16 · configuració IA (Cursor)
- **Context:** `docs/ai/40-api-i-serveis.md`
- **Dubte:** rutes, formats, autenticació i versionat dels serveis que intercanviem.
- **Opcions:** —
- **Provisionalment:** interfície + fake al backend quan es comenci la integració.
- **Qui decideix:** altre equip + backend
- **Resolució parcial (#111, 2026-12-05):** Talaia ja s'importa al backend. El frontend consumeix
  el catàleg normal i reconeix les categories reservades `talaia:`; `is-official` també és cert per
  a aquests esdeveniments. Vegeu [contracte i flux](talaia-events.md). Mobilicat no es modifica.

### DP-007 · Contrast de `AppTheme.muted` sobre `cream`
- **Estat:** resolta · 2026-11-30 · Taiga #153
- **Obert per:** 2026-10-16 · configuració IA (Cursor)
- **Context:** `lib/app/theme/app_theme.dart`
- **Dubte:** ≈ 4,4:1 sobre `cream`, per sota de l'AA de WCAG (4,5:1) en text normal; sobre `cardBackground` és ≈ 4,9:1.
- **Opcions:** A) enfosquir `muted` · B) fer-lo servir només sobre targetes o en text gran
- **Provisionalment:** cap canvi al tema.
- **Qui decideix:** frontend
- **Resolució:** opció A. `muted` passa a `#59626A` (≈ 5,4:1 sobre `cream` i ≥ 4,8:1 sobre els contenidors grisos) i `lockedInk` del perfil a `#5C6359`. Ho comprova `test/app/theme/app_theme_test.dart` per als dos temes.

### DP-008 · Primera versió SemVer
- **Estat:** oberta
- **Obert per:** 2026-10-16 · configuració IA (Cursor)
- **Context:** skill `release-semver`
- **Dubte:** la primera release ha de ser `v0.1.0` o el MVP ha de ser `v1.0.0`?
- **Opcions:** A) `v0.x` fins al MVP i `v1.0.0` al MVP · B) `v1.0.0` al final de l'Sprint 1
- **Provisionalment:** res.
- **Qui decideix:** equip
- **Resolució:**

### DP-009 · Atributs i valors d'enum que només són al diagrama UML
- **Estat:** oberta
- **Obert per:** 2026-10-16 · configuració IA (Cursor)
- **Context:** `docs/ai/20-model-domini.md` (marques `TODO(confirmar)`)
- **Dubte:** el diagrama és una imatge; falten atributs i valors exactes (estat del compte, del NoOficial, de la denúncia, llindars d'XP).
- **Opcions:** —
- **Provisionalment:** noms deduïts de les restriccions textuals.
- **Qui decideix:** qui va fer el diagrama
- **Resolució:**

### DP-010 · Enrollment backend contract and Calendar integration
- **Estat:** resolta 2026-12-15
- **Obert per:** 2026-10-18 · Codex · Taiga #82
- **Context:** `EnrollmentRepository`, `DemoEnrollmentRepository`, list/detail participation controls and future Agenda integration.
- **Dubte:** enrollment endpoints, error format, authenticated identity and persistence are not agreed in the available backend contract. The calendar feature is developed separately and is not present on `develop`.
- **Opcions:** A) implement an authenticated API adapter once backend and Calendar agree the contract · B) keep the frontend on the shared demo repository until then.
- **Provisionalment:** implement a Dart-only repository contract with confirmed, idempotent enrollment and a stream of enrolled activity IDs per user. Demo data is retained in memory across sign-outs and cleared on app shutdown. Calendar will subscribe to the same repository; no HTTP endpoints, enrollment DTOs or calendar screen are invented. `TODO(DP-010)` marks the demo adapter.
- **Qui decideix:** frontend + backend + calendar owner
- **Resolució:** 2026-12-15 · opció A. El backend publica `POST` i `DELETE /events/{id}/signup`, `GET /events/{id}/enrollment` i `GET /users/{userId}/events` amb el token de Firebase, i l'app els consumeix amb `HttpEnrollmentRepository`. L'Agenda i l'exportació a Google Calendar (#201) fan servir la mateixa font d'inscripcions. `DemoEnrollmentRepository` queda només per a l'execució sense `API_BASE_URL`; se'n treu el `TODO(DP-010)`.

### DP-011 · Identitat provisional `X-User-ID` als endpoints d'inscripció
- **Estat:** resolta 2026-12-15
- **Obert per:** 2026-10-19 · agent (Cursor, Claude) amb confirmació de l'usuari · Taiga #39
- **Context:** `api-aprop`: `POST /events/{id}/signup` (capçalera `X-User-ID`) i `GET /users/{userId}/events`
- **Dubte:** encara no hi ha Firebase Auth al backend ni taula d'usuaris; qualsevol client pot apuntar o consultar els plans d'un altre UUID.
- **Opcions:** A) validar el token de Firebase en un middleware i obtenir-ne l'usuari (eliminar `X-User-ID` i comprovar que `{userId}` és el de la sessió) · B) mantenir-ho només en desenvolupament
- **Provisionalment:** l'UUID arriba a la capçalera o a la ruta sense autorització; `TODO(DP-011)` als handlers. El frontend continua amb el repositori de demostració (DP-010).
- **Qui decideix:** backend + equip (ADR-0003)
- **Resolució:** 2026-12-15 · opció A. Totes les rutes d'`api-aprop` passen per `authMiddleware` (token de Firebase) i l'usuari surt del token; `X-User-ID` ja només apareix a proves del backend (vegeu també DP-036). La comprovació de privacitat que falta a `GET /users/{userId}/events` continua a DP-063 i DP-078.

### DP-012 · Unicitat de `SignUp` (R1) sense restricció a la BD
- **Estat:** oberta
- **Obert per:** 2026-10-19 · agent (Cursor, Claude) amb confirmació de l'usuari · Taiga #39
- **Context:** `api-aprop/migrations/000001_initial_migration.up.sql` (PK `(UserID, Event, SignUpDate)`), `queries/signups.sql`
- **Dubte:** la clau primària inclou la data, de manera que la BD admet inscripcions duplicades del mateix usuari al mateix esdeveniment.
- **Opcions:** A) migració amb `UNIQUE (UserID, Event)` (eliminant duplicats) + `ON CONFLICT DO NOTHING` · B) mantenir la comprovació a la consulta
- **Provisionalment:** `INSERT … WHERE NOT EXISTS`, idempotent en peticions seqüencials però no davant peticions concurrents; la llista fa `DISTINCT`. `TODO(DP-012)` a la consulta/repositori.
- **Qui decideix:** backend
- **Resolució:**

### DP-013 · Dates dels plans a l'Agenda: diversos dies, permanents, sense data i hora
- **Estat:** oberta
- **Obert per:** 2026-10-19 · vigilant-decisions (Cursor) · Taiga #39 / #84
- **Context:** `AgendaViewModel._resolvePlans` (agrupa per `_dateOnly(activity.startsAt)`), `AgendaPlanCard` (`formatAgendaTime(startsAt)`), `Activity` (només `startsAt`); `api-aprop`: `Events.StartDate` és `Date` i admet `NULL` (migració 000002), `EndDate`, `Permanent`, `Schedule` en text lliure, i `ListUserSignedUpEvents` filtra per solapament `[StartDate, COALESCE(EndDate, StartDate)]`.
- **Dubte:** el frontend posa el punt només al dia d'inici, mentre que el backend ja retorna els esdeveniments de diversos dies per solapament; tampoc no hi ha criteri per als permanents o sense data d'inici, ni d'on surt l'hora «19.00 h» si el backend només té dates i un horari en text.
- **Opcions:** A) afegir `endsAt` (i una hora opcional) a `Activity` i marcar tots els dies de l'interval · B) marcar només el dia d'inici i mostrar el període a la targeta · C) excloure de l'Agenda els permanents/sense data
- **Provisionalment:** només `startsAt` (documentat com a fora d'abast a `docs/calendar.md`); sense marcador al codi.
- **Qui decideix:** frontend + backend (+ PO per als permanents)
- **Resolució:**

### DP-014 · Desviacions de l'Agenda respecte del mockup (fig. 11) i textos inventats
- **Estat:** oberta
- **Obert per:** 2026-10-19 · vigilant-decisions (Cursor) · Taiga #39 / #84
- **Context:** `agenda_plan_card.dart`, `agenda_date_formatter.dart` (`formatAgendaMonth`), `agenda_screen.dart`, `main_shell.dart`; `docs/source/incepcio-2.pdf` p. 25
- **Dubte:** el mockup i el seu text diuen que la targeta mostra categoria (xip), municipi, hora, **procedència** («Font: Agenda Cultural · Generalitat») i l'etiqueta «Apuntat ✓»; la implementació no mostra ni la procedència ni «Apuntat» i posa hora i categoria en una sola línia. El títol del mes és «Setembre de 2026» (mockup: «Setembre 2026») i s'ha eliminat el subtítol «Els teus plans culturals». Els textos del dia buit («No tens cap pla per a aquest dia.», «Apunta’t a activitats des d’Inici…») i d'error no són al mockup (només diu «missatge específic»).
- **Opcions:** A) alinear la targeta, el títol i el subtítol amb el mockup i validar els textos · B) acceptar la versió compacta i actualitzar `docs/ai/50-ui-mockups.md`
- **Provisionalment:** 2026-10-19, confirmat per l'usuari: la targeta ja mostra la procedència («Font: Agenda Cultural · Generalitat» o «Publicat per …») i «Apuntat ✓», i el títol es manté «Setembre de 2026» (forma catalana correcta). Queden per validar amb l'equip el subtítol i els textos del dia buit i d'error; sense marcador al codi.
- **Qui decideix:** frontend + equip (disseny)
- **Resolució:**

### DP-015 · Accessibilitat del calendari mensual
- **Estat:** oberta
- **Obert per:** 2026-10-19 · vigilant-decisions (Cursor) · Taiga #39 / #84
- **Context:** `month_calendar.dart` (`_DayCell`, punt `colors.secondary`)
- **Dubte:** el punt coral sobre `cream` té un contrast ≈ 2,7:1 (WCAG 1.4.11 en demana 3:1 per a elements gràfics; la semàntica sí que diu «amb plans»). Les cel·les fan 48 px d'alt, però l'amplada és 1/7 de la pantalla: a 320 px queden ≈ 41 px, per sota dels 48 dp recomanats.
- **Opcions:** A) enfosquir el punt o fer-lo més gran i reduir el farciment lateral per assolir 48 dp · B) acceptar-ho (el color ve del mockup) i documentar-ho
- **Provisionalment:** 2026-10-19, confirmat per l'usuari: el punt passa a `forest` (`colorScheme.primary`, ≈ 12:1 sobre `cream`; `cream` sobre el dia seleccionat). Queda oberta l'amplada de les cel·les en pantalles estretes; sense marcador al codi.
- **Qui decideix:** frontend
- **Resolució:**

### DP-016 · Contracte d'API de l'assistent (xatbot) amb el backend
- **Estat:** resolta 2026-12-15
- **Obert per:** 2026-10-19 · Antigravity · Taiga #91 / #14
- **Context:** `AssistantRepository`, `DemoAssistantRepository`, `AssistantMessage`, `AssistantInterpretation` (`lib/features/assistant/`).
- **Dubte:** l'endpoint HTTP del backend per consultar Gemini, el format JSON de la consulta/resposta (criteris interpretats de tipus, municipi i dates, i llista d'activitats recomanades) i la persistència de `ConversaXatbot` no estan definits a `api-aprop`.
- **Opcions:** A) l'endpoint retorna el text, els filtres interpretats i les activitats completes · B) l'endpoint retorna IDs d'activitats que es resolen contra `ActivityRepository`.
- **Provisionalment:** contracte `AssistantRepository` en Dart pur i `DemoAssistantRepository` (marcat amb `TODO(DP-016)`) que interpreta tipus, municipi i dates en local sobre `ActivityRepository` sense inventar rutes ni DTO HTTP.
- **Qui decideix:** frontend + backend
- **Resolució:** 2026-12-15 · contracte disponible: el backend publica `POST /assistant/messages` i l'app el consumeix amb `HttpAssistantRepository` quan hi ha `API_BASE_URL`. `DemoAssistantRepository` queda per a l'execució sense backend; se'n treu el `TODO(DP-016)`.

### DP-017 · Contracte del backend per crear activitats no oficials
- **Estat:** oberta
- **Obert per:** 2026-10-19 · Claude Code (Opus 5.5) · Taiga #93 / #31
- **Context:** `ActivityRepository.createActivity`, `NewActivity`, `DemoActivityRepository`, `MainShell._showCreatedActivity`.
- **Dubte:** no hi ha endpoint per publicar un `NoOficial` a `api-aprop`: ruta, JSON, format del preu (s'ha fet servir `double` en euros, `0` = gratuïta) i si el backend apunta automàticament la persona creadora.
- **Opcions:** A) el backend crea l'activitat i la inscripció de qui la crea en una sola operació · B) el frontend crida després l'endpoint d'inscripció.
- **Provisionalment:** `createActivity` en Dart pur i implementació en memòria; `MainShell` apunta la creadora amb `EnrollmentViewModel` (`TODO(DP-017)`).
- **Amb el backend (2026-10-26, Claude Code (Opus 5.5) amb confirmació de l'usuari):** `POST /events` ja existeix i `HttpActivityRepository.createActivity` (PR #23, Taiga #231) l'envia. S'hi ajusta `newActivityToJson`:
  - la data s'envia amb l'hora d'aquí com si fos UTC: el backend desa només el dia i, passant-la a UTC, una activitat a les 00.30 h quedaria el dia anterior (DP-029);
  - la categoria és l'etiqueta del backend (DP-018);
  - les indicacions van només a `address` (abans també a `place`, i en llegir-la sortien repetides);
  - `free` només s'envia si hi ha preu: sense preu no se sap si és gratuïta.
  No es desen al backend l'import del preu, la imatge triada (#94, DP-019) ni l'hora. El backend no apunta qui crea l'activitat: `MainShell` la continua apuntant (opció B). Després de crear-la, el mapa d'Inici torna a demanar la zona visible perquè hi surti. El backend treu el creador del token des de la PR #35 d'api-aprop (Tasca #236, Arnau), que també afegeix `PUT` i `DELETE /events/{id}` per editar i esborrar els esdeveniments no oficials (encara sense pantalla).
- **Camps opcionals (2026-10-28, Claude Code (Opus 5.5), a petició de l'usuari, Taiga #93):** el municipi deixa de ser obligatori (el backend no l'exigeix; s'envia buit i les targetes, la fitxa, el mapa, l'Agenda i els avisos no en mostren la fila) i s'afegeix una data i hora de fi opcional. Queda per decidir:
  - el formulari demana que la fi sigui **posterior** a l'inici; el backend (R5) també n'accepta una d'igual;
  - sense data de fi s'envia `end-date` igual a `start-date`, com fins ara;
  - el backend només desa el dia de la fi (DP-029) i l'app encara no llegeix ni mostra `end-date` (`Activity` no en té camp).
- **Editar (2026-11-16, Claude Code (Opus 5.5) amb confirmació de l'usuari, Taiga #189 / US #50):** el llapis «Edita l’activitat» de la fitxa només surt a qui l'ha creada (l'UUID del backend o l'UID de la sessió), si no és oficial i si encara no ha començat («activa» = no començada). Obre el mateix formulari amb les dades i «Desa els canvis», que envia `PUT /events/{id}` amb el mateix JSON que crear; el backend torna a comprovar l'autoria i R5. Ara l'app llegeix `end-date` (`Activity.endsAt`) perquè editar no la perdi. El backend no desa l'import del preu: d'una activitat de pagament no se'n sap, i si el camp es deixa buit no es converteix en gratuïta. La portada triada tampoc no es desa (DP-019). Després de desar, la fitxa es torna a carregar i la llista i el mapa es posen al dia.
- **Qui decideix:** frontend + backend
- **Resolució:**

### DP-018 · Categories de les activitats: llista i nombre per activitat
- **Estat:** oberta
- **Obert per:** 2026-10-19 · Claude Code (Opus 5.5) · Taiga #93 / #31
- **Context:** `activity_options.dart` (`activityCategories`), `CreateActivityViewModel`, formulari «Crea una activitat».
- **Dubte:** la llista tancada de categories no està definida, i el CA1 diu «categoria (≥ 1)» mentre que el model `Activity` en té una sola.
- **Opcions:** A) una sola categoria (com ara) · B) diverses categories (cal canviar `Activity.category` i la llista, la fitxa i l'agenda).
- **Provisionalment:** una sola categoria triada d'una llista provisional (Música, Teatre, Exposicions) (`TODO(DP-018)`). L'usuari ho ha decidit així de moment per no canviar el model.
- **Amb el backend (2026-10-26, Claude Code (Opus 5.5) amb confirmació de l'usuari):** amb backend, el formulari carrega `GET /categories` (`HttpActivityRepository.getCategories`) i només ofereix les de l'Agenda Cultural (`agenda:categories/…`), ordenades pel nom. No ofereix els àmbits (`agenda:ambits/…`) ni les que s'han creat escrivint un nom nou. S'envia l'etiqueta (p. ex. `agenda:categories/teatre`), perquè `POST /events` crea una categoria nova amb qualsevol nom que no existeixi. El nom que es veu surt de l'etiqueta i no porta accents («Conferencies», DP-029). Sense backend, continua la llista provisional. Els filtres d'Inici també carreguen `GET /categories` (DP-038) i filtren al servidor per l'ID de la categoria, així que una activitat creada amb una categoria de l'Agenda Cultural surt en filtrar per aquesta categoria.
- **Diverses categories (2026-11-17, amb confirmació de l’usuari):** el formulari en deixa triar fins a 3; la primera és la que fa de distintiu a les targetes, que hi afegeixen «+N». La fitxa les mostra totes (DP-059).
- **Qui decideix:** equip
- **Resolució:**

### DP-019 · Imatge de portada de les activitats creades
- **Estat:** oberta
- **Obert per:** 2026-10-19 · Claude Code (Opus 5.5) · Taiga #93 / #94
- **Context:** `activity_options.dart` (`activityImageTemplates`), portada i panell «Imatge de portada» del formulari.
- **Dubte:** el CA1 diu que el cartell és opcional i es puja a S3; les plantilles definitives no existeixen i la pujada (#94) necessita un paquet (com `image_picker`) i un endpoint.
- **Opcions:** A) imatge obligatòria, amb una plantilla per defecte (com ara) · B) imatge opcional amb un marcador quan no n'hi ha.
- **Provisionalment:** les tres fotografies de demostració fan de plantilla; la primera és la portada per defecte; «Puja una foto» és al panell però desactivat (`TODO(DP-019)`).
- **Pujada (2026-12-05, Taiga #321):** «Puja una foto» obre la galeria (`image_picker`, el paquet que ja feia servir la foto de perfil) i, després de crear o editar l’activitat, la portada es puja amb `POST /events/{id}/image` (backend, tasca #94). Si no s’ha triat cap foto, es puja la plantilla, perquè fins ara les altres persones veien l’activitat sense portada. Queda l’opció A (sempre hi ha una imatge). Continua obert: les plantilles definitives (ara són fotografies de demostració).
- **Qui decideix:** equip
- **Resolució:**

### DP-020 · Ubicació exacta de les activitats creades i paquet de mapes
- **Estat:** oberta
- **Obert per:** 2026-10-19 · Claude Code (Opus 5.5) · Taiga #93 / #31 / #21
- **Context:** camp «Municipi» del formulari; història #21 (mapa). Relacionada amb DP-004.
- **Dubte:** el CA1 i el CA2 demanen espai/coordenades i que l'activitat surti al mapa; no hi ha paquet de mapes ni servei per passar d'adreça a coordenades.
- **Opcions:** A) `flutter_map` + OpenStreetMap (sense clau) · B) Google Maps (clau d'API, vegeu DP-004); en tots dos casos, centrar el mapa al municipi i deixar ajustar el marcador.
- **Provisionalment:** 2026-10-20, l'usuari (Sukhjeet) ha triat B: `google_maps_flutter` al formulari, amb la clau a `android/local.properties` (`docs/google-maps.md`); la clau de l'equip la crea un altre membre i iOS encara no està configurat. El municipi es converteix en coordenades amb una llista de demostració (`DemoLocationRepository`) i l'usuari ajusta el marcador (`TODO(DP-020)`). Cal que l'equip ho confirmi, perquè la història #21 farà servir el mateix paquet.
- **Qui decideix:** equip
- **Resolució:**

### DP-021 · Disseny del formulari de creació sense mockup
- **Estat:** oberta
- **Obert per:** 2026-10-19 · Claude Code (Opus 5.5) · Taiga #93
- **Context:** `CreateActivityScreen`, `start_date_time_sheet.dart`, botó flotant «Crear activitat» (`AppTheme.sage`).
- **Dubte:** el CA1 cita el botó de la fig. 7, però no hi ha mockup del formulari. L'usuari l'ha dissenyat prenent Partiful i Luma com a referència: portada a dalt, categories en fila horitzontal, rodes de data i hora, camp d'indicacions.
- **Opcions:** A) validar-lo tal com està · B) fer-ne un mockup i ajustar-lo.
- **Provisionalment:** implementat així (`TODO(DP-021)`).
- **Qui decideix:** equip
- **Resolució:**

### DP-022 · Mapa d'Inici: vista inicial, càrrega per zona i estil dels grups
- **Estat:** oberta
- **Obert per:** 2026-10-20 · Claude Code (Opus 5.5) · Taiga #21 / #79
- **Context:** `ActivitiesScreen` (selector Mapa / Llista), `activities_map.dart`, `DemoActivityRepository`.
- **Dubte:** el mockup (fig. 7) obre Inici amb el mapa; el CA3 demana carregar per zona visible en < 3 s, i no hi ha endpoint per zona; el número dels grups surt amb l'estil per defecte de Google, no amb el verd del mockup.
- **Opcions:** A) vista inicial mapa · B) vista inicial llista (com ara); per a la zona: endpoint amb els límits del mapa o carregar-ho tot; per als grups: acceptar l'estil de Google o fer l'agrupació a Dart amb icones pròpies.
- **Provisionalment:** la llista és la vista inicial (si Google Maps falla o no hi ha clau, Inici funciona igual); es mostren totes les activitats carregades; grups amb l'estil de Google (`TODO(DP-022)`).
- **Targeta del marcador (2026-11-15, Claude Code (Opus 5.5) a petició de l'usuari):** tocar qualsevol lloc de la targeta obre la fitxa (com ja passa a les targetes de llista, l'assistent i l'Agenda), i el botó «Veure activitat» del mockup (fig. 7) es canvia pel d'apuntar-se («M’hi apunto» / «✓ Apuntat · Desapunta’m»). Desviació del mockup per confirmar amb l'equip.
- **Grups propis (2026-11-16, Claude Code (Opus 5.5) a petició de l'usuari, Taiga #254):** els grups ja no els fa Google (`ClusterManager`), sinó l'app (`activity_map_groups.dart`): els marcadors que amb el zoom actual queden a menys de 64 px s'ajunten, i després s'ajunten també els grups que es tocarien segons la mida real del cercle, perquè mai no quedin l'un sobre l'altre. És igual a la web i al mòbil. El cercle és propi, amb el color principal de l'app, vora clara i el número total exacte (el cercle creix amb les xifres), en lloc dels cercles blaus i vermells de Google. Els grups es refan quan el mapa s'acaba de moure. Les activitats d'un mateix lloc sempre van en grup. El radi de 64 px i el disseny del cercle no surten del mockup (`TODO(DP-022)`).
- **Només mapa (2026-11-20, decisió de l’usuari, Taiga #274):** la pestanya Mapa ja no té selector Mapa / Llista: s’obre sempre amb el mapa (com la fig. 7 del mockup; la fig. 8 tenia el selector). La llista només surt, en lloc del mapa, si Google Maps no es pot dibuixar (vegeu DP-061), perquè es continuï complint el CA3 de la #21.
- **Qui decideix:** frontend + backend
- **Resolució:**

### DP-023 · API d'Avisos, respostes d'amistat i accés als perfils
- **Estat:** oberta
- **Obert per:** 2026-10-19 · Codex · Taiga #86
- **Identificador:** renumerat de DP-017 a DP-023 el 2026-10-21 en integrar `develop`, per conservar la DP-017 de creació d’activitats sense col·lisions.
- **Context:** `features/notifications/`, mockups aprovats d'Avisos i Incepció 2 pp. 29–30; no hi ha contracte de notificacions/amistats ni funcionalitat de perfils disponible al client.
- **Dubte:** falten endpoints autenticats de bústia/lectura/resposta, persistència, sincronització d'amistats i enviament d'avisos. Les publicacions d'amics dels mockups tampoc no tenen una variant explícita al UML. Els criteris complets de Taiga #86 no són al repositori.
- **Opcions:** A) acordar contractes i integrar perfils/amistats · B) validar primer la pantalla i les interaccions amb dades demo aïllades.
- **Provisionalment:** projecció de bústia en Dart pur, dades demo per compte, lectura/resposta confirmades i callbacks de destinació. El perfil s'indica com a pendent fins que hi hagi un callback real. La resposta d'amistat simula només el resultat a la bústia: no implementa un graf d'amistats, push, programació de recordatoris, tipus UML nous ni rutes d'API. Els recordatoris històrics no creen inscripcions. Filtres desplaçables amb pantalla estreta/text ampliat, paletes centrals al tema i inicials si no hi ha avatar. `TODO(DP-023)` marca els límits demo/integració. Textos nous de càrrega/error/buit provisionals en català.
- **Actualització (2026-12-15, Issue #373):** botó «Marca-ho tot com a llegit» a Avisos, sense mockup, sobre la llista i només si hi ha avisos sense llegir al filtre triat. Marca un a un els avisos visibles (`POST /notifications/{id}/read`) en lloc de la ruta massiva `POST /notifications/user/{id}/read`, perquè aquesta fa `UPDATE … WHERE userid = $1` i també marcaria els recordatoris programats que encara no han arribat. A més, la ruta massiva no comprova que l'usuari del camí sigui qui fa la petició. `TODO(DP-023)` a `NotificationsViewModel.markAllAsRead`.
- **Qui decideix:** frontend + backend + responsables de perfils/amistats

- **Actualització 2026-10-26:** l’usuari confirma que les accions socials són fora de l’Sprint 1. Bústia i lectura s’integren amb HTTP; no s’infereixen subtipus socials ni s’hi confirmen accions locals. Identitat, tipus i context es contrasten amb backend; límits actuals a DP-039.

### DP-024 · Descobreix i cerca: contractes, seleccions i abast social
- **Estat:** oberta
- **Obert per:** 2026-10-21 · Codex · Taiga #96 Frontend de cerca
- **Context:** figures 14–16, `DiscoveryRepository`, `DemoDiscoveryRepository`, `DiscoverScreen` i `ActivitySearchScreen`. L'usuari autoritza Descobreix i la cerca d'activitats del Sprint 1; confirma el número/títol de Taiga, però els criteris detallats no estan disponibles localment.
- **Dubte:** falten el contracte de cerca/recomanacions, els criteris de coincidència/ordenació, els interessos persistits i les funcionalitats de persones/perfil.
- **Opcions:** A) integrar el contracte autenticat quan estigui acordat · B) validar primer el recorregut amb el catàleg compartit i un adaptador de demostració.
- **Provisionalment:** B, sense endpoints ni paquets nous. La selecció demo reutilitza els IDs d'exposició i teatre dels mockups, sense fingir personalització: el subtítol és «Una selecció per començar» fins que `isPersonalized` sigui cert. Es conserven les dates històriques del catàleg compartit; no són propostes actualitzades de producció. La cerca local ignora majúscules/accents/espais repetits i exigeix totes les paraules entre títol, categoria, municipi i descripció. Espera de 350 ms i enviament immediat amb el teclat. «Persones» es mostra desactivat amb explicació i l'accés inicial diu «Cerca activitats»; no es creen perfils ni amistats. La capçalera i la navegació segueixen el patró actual; missatges nous de buit/error provisionals en català. `TODO(DP-024)` marca aquestes adaptacions.
- **Qui decideix:** frontend + backend + responsables d'interessos/perfils
- **Resolució:**

- **Actualització 2026-10-27:** integració HTTP de recomanacions/populars/cerca amb el contracte real de `api-aprop@be6c25e`. Total i pàgines des de 0, disponibilitat/error per secció i preferències absents. Els límits nous s’especifiquen a DP-041; Demo conserva la seva semàntica local.

- **Actualització 2026-11-20 (#162):** cerca de persones amb el contracte implementat de #161 (`GET /users?q=&pageNum=&pageSize=`) i perfil públic de #277. S’habilita el selector amb dades i destinació disponibles, consulta per nom/username, total/pàgines del servidor i retorn amb estat conservat. Es respecten els límits actuals del backend (100 punts de codi Unicode, 20 files per petició, màxim 50 configurable). L’adaptador només consumeix el resum públic; bloquejos i comptes visibles els filtra el servidor. No s’implementen amistats noves. La resta de límits de la cerca d’activitats es manté a DP-041. Guia `docs/user-search.md`; pendent prova autenticada del desplegament.

### DP-025 · Primer accés amb Google: nom d'usuari i contracte amb el backend
- **Estat:** oberta
- **Obert per:** 2026-10-21 · Claude Code (Opus 5.5) amb confirmació de l'usuari · Taiga #7
- **Context:** `AuthRepository.signInWithGoogle` i `chooseUsername`, `ChooseUsernameScreen`, `AuthGate`, `DemoAuthRepository`.
- **Dubte:** el mockup diu que en el primer accés amb Google «es completa el perfil», però no hi ha disseny d'aquesta pantalla ni contracte del backend per desar el nom d'usuari i saber si encara falta.
- **Opcions:** A) pantalla pròpia que només demana el nom d'usuari (nom i cognoms de Google) · B) formulari de perfil complet. En tots dos casos, cal un endpoint per desar-lo i un per consultar l'usuari actual.
- **Provisionalment:** A amb dades de demostració: el selector de Google se simula amb un compte fix (Jordi Puig) que el primer cop no té nom d'usuari; textos de la pantalla sense mockup (`TODO(DP-025)`). El test d'interessos del primer accés queda fora d'aquesta tasca.
- **Qui decideix:** equip (pantalla) · backend (contracte)
- **Resolució:**

### DP-026 · Firebase Auth al client: paquets i dades provisionals fins a `POST /auth/sync`
- **Estat:** oberta
- **Obert per:** 2026-10-22 · Claude Code (Opus 5.5) amb confirmació de l'usuari · Taiga #73
- **Context:** `FirebaseAuthRepository`, `firebase_auth_failure.dart`, `main.dart`, `pubspec.yaml`; backend `api-aprop` branca `feature/auth` (`POST /auth/sync`, sense fusionar).
- **Dubte:** el backend encara no desa el perfil, no comprova que el nom d'usuari sigui únic, guarda nom i cognoms en un sol camp `name` i no permet entrar amb el nom d'usuari (Firebase només accepta correu).
- **Opcions:** entrar amb nom d'usuari: A) només correu · B) endpoint públic usuari → correu · C) login fet pel backend. Nom i cognoms: A) columnes al backend · B) treure'ls del registre.
- **Provisionalment:** paquets nous `firebase_core` 5, `firebase_auth` 7, `google_sign_in` 7 i `shared_preferences` 2. Nom i cognoms al backend amb `PATCH /users/me` (`{"name"}`, un sol camp de 100 caràcters com a màxim) i també al `displayName` de Firebase; es tornen a separar pel primer espai. Si el backend encara no té el nom (p. ex. comptes de Google o un error en registrar-se), l'app hi desa el `displayName` en entrar. Sense URL del backend, es desa al dispositiu. Nom d'usuari amb `POST /auth/sync` (DP-028; sense servidor, al dispositiu); si s'escriu un nom d'usuari en lloc del correu, l'app demana el correu (`AuthFailure.emailRequired`). Android i web (Google amb `signInWithPopup` de Firebase a la web). Actualització #289 (2026-12-09): iOS activa també `FirebaseAuthRepository`, amb app Firebase registrada i configuració/OAuth locals; la configuració nativa queda resolta per a iOS i la IPA arrenca al telèfon; la prova funcional d'accés encara és pendent. El TODO de `main.dart` s'ha retirat; es mantenen els límits de contracte de la decisió.
- **Qui decideix:** equip + backend (contracte) · PO (criteri «usuari o correu» de #7)
- **Resolució:**

### DP-027 · Desapuntar-se: endpoint del backend i diàleg de confirmació
- **Estat:** oberta
- **Obert per:** 2026-10-23 · Claude Code (Opus 5.5) amb confirmació de l'usuari · HU «Desapuntar-se d'un esdeveniment»
- **Context:** `EnrollmentRepository.unenroll`, `DemoEnrollmentRepository`, `EnrollmentViewModel.unenroll`, `EnrollmentAction` (llista, fitxa i Agenda a través de la fitxa). Els números DP-025 i DP-026 són de `feature/autenticacio`.
- **Dubte:** el backend no té cap endpoint per desapuntar-se (només `POST /events/{id}/signup`) i no hi ha mockup de com es desapunta ni del diàleg de confirmació.
- **Opcions:** endpoint: A) `DELETE /events/{id}/signup` (simètric al d'apuntar-se) · B) un altre que acordi el backend. Interfície: A) tocar «Apuntat» obre una confirmació (com ara) · B) un botó «Desapunta'm» separat a la fitxa.
- **Provisionalment:** contracte `unenroll` idempotent amb el repositori de demostració; a la interfície, tocar «Apuntat» obre el diàleg «Vols desapuntar-te?» amb «Mantén el pla» i «Desapunta’m», perquè un toc sense voler no tregui el pla. Textos sense mockup (`TODO(DP-027)` al repositori i al diàleg).
- **Interfície B (2026-11-15, Claude Code (Opus 5.5) amb confirmació de l'usuari, Taiga #258):** l'estat i l'acció se separen. El distintiu «✓ Apuntat» (`EnrollmentStatusBadge`) surt a les targetes de llista (Inici, Descobreix, cerca, assistent), a la targeta del marcador del mapa i a la fitxa, al costat de la categoria. El botó diu què fa: «M’hi apunto» o «Desapunta’m». Disseny del distintiu sense mockup. A l'Agenda (Taiga #259), cada pla té el mateix distintiu i el botó «Desapunta’m» (`AgendaScreen.participationActionBuilder`, amb l'`EnrollmentViewModel` compartit).
- **«Desfer» a la llista (2026-11-15, Claude Code (Opus 5.5) amb confirmació de l'usuari, Taiga #257):** a la llista d'Inici, «Desapunta’m» no pregunta: el pla marxa de seguida i surt l'avís «T’has desapuntat de «…».» amb «Desfer» durant 5 segons (`unenrollUndoDelay`). El backend no rep res fins que s'acaba el temps; «Desfer» o tornar a prémer «M’hi apunto» abans no fan cap petició. Si en acabar falla, el pla torna amb l'error. Si es tanca la sessió abans, la baixa s'envia igualment. El títol de la tasca diu «anul·lar reserva», però a la interfície no es parla de reserves (`AGENTS.md`). Amb el lector de pantalla actiu, Flutter pot deixar l'avís obert més estona: passat el temps, «Desfer» ja no fa res.
- **Només «Desfer», a tot arreu (2026-11-15, decisió de l'usuari, Taiga #257 / #259):** no hi ha cap diàleg de confirmació: a la llista, Descobreix, la cerca, l'assistent, el mapa, la fitxa i l'Agenda, «Desapunta’m» treu el pla i ofereix «Desfer» durant 5 segons. Ser coherent pesa més que tenir dues maneres de desapuntar-se; desapuntar-se es pot desfer, així que no cal preguntar. Substitueix la confirmació que demanava la #259. A l'Agenda, el pla no desapareix fins que s'envia la baixa (mentrestant hi surt «M’hi apunto»).
- **Actualització 2026-12-15:** l'endpoint ja existeix (`DELETE /events/{id}/signup`, opció A) i el fa servir `HttpEnrollmentRepository`; se'n treu el `TODO(DP-027)` de `DemoEnrollmentRepository`. Continua oberta la validació de la interfície («Desfer» i textos sense mockup, `TODO(DP-027)` a `enrollment_action.dart`).
- **Qui decideix:** equip (interfície) · backend (endpoint)
- **Resolució:**

### DP-028 · Connexió amb el backend: `POST /auth/sync` i adreça del servidor
- **Estat:** resolta 2026-12-15
- **Obert per:** 2026-10-23 · Claude Code (Opus 5.5) amb confirmació de l'usuari · Taiga #73
- **Context:** `UserSyncRepository`, `HttpUserSyncRepository`, `DemoUserSyncRepository`, `FirebaseAuthRepository`, `lib/core/config/api_config.dart`, `main.dart`, `android/app/src/debug/AndroidManifest.xml`. El número DP-027 és a `feature/apuntar-esdeveniment`, encara sense fusionar.
- **Dubte:** el contracte de `POST /auth/sync` s'ha llegit de la branca `feature/auth` d'api-aprop, que encara no està fusionada; no hi ha servidor desplegat (ni URL), i el backend respon 422 tant si l'usuari encara no existeix com si el nom no és vàlid.
- **Opcions:** resposta per a «cal triar nom»: A) 422 (com ara) · B) un codi propi (p. ex. 404 o `username required`). URL: A) `--dart-define=API_BASE_URL` en executar i compilar (com ara) · B) un fitxer de configuració per entorn.
- **Provisionalment:** paquet nou `http`; la URL es passa amb `--dart-define=API_BASE_URL=…` i, si no n'hi ha, el nom d'usuari es desa al dispositiu (`DemoUserSyncRepository`, que reserva `laiasoler` per provar el nom repetit). Amb URL, s'envia el token de Firebase a `Authorization: Bearer` i es tracten 200/201, 409 i 422 (sense nom → cal triar-ne un). Si el backend no respon, es fa servir l'últim nom conegut desat al dispositiu. Si el nom ja és d'algú altre en registrar-se, el compte es crea igualment i l'usuari en tria un altre després de verificar el correu; la pantalla ho explica («El nom «…» ja és d'una altra persona»). Per avisar-ho abans de crear el compte caldria un endpoint públic del backend per comprovar si un nom està lliure. HTTP sense xifrar només a la versió de depuració. `TODO(DP-028)` al codi.
- **Qui decideix:** backend + frontend
- **Resolució:** 2026-12-15 · opció A en tots dos casos. `POST /auth/sync` és a `api-aprop` `origin/main` (desplegat a Render): 200/201 amb l'usuari, 409 si el nom ja és d'una altra persona i 422 quan cal triar-ne un. L'adreça es continua passant amb `--dart-define=API_BASE_URL`. No queda cap `TODO(DP-028)` al codi.

### DP-029 · Mapa d'Inici amb el backend: endpoint sense fusionar i adaptació de les dades
- **Estat:** oberta
- **Obert per:** 2026-10-23 · Claude Code (Opus 5.5) · Taiga #21
- **Identificador:** DP-025 a DP-028 ja són a altres branques sense fusionar; es fa servir DP-029 per no col·lidir-hi.
- **Context:** `HttpActivityMapRepository`, `ActivitiesMapViewModel`, `ActivitiesScreen` (vista Mapa), `AuthGate`, `MainShell`. L'usuari demana connectar només el mapa (no la llista) i que la fitxa oberta des del mapa també vingui del backend.
- **Dubte:**
  - `GET /events/map` (zona visible, `is-official`, `has-friends`) només és a la branca `feature/events-map` d'api-aprop (US #21), sense fusionar; aquesta branca no té les categories de `develop`.
  - Mapa i llista mostren conjunts diferents (backend / demostració), contra el mockup.
  - Les dades arriben en brut:
    - municipi i categoria són etiquetes sense accents («Tarrega», «Musica»);
    - no hi ha imatge amb URL completa ni el nom de qui crea l'activitat;
    - la data no té hora (sempre «00.00 h»);
    - `has-friends` diu si hi va alguna amistat, no si l'ha publicada.
  - La resposta per a tot Catalunya fa ~3,5 MB (1.631 activitats amb la descripció sencera).
- **Opcions:** A) fusionar `feature/events-map` i que el backend doni nom de municipi, categoria, URL d'imatge i hora · B) adaptar-ho al client (com ara).
- **Provisionalment:** B.
  - El mapa carrega la zona visible amb un 50 % de marge i no torna a demanar una zona ja carregada. Una resposta antiga no substitueix la de la zona actual.
  - Si falla, es conserven els marcadors i surt un avís amb «Tornar-ho a provar».
  - Municipi a partir de l'etiqueta (o el lloc, si no n'hi ha), primera categoria o «Activitat», imatge per defecte i creador «un usuari» sense distintiu d'amistat.
  - Lloc i adreça com a indicacions, i preu 0 si és gratuïta.
  - Sense `API_BASE_URL`, tot continua amb les dades de demostració.
  - Apuntar-se des d'una fitxa del backend falla, perquè la inscripció de demostració no troba l'activitat (DP-010).
  - `TODO(DP-029)` marca aquestes adaptacions.
- **Token (2026-10-25):** el backend ja exigeix `Authorization: Bearer` a totes les rutes (`feature/auth` fusionada). `HttpActivityMapRepository` l'envia si `AuthRepository.currentIdToken()` en retorna un; amb els comptes de demostració és nul i no s'envia. En ajuntar-ho amb el login de Firebase (`feature/autenticacio`, ja a `develop`), `FirebaseAuthRepository.currentIdToken()` retorna el token de Firebase de la sessió (`_auth.currentUser?.getIdToken()`), que Firebase renova sol.
- **Hora (2026-11-17):** la fitxa, les targetes i l’Agenda ja no mostren «00.00 h»: llegeixen l’«Horari» (`schedule`), que el formulari omple amb l’hora triada (DP-059).
- **Apuntar-se des del mapa (2026-10-25):** la inscripció i l'Agenda buscaven l'activitat només al catàleg de demostració i fallaven amb les del backend. Amb `API_BASE_URL`, `CombinedActivityRepository` busca al backend els ID numèrics i al catàleg els `demo-…`.
- **Qui decideix:** frontend + backend
- **Resolució:**

### DP-032 · Perfil propi, edició, autoria i gamificació de demostració
- **Estat:** oberta
- **Obert per:** 2026-10-21 · Codex · Taiga #230 Frontend perfil
- **Identificador:** renumerat de DP-025 a DP-032 el 2026-10-25 en integrar `develop`, per conservar la decisió d'Auth amb el número anterior.
- **Context:** mockup `perfil_1_principal.png`, figura 18 i `features/profile/`. L'usuari autoritza el frontend i confirma la tasca #230; els criteris detallats de Taiga continuen pendents.
- **Dubte:** contractes autenticats de perfil/edició/assistència, amistats, valoració rebuda i nivells/llindars inexistents; l'autoria anterior només tenia un nom no únic. No hi ha enllaç públic de perfil ni flux d'edició detallat.
- **Opcions:** A) integrar els contractes quan estiguin acordats · B) validar el perfil propi amb una projecció demo per compte i l'autoria per ID.
- **Provisionalment:** B. La identitat sempre ve de la sessió, no es força la Núria del mockup. Només `demo-laiasoler` té la foto existent, 14 amics, valoració rebuda 4,7 i 340/500 XP d'exemple; mostra els tres plans històrics disponibles amb valoracions 5/4/5. Els nous comptes comencen sense plans fets/amics/valoració i amb 0 XP; no s'inventen llindars. Apuntar-se no confirma assistència ni dona XP. `ActivityCreator.userId` és opcional; es completa al crear activitats i al fixture de Laia, i «Creats per mi» filtra només per ID. L'edició desa biografia (≤200) i municipi (≤80) opcionals en memòria per compte; no modifica la identitat d'Auth. Compartir ofereix copiar `@username`, sense URL fictícia. Cerca d'amics i perfils aliens continuen pendents. Els mòduls, textos nous i adaptacions responsives són provisionals. `TODO(DP-032)` marca les integracions.
- **Qui decideix:** frontend + backend + responsables de perfils/gamificació
- **Resolució:**

### DP-033 · Preferències de Configuració i integracions pendents
- **Estat:** resolta 2026-12-15
- **Obert per:** 2026-10-21 · Codex · Taiga #230 Frontend perfil
- **Identificador:** renumerat de DP-026 a DP-033 el 2026-10-25 en integrar `develop`, per conservar la decisió d'Auth amb el número anterior.
- **Context:** mockup `perfil_2_configuracio.png`, figura 19, `ProfileSettingsRepository` i pantalla Configuració.
- **Dubte:** falten contractes de preferències/privacitat, enviament de notificacions, bloquejos, Calendar, eliminació de compte, traduccions globals i tema fosc. No es pot afirmar que Calendar estigui connectat ni mostrar un proveïdor Google a l'accés demo.
- **Opcions:** A) completar cada integració dins de la seva història · B) habilitar canvis de preferències demo i mantenir explícitament pendents les accions sense servei.
- **Provisionalment:** B. Privacitat i quatre tipus d'avís s'editen amb confirmació del repositori i s'aïllen per compte durant l'execució; per defecte els plans no es comparteixen. No alteren la bústia rebuda ni despleguen permisos/push o un graf d'amistats. Català/Clar reflecteixen l'app actual; canviar idioma/tema, bloquejos, repetir test i eliminar compte estan desactivats amb explicació. Calendar mostra «No connectat». «Tancar sessió» utilitza l'Auth existent, espera confirmació i gestiona errors. No s'afegeixen paquets ni endpoints; el mode fosc i la internacionalització globals es faran en les seves històries. La UI informa que les preferències duren aquesta sessió de l'app. `TODO(DP-033)` marca els límits.
- **Actualització 2026-11-30:** el tema ja es pot canviar (#29, DP-087).
- **Qui decideix:** frontend + backend + responsables d'Auth/notificacions/Calendar
- **Resolució:** 2026-12-15 · opció A: cada integració s'ha fet dins de la seva història. Tema (DP-087), idioma (DP-054, DP-079), tipus d'avís (DP-084, DP-090), privacitat dels plans (DP-078), bloquejos (DP-077), eliminar el compte (DP-075), Google Calendar (DP-085) i tornar a fer el test (DP-042) ja funcionen amb el backend; els límits que queden són a aquestes DP. El `TODO(DP-033)` de `DemoProfileSettingsRepository` passa a ser un comentari normal.

### DP-034 · Mapa d'Inici: què fa tocar un grup de marcadors
- **Estat:** oberta
- **Obert per:** 2026-10-25 · Claude Code (Opus 5.5) amb confirmació de l'usuari · Taiga #79 / #21
- **Context:** `ActivitiesMap` (`_onGroupTap`, `_SamePlaceSheet`), `isSamePlace` a `activity_map_groups.dart`, llegenda del mapa. En provar-ho a l'emulador, tocar un grup no feia res.
- **Dubte:** no hi ha mockup de què passa en tocar un grup. A més, moltes activitats de l'Agenda Cultural comparteixen el mateix punt exacte (a la BD local, 2.019 de 2.335 activitats amb ubicació, en 603 llocs i fins a 32 en un de sol): apropar-s'hi no les separaria mai.
- **Opcions:** A) només apropar-s'hi · B) apropar-s'hi i, si són al mateix lloc, mostrar-ne la llista · C) mostrar sempre la llista.
- **Provisionalment:** B, triada per l'usuari («que t'augmenti la pantalla»). El mapa s'apropa fins que hi caben tots els marcadors del grup, amb 64 px de marge. Si les activitats són a menys de 0,0003° (uns 30 m) entre elles, surt un full inferior «N activitats en aquest lloc» amb el municipi, les activitats ordenades per data amb la data completa, i en tocar-ne una s'obre la fitxa. Molt a prop, Google deixa d'agrupar i els marcadors d'un mateix lloc queden apilats (provat a Girona: 4 activitats a l'Auditori i només se'n podia obrir una); per això tocar un marcador que en té d'altres al mateix lloc també mostra aquesta llista en lloc de la targeta. El llindar i el disseny del full són provisionals (`TODO(DP-034)`).
- **Qui decideix:** equip
- **Resolució:**

### DP-035 · Filtres de dates i categories: dades disponibles i contracte pendent
- **Estat:** oberta
- **Obert per:** 2026-10-25 · frontend · Taiga #87 Frontend filtrar esdeveniments
- **Identificador:** renumerat de DP-034 a DP-035 en integrar la PR #22 de `develop`, per conservar la decisió publicada del mapa amb DP-034.
- **Context:** `ActivityFilters`, `ActivitiesViewModel`, panells Dates/Categories i mapa per zona. Mockups aprovats; ID i títol de Taiga confirmats, criteris detallats demanats a l'usuari.
- **Dubte:** falta contracte de consulta amb filtres i IDs canònics de categories. El mapa pot no retornar categoria (DP-029), Mapa/Llista tenen fonts diferents i `Activity` només conté inici i una categoria. Zona/municipi no té abast ni disseny confirmats.
- **Opcions:** A) backend amb filtres, metadades i catàleg compartit · B) filtratge local sobre dades disponibles, amb límits explícits.
- **Provisionalment:** B per a Dates/Categories. Un únic valor immutable a `ActivitiesViewModel` s'aplica al catàleg i a la zona carregada; sense endpoints/paràmetres nous. Interval inclusiu de dies civils basat en l'inici; categories OR i dates AND; vuit etiquetes dels mockups, coincidència tolerant a accents i sense equivalències deduïdes. Cap categoria = sense restricció. Categories no informades excloses quan se'n tria una, amb recompte visible. Cap de setmana = dissabte/diumenge actual si ja és cap de setmana, o el següent en dies laborables. Esborrany local, Aplicar confirma, tancar descarta; filtres per sessió i només d'Inici. Zona/municipi pendent. `TODO(DP-035)` al model; detalls a `docs/activity-filters.md`.
- **Qui decideix:** frontend + backend + equip (criteris i categories)
- **Actualització 2026-10-26:** la llista consulta el servidor amb dates i categories reals abans de paginar. Les opcions deixen de ser les vuit de demostració quan s’injecta HTTP. El mapa continua limitat al filtratge local i metadades absents. Detalls a DP-038; la decisió continua oberta per font compartida i abast global.
- **Actualització 2026-11-16 · #253:** el backend `6f4979e` incorpora les categories al mapa. El filtre local ja pot comprovar totes les categories rebudes i el distintiu mostra la primera etiqueta usable. Les metadades absents es continuen tractant explícitament (DP-046). La font compartida i els filtres globals de servidor segueixen pendents.
- **Actualització 2026-12-15 · Issue #379:** el filtre local de dates ja no mira només l'inici: una activitat hi entra si algun dels seus dies cau dins l'interval (inici ≤ final de l'interval i darrer dia ≥ inici de l'interval; les permanents no acaben). Així les exposicions en curs no desapareixen del mapa.
- **Resolució:**

### DP-037 · Llista real d'Inici: paginació i metadades disponibles
- **Estat:** oberta
- **Obert per:** 2026-10-26 · frontend · ampliació de la tasca #77
- **Context:** primera tasca d'integració d'Inici autoritzada per l'usuari. Només es modifica `frontend-aprop`; `api-aprop@c94ab70` s'ha consultat, sense executar-lo ni modificar-lo. Referència #77 indicada per l'usuari; cal confirmar l'estat de Taiga abans del commit.
- **Dubte:** `GET /events` retorna una llista sense total ni cursor. El backend compta pàgines des de 0 i ordena per `enddate`, sense desempatar per ID. Les imatges de Gencat poden ser relatives i separades per comes. Les dates absents es serialitzen com `0001-01-01…` (DP-013).
- **Provisionalment:** `ActivityPage` i `getActivitiesPage` mantenen la paginació fora dels widgets. Pàgines de 50, botó explícit «Carregar més activitats», final inferit per pàgina curta/buida. Es conserva l'ordre del servidor, es fusiona per ID i un lot complet sense cap ID nou ofereix reintentar la mateixa pàgina. Una recàrrega invalida les respostes antigues. No es descarrega tot el catàleg ni es fingeix un total. `Activity.imageUrl` conserva la portada remota; només les rutes `/content/dam/` es resolen contra el domini oficial verificat `agenda.cultura.gencat.cat`. Errors d'imatge mostren un placeholder; el temps zero de Go es presenta com «Data no informada», sense inventar cap data.
- **Límits:** deduplicar no garanteix exhaustivitat amb un ordre inestable del servidor; cal desempatar per ID. Cal un contracte de dates nul·les abans de poder situar plans sense data a l'Agenda. Filtres continuen locals sobre les pàgines carregades (DP-035), amb missatge de buit parcial i accés a les pàgines següents. CORS, disponibilitat de Render, categories del mapa i filtres del servidor s'han de coordinar amb backend; no es modifiquen en aquesta tasca.
- **Qui decideix:** frontend + backend + equip (ordenació i UX de paginació). Guia i comprovacions a `docs/inici-list-backend.md`.
- **Actualització 2026-10-26:** #87 passa filtres al servidor i un lot pot unir pàgines de diverses categories. Un lot sense IDs nous ja no es rebutja: pot ser un solapament legítim entre aquestes fonts. Cada acció explícita avança la pàgina; no hi ha càrrega automàtica en bucle. Es mantenen les limitacions d’ordenació de l’API.
- **Actualització 2026-12-15:** des del canvi `fix/null-dates` del backend, les dates absents arriben com a `start-date: null`. El mapper les converteix en la mateixa data centinel·la (`unknownEventDate`, any 1) perquè una sola activitat sense data no faci fallar la llista, el mapa ni la cerca. Si el camp `start-date` falta del tot, la resposta continua sent invàlida.
- **Resolució:**

### DP-038 · Filtres d’Inici amb el contracte actual del servidor
- **Estat:** oberta
- **Obert per:** 2026-10-26 · frontend · ampliació de #87 Frontend filtrar esdeveniments
- **Context:** segona tasca autoritzada; només frontend. Contracte consultat a `api-aprop@c94ab70`: `/events` admet una categoria i dates; `/categories` retorna ID/nom; `/events/map` només límits geogràfics i no informa categories.
- **Dubte:** selecció múltiple OR sense paràmetre múltiple; etiquetes del mockup diferents de la taxonomia real; mapa sense metadades/filtres; dates en format Go estricte sense zona; sense ordre global estable entre consultes.
- **Provisionalment:** opcions HTTP carregades i validades des de `/categories`, cache de sessió amb reintent si falla. Etiqueta llegible del nom/últim segment del tag, sense equivalències semàntiques inventades. Noms visibles coincidents agrupen els seus IDs amb OR. La pàgina N és un lot de la pàgina N de cada categoria, amb màxim quatre peticions simultànies; resposta atòmica, deduplicació per ID i continuació si alguna font retorna una pàgina completa. Ordre determinista per ID de categoria i ordre del servidor dins de cada resposta; no es promet ordre cronològic global. Poden carregar-se més de 50 activitats en un lot de diverses categories. Totes les categories d’una activitat es conserven en un snapshot immutable. Dates civils inclusives `YYYY-MM-DDT00:00:00.000`, sense UTC. Canviar filtres reinicia a 0 i invalida respostes antigues. Refresc/error conserva dades només de la mateixa consulta.
- **Mapa:** es manté la consulta geogràfica existent i s’apliquen filtres locals a dades informades. Si falten categories, s’indica el nombre exclòs i s’ofereix «Veure llista»; no s’afirma falsament que no hi ha coincidències. No s’envien paràmetres que el servidor ignora ni es fan peticions de detall per cada marcador.
- **Actualització 2026-11-16 · #253:** PR #54 del backend fusionada a `6f4979e`: `/events/map` retorna les categories de les activitats. El frontend les llegeix amb el mapper compartit i filtra la zona carregada per qualsevol etiqueta rebuda. Prova HTTP de Mapa/Llista amb categoria secundària i IDs reals; contracte de categories resolt en codi, desplegament pendent de prova autenticada. Multiselecció en servidor i ordre global continuen oberts.
- **Qui decideix:** equip frontend/backend; demanar multiselecció i ordre estable al servidor, filtres/categories al mapa i confirmar la taxonomia visible. Guia: `docs/inici-server-filters.md`. Render ha esgotat 15 s a `/categories`; verificació autenticada pendent. No es canvia cap fitxer del backend.
- **Resolució:**

### DP-039 · Avisos HTTP: identitat real, tipus, context i dependències del servidor
- **Estat:** oberta
- **Obert per:** 2026-10-26 · frontend · ampliació de #86 Frontend pantalla notificacions
- **Context:** integració autoritzada només al frontend. Contracte de notificacions, perfils i middleware contrastat amb `api-aprop@c94ab70` i `origin/develop@d01f231`; aquests fitxers no han canviat entre les revisions. Usuari confirma accions socials fora de l’Sprint 1.
- **Dubte:** IDs de tipus generats, identitat de Firebase diferent del UUID intern, Social sense subtipus/estat, context nullable/eliminat, timestamp sense zona i rutes de notificacions sense comprovació del destinatari autenticat. No es troba cap productor automàtic de recordatoris/recomanacions al `develop` inspeccionat.
- **Provisionalment:** token i capçaleres d’una operació fixats; `/users/me` ha de retornar UUID real i correspondre al FirebaseUID/UUID sol·licitat. No es deriva ni s’inventa l’ID. DTO estricte amb propietari, ID, tipus, data i lectura; els errors no es transformen en buit. `/notificationtypes` classifica per noms definits, no IDs fixos. Social es presenta genèric; tipus desconeguts continuen a Tots com «Avís». Es consulta el context per ID únic amb màxim quatre peticions simultànies; falta de context no esborra l’avís. Activitat eliminada sense enllaç mort; error temporal permet obrir la fitxa. Reminders/recomanacions no reben actors encara que el DTO contingui `friend-id`. Dates amb offset es respecten; sense zona es mantenen locals fins a acordar la política. La lectura comprova destinatari amb GET abans de POST i només confirma després de resposta correcta; la comprovació client no substitueix l’autorització del servidor.
- **Pendent del backend:** autoritzar GET/list/read pel destinatari de la sessió i evitar confiar en l’ID rebut; establir zona horària RFC 3339 amb offset; confirmar generació de recordatoris/recomanacions si entra a l’Sprint 1, perquè només s’ha trobat creació via `POST /notifications`. La consulta de disponibilitat a `/notificationtypes` ha esgotat 15 s sense resposta HTTP. No s’han executat backend, migracions ni escriptures reals.
- **Fora de l’Sprint 1:** acceptar/rebutjar amistats, subtipus i estat de sol·licituds, graf social. L’adaptador HTTP no emet sol·licituds accionables ni simula una confirmació. Demo conserva els exemples del projecte final.
- **Qui decideix:** equip frontend/backend. Guia `docs/notifications-backend.md`; missatge revisable per comunicar `docs/notifications-backend-handoff.md`.
- **Actualització 2026-10-27 · PR #31:** sincronitzada amb `origin/develop@572612a`, que ja resol l’UID al backend. Avisos envia només bearer; desapareix `X-User-ID` i la dependència de `ApiClient.isCanonicalUuid`. La validació del UUID real es conserva al mapper; les proves comproven que no s’envia cap identitat auxiliar. Es conserven DP-040 (Perfil), DP-031 (verificació web) i la resolució de DP-036.
- **Actualització 2026-12-05 · #130 (història #18):** contracte verificat a `api-aprop@2b2ccfa`.
  `Recomanacio` identifica el filtre i conserva `event`; consulta i lectura no toquen inscripcions.
  Hi ha productors de recordatoris, però encara no de recomanacions rebudes: pendent #129.
  Proves HTTP específiques de lectura, reobertura, inscripció prèvia, acció explícita a la fitxa,
  404 i fallada temporal. Guia [Recomanacions a Avisos](recommendation-notifications.md).
- **Resolució:**

### DP-040 · Perfil HTTP, capacitats i camps sense contracte
- **Estat:** oberta · 2026-10-27 · Taiga #230 Frontend perfil.
- **Context:** ampliació autoritzada del perfil propi, només frontend. Referència: handlers/models/services de `api-aprop` a `origin/develop@a67ae9e`, llegits sense modificar-los. DP-039 es reserva per a la integració d’Avisos publicada a la branca separada `feature/notifications-backend` (`8089a9d`); no es reutilitza.
- **Disponible:** `GET /users/me`, `PATCH /users/me` (nom/username/biografia/`show-plans`), `POST /users/me/avatar` i `GET /users/me/created-events`. Identitat validada amb UUID real i Firebase UID del compte; bearer capturat per operació. Sense `X-User-ID` ni dades Auth/Demo substituint errors.
- **Adaptació provisional:** metadades i creades tenen càrregues/errors independents. `plans-count` s’etiqueta «Plans», no assistències confirmades; `completed-plans-count` només compta inscripcions acabades i no omple «Plans fets». HTTP inicia «Creats per mi»; historial confirmat pendent. L’XP s’ensenya tal com arriba. Sense el contracte de nivell (actualització #214), el FK `level` no es converteix en insígnies. Demo conserva els seus exemples.
- **Camps pendents:** municipi, historial/valoracions de plans amb assistència confirmada i preferències de notificació. Les metadades de nivell queden cobertes pel contracte #213 (vegeu l’actualització #214). Només `show-plans` es desa al servidor; els quatre interruptors d’avisos queden pendents. Social fora del Sprint 1 segons l’usuari. Test d’interessos (amb endpoints propis), Calendar, eliminació, idioma/tema i bloquejos requereixen les seves històries; no s’integren aquí.
- **Foto:** necessitat concreta de seleccionar un fitxer per al multipart existent; s’afegeix `image_picker ^1.2.4` (plugin oficial Flutter), encapsulat darrere `ProfileImagePicker`. Només galeria; text d’accés a fotos a iOS, sense càmera/micròfon. JPEG/PNG/WebP segons S3 del backend. Màxim de 5 MiB comprovat sobre el multipart complet, abans d’enviar. Android recupera l’estat d’una selecció interrompuda però demana triar de nou: mai puja un fitxer antic automàticament.
- **Validació:** nom no buit ≤100 bytes UTF-8, biografia ≤500 bytes UTF-8 i username `[A-Za-z0-9_]{3,30}`. HTTP 409 mostra nom ocupat; només s’aplica la resposta confirmada. AppBar, compartir i crear activitat consumeixen el nom/username confirmats del perfil.
- **Qui decideix:** equip frontend/backend per tancar les diferències amb els mockups i producte/PO per confirmar l’emplenat de la barra d’XP (`experience / next-level-experience` vs relatiu a `current-level-experience`); cal prova autenticada a Render, persistència entre execucions, configuració/accessibilitat S3 i galeria en Android/iOS físic. Guia i peticions concretes: `docs/profile-backend.md`.
- **Relació:** actualitza parcialment DP-032 i DP-033; no les dona per resoltes ni completa les històries socials/gamificació.
- **Actualització 2026-12-02 · #214:** GET `/users/me` i GET `/users/{id}` poden incloure `level` (1..5), `level-name`, `current-level-experience`, `next-level-experience` (`null` al nivell màxim) i `badges[].unlocked` (contracte #213). El mapper els projecta a `ProfileProgress` i `ProfileScreen` mostra les cinc insígnies (assolides, l’actual amb contorn verd, les pendents amb cadenat) i la barra. La fracció és `experience / next-level-experience`, la mateixa relació que l’etiqueta «340 / 500 XP» (pendent de confirmació per producte/PO); `current-level-experience` es conserva com a llindar del nivell actual i no canvia l’emplenat. Si aquests camps no hi són o arriben malformats, es recau en el comportament anterior (només l’XP, sense trencar `GET /users/me` ni inventar insígnies). El perfil aliè no mostra la secció. Municipi, historial d’assistència i la resta d’aquesta DP segueixen oberts.
- **Actualització 2026-12-03:** l'usuari confirma l'emplenat de la barra `experience / next-level-experience` (opció A). La resta d'aquesta DP continua oberta.
- **Actualització 2026-12-15 · Issue #372:** el comptador «Plans» del perfil propi mostra `completed-plans-count` mentre carrega i, quan arriba la llista de «Plans fets» (`GET /users/{id}/attended`, assistència confirmada), passa a mostrar-ne la longitud, també en recarregar. El servidor compta les inscripcions acabades encara que no s'hagi confirmat l'assistència (13 contra 5 al compte de prova). Els perfils d'altres persones continuen amb `completed-plans-count`. Es pot tornar al valor del servidor si el backend compta només les assistències confirmades.
- **Resolució:**

### DP-041 · Descobreix HTTP: preferències, seleccions i cerca paginada
- **Estat:** oberta · 2026-10-27 · Taiga #96 Frontend de cerca.
- **Context:** només frontend, branca `feature/discovery-backend` des de `60fbebc`; backend contrastat a `be6c25e`, conservat sense canvis. Actualitza parcialment DP-024; no completa social ni el frontend del test.
- **Disponible:** `GET /users/me`, `/preferences`, `/events/recommended`, `/events/popular` i `/events/search`. Bearer fixat per operació i propietat del perfil validada; sense UUID inventats ni `X-User-ID`. Seleccions inicials de 5 activitats a pàgina 0, sense afirmar que siguin exhaustives. La cerca usa pàgines de 20, també des de 0.
- **Estats:** preferències buides no criden recomanacions i s’expliquen a «Per a tu». Errors de preferències/recomanacions/populars s’indiquen per secció, preservant dades confirmades en refrescar; 401/403 són globals. Sense successos buits de JSON invàlid ni propostes oficials/comunitàries substituint el ranking.
- **Cerca:** resultat immutable amb total i continuació; es comproven query, pàgina i mida rebudes. Deduplicació per ID, una continuació alhora, reintent sobre el mateix cursor i invalidació de respostes en editar/esborrar/refrescar/sortir. Es conserven cards i cursor davant errors de pàgina. El total és el del servidor, no el recompte carregat.
- **Límits backend:** recomanacions ordena dins d’una pàgina i retorna 500 per pesos de categories absents. Populars/recomanacions no filtren activitats acabades; la cerca usa la consulta completa amb ILIKE sobre títol/lloc/municipi/descripció, sense categories ni folding d’accents de Demo. El join exterior de cerca no garanteix ordre explícit entre files; s’ha de garantir agrupació i ordre estable al servidor.
- **Provisionalment:** conservar l’ordre/dates reals i mostrar error de recomanacions sense amagar populars. El text de cerca no promet categories. La UI mostra el test pendent sense inventar un accés a una pantalla inexistent. Els nous missatges i la continuació de cerca reutilitzen estils/components del projecte. `TODO(DP-041)` marca els límits de ranking al repositori.
- **Qui decideix:** equip frontend/backend per ordre global, preferències incompletes, vigència temporal i semàntica de cerca. Guia i missatge de traspàs a `docs/discovery-backend.md`. Cal prova autenticada a Render i en Android/web; no s’ha modificat ni executat el backend.
- **Resolució:**

### DP-042 · Test d’interessos: «m’agrada» no inscriu i accés només des de Configuració
- **Estat:** oberta
- **Obert per:** 2026-10-28 · agent (Claude Code, Opus 5.5) · Taiga #99
- **Context:** `lib/features/interest_test/`, `profile_settings_screen.dart`, `main_shell.dart`; backend `GET/POST /preferences/test` (`api-aprop` `origin/develop`).
- **Dubte:** la petició diu «si llisca a la dreta li agrada i *se lo apuntamos*». S’ha interpretat com a registrar la resposta (`likes: true`), no com a inscriure l’usuari a l’activitat: el test mostra fins a 25 activitats (ordenades per ID, potser ja passades) i apuntar-se és una intenció d’assistir. Tampoc no està decidit si el test s’ha de mostrar en el primer accés (mockups) ni si cal refrescar «Per a tu» en acabar.
- **Opcions:** A) només registrar el gust (fet) · B) a més, inscriure a les activitats que agraden · C) oferir «Apuntar-m’hi» a la targeta, separat del gust.
- **Provisionalment:** A. Les respostes s’envien totes juntes en acabar (el backend només accepta el lot sencer); si falla, es conserven i es pot reintentar. Accés des de Configuració › «Tornar a fer el test d’interessos». `TODO(DP-042)` a `interest_test_screen.dart`.
- **Qui decideix:** equip / PO
- **Resolució:**

### DP-045 · Mapa a la web: els clics sobre la targeta arriben al mapa
- **Estat:** oberta
- **Obert per:** 2026-11-15 · Claude Code (Opus 5.5) a petició de l'usuari · Taiga #255 / #258
- **Context:** `ActivitiesMap._onMapTap` (`activities_map.dart`).
- **Dubte:** a la web, el mapa de Google queda per sota de Flutter i rep també els clics fets sobre la targeta, els panells i els calendaris. En prémer «M’hi apunto» a la targeta del marcador, el mapa ho prenia com un toc al mapa i la tancava. A Android no passa.
- **Opcions:** A) ignorar el toc al mapa que arriba just després d'un clic sobre qualsevol cosa de Flutter que el tapi: targeta, avís de «Desfer», diàlegs (fet) · B) el paquet oficial `pointer_interceptor`, que talla els clics damunt del mapa; serviria també per als panells i calendaris (#255), però és una dependència nova.
- **Provisionalment:** A, amb un marge de 500 ms (`_cardClickEcho`). Sense paquets nous (`TODO(DP-045)`). El mapa encara pot rebre l'arrossegament fet sobre la targeta.
- **Correcció iOS (2026-12-11, #289):** el hit test del mapa iOS és
  `RenderUiKitView`, no `PlatformViewRenderBox`. El guard anterior marcava cada
  pointer-up sobre el mapa com un toc d'overlay i descartava el callback natiu
  del marcador durant 500 ms. Es reconeixen les dues superfícies; es conserva
  la protecció de les superposicions Flutter. Prova de regressió amb el
  RenderUiKitView real: reproducció abans del canvi, targeta i navegació correctes
  després. Pendent acceptació a l'iPhone amb la IPA actualitzada.
- **Qui decideix:** equip (paquet nou)
- **Resolució:**

### DP-057 · Geolocalització al mapa d'Inici: paquet, permís i disseny
- **Estat:** oberta
- **Identificador:** es va obrir com a DP-049; renumerada a DP-057 en integrar develop (de la DP-047 a la DP-056 ja estan agafades).
- **Obert per:** 2026-11-17 · Claude Code (Opus 5.5) a petició de l'usuari · Taiga #266
- **Context:** `UserLocationRepository`, `GeolocatorUserLocationRepository`, `UserLocationViewModel`, `ActivitiesMap` (punt «ets aquí» i botó «La meva ubicació»), `AndroidManifest.xml`, `Info.plist`, `UserLocationTheme` a `app_theme.dart`.
- **Dubte:**
  - Cal un paquet nou per al permís i la posició (`geolocator`).
  - El mockup (fig. 7) té el botó, però no se'n coneix la posició, l'aspecte ni quan s'ha de demanar el permís.
  - A la web, Google Maps no dibuixa el punt blau (`myLocationEnabled` no hi funciona).
- **Opcions:** A) demanar el permís en prémer el botó · B) demanar-lo en obrir el mapa, com Google Maps.
- **Provisionalment:** A.
  - `geolocator` 14 per al permís i la posició a Android, iOS i web.
  - El permís només es demana en prémer el botó. Si ja s'havia donat, en obrir el mapa surt on és la persona sense preguntar res, però el mapa no s'hi mou.
  - Punt i cercle de precisió dibuixats per l'app (iguals a la web i al mòbil), en blau `#1A73E8` com Google Maps.
  - Botó rodó a baix a la dreta, que puja amb la targeta (des de #317 ja no hi ha «Assistent» a sota). En prémer-lo, el mapa hi va amb zoom 14.
  - Si no es pot, un avís explica per què: permís denegat; denegat per sempre (amb «Configuració» al mòbil, o com fer-ho al navegador a la web); ubicació del dispositiu desactivada (amb «Activar»).
  - Només s'escolta la posició mentre el mapa és visible, cada 10 m.
  - Textos sense mockup. `TODO(DP-057)` marca aquestes adaptacions.
- **Qui decideix:** equip (paquet nou) + disseny

### DP-046 · Categories d’Inici: entrades sense nom i catàleg buit
- **Estat:** oberta · 2026-11-15 · Taiga #253 [FE] Corregir que no es mostren les categories.
- **Identificador:** renumerada de DP-045 a DP-046 en integrar develop per conservar la decisió publicada de clics sobre el mapa.
- **Context:** filtre «Categories» compartit per Mapa/Llista a `frontend-aprop@5b0c95c`; backend consultat a `api-aprop@0fdba4f`, sense modificar-lo. El catàleg de proves existent ja inclou una fila amb nom buit, mentre que el carregador del filtre rebutjava tota la resposta quan en trobava una. Un catàleg buit també quedava en memòria durant tota la sessió i el panell no oferia reintent.
- **Provisionalment:** ometre únicament entrades amb ID vàlid i nom sense etiqueta visible; conservar noms i IDs reals de totes les altres categories, inclosos els àmbits. Un objecte invàlid, un ID invàlid, un nom que no és text o un error HTTP continuen sent errors amb reintent. Compartir peticions simultànies, conservar en memòria el catàleg no buit i permetre tornar a consultar una resposta buida des del mateix panell. `TODO(DP-046)` al repositori HTTP.
- **Mapa (actualització 2026-11-16):** PR #54 del backend fusionada a `6f4979e`, amb categories a `/events/map`. El mapper compartit elimina etiquetes sense nom visible abans de triar el distintiu i conserva totes les vàlides per filtrar. Es comproven categories secundàries i canvi de vista amb el mateix filtre, sense peticions de detall per marcador. Es manté l’avís només per activitats genuïnament sense categoria usable.
- **Verificació:** regressions de repositori i de panell HTTP des de Mapa/Llista, amb una entrada sense nom al costat de categories vàlides; reintent de catàleg buit. Tres regressions addicionals reproduïdes abans de corregir la conversió, inclòs el recorregut complet de categories del mapa. La consulta a Render sense sessió retorna 401: manca comprovació autenticada de producció; la presència del codi fusionat no acredita desplegament.
- **Qui decideix:** frontend/backend per a la neteja de dades i el contracte de categories del mapa. Guia `docs/inici-server-filters.md`.
- **Resolució:**

### DP-047 · Contrast del logotip sobre el fons de l’app
- **Estat:** oberta · 2026-11-16 · Taiga #262 [FE] Ajustar contrast i color del logotip respecte al fons.
- **Context:** el PNG original té fons crema texturat i marges amplis. Inici i Login el pintaven directament, amb un rectangle diferent del fons del tema i poca mida útil per al símbol.
- **Provisionalment:** derivació transparent del recurs existent, conservant mapa, tres marcadors, text i paleta. S’elimina el fons i es redueix el marge sense canviar el tema global. L’original queda intacte. `APropLogo` centralitza la mateixa imatge i semàntica a les dues pantalles, mantenint alçades de 80 i 96 píxels lògics respectivament. El mode fosc queda fora d’aquesta tasca.
- **Verificació:** dues proves reprodueixen el fons opac abans del canvi i comproven transparència i contrast del color majoritari del logo sobre les superfícies clares després. Revisió visual de captures renderitzades amb Flutter. Guia `docs/branding.md`.
- **Qui decideix:** equip/PO per validar l’edició visual de marca; la representació és reversible perquè es conserva el recurs original.
- **Resolució:**

### DP-056 · Recuperar la contrasenya: disseny i textos sense mockup
- **Estat:** oberta
- **Identificador:** es va obrir com a DP-047; renumerada a DP-056 en integrar develop (la DP-047 és el logotip i de la DP-048 a la DP-055 ja estan agafades).
- **Obert per:** 2026-11-16 · Claude Code (Opus 5.5) amb confirmació de l'usuari · Taiga #263 (US #11)
- **Context:** `ForgotPasswordScreen`, `ForgotPasswordViewModel`, enllaç «Has oblidat la contrasenya?» de `LoginScreen`, `AuthRepository.sendPasswordResetEmail`.
- **Dubte:** no hi ha mockup de la pantalla. La tasca #118 (Arnau) descrivia el mateix frontend; l'usuari ho fa tot a la #263 i avisa l'Arnau.
- **Provisionalment:** pantalla pròpia amb el mateix estil que «Verifica el teu correu». Si al login hi ha escrit un correu, ja hi ve. Després d'enviar, sempre es mostra el mateix missatge («Si hi ha un compte amb aquest correu…»), sense revelar si el compte existeix (CA2): si Firebase respon `user-not-found`, es tracta com un enviament correcte. Espera de 60 s entre enviaments, com a la verificació. La contrasenya nova es tria a la pàgina de Firebase que obre l'enllaç (correu en català). `TODO(DP-056)` a la pantalla.
- **Qui decideix:** equip (disseny)

### DP-048 · Navegació de les fitxes obertes des del xat
- **Estat:** oberta · 2026-11-16 · Taiga #261 [FE] Amagar menú de navegació inferior en obrir el xat.
- **Context:** la tasca demana explícitament ocultar el menú en obrir l’Assistent. Les recomanacions poden obrir una fitxa sobre el xat, mentre que els mockups anteriors mostraven navegació inferior a les fitxes.
- **Dubte:** mantenir el flux del xat sense barra també en aquestes fitxes o tornar-la a mostrar temporalment.
- **Provisionalment:** mantenir-la amagada fins a sortir de `/assistant`. Això conserva la seqüència xat → fitxa → xat → Inici; les fitxes obertes des de les seccions habituals continuen amb barra. `TODO(DP-048)` a `MainShell._openAssistant`. La conversa i les inscripcions mantenen els ViewModels compartits.
- **Verificació:** recorregut d’inscripció des del xat, fitxa i retorn; restauració de barra amb fletxa, retorn del sistema i dreceres a Agenda/Configuració.
- **Qui decideix:** equip/PO a la revisió visual de #261. Ocultar la barra al xat ja és el requisit explícit; només queda oberta la fitxa que s’hi obre a sobre.

### DP-059 · Horari i informació extra de les activitats no oficials
- **Estat:** oberta · 2026-11-17 · Claude Code (Opus 5.5) amb confirmació de l’usuari · Taiga #189
- **Identificador:** es va obrir com a DP-051; renumerada a DP-055 i després a DP-059 en integrar develop (la DP-054 i la DP-055 són de #28, idiomes).
- **Context:** formulari «Crea una activitat» / «Edita l’activitat» (`CreateActivityViewModel`), `activity_json_mapper.dart`, targetes, Agenda i fitxa. Backend consultat a `api-aprop@develop` sense modificar-lo: `POST /events` i `PUT /events/{id}` desen `schedule`, `modality`, `permanent` i `activity-url`.
- **Decisions de l’usuari:**
  - **Hora:** `start-date` només desa el dia (DP-029), i l’app mostrava sempre «00.00 h». Ara es mostra l’«Horari» (`schedule`); si no n’hi ha i l’hora és 00.00, només surt el dia. En crear o editar, l’horari es genera amb les rodes, en el format d’hora de l’idioma actiu («19.00 h», o «19.00 h – 21.00 h» si acaba el mateix dia) i s’hi pot afegir un text opcional («19.00 h · Durada: 1 h», màxim 120 caràcters).
  - **Categories:** fins a 3 per activitat (DP-018). Les targetes i l’Agenda mostren la primera i «+N»; la fitxa, totes.
  - **Formulari:** «Modalitat» (Presencial / En línia / Les dues), amb un enllaç opcional per connectar-s’hi si no és presencial, i «Activitat permanent».
  - **Només es mostren (no al formulari):** web, enllaços relacionats, entrades, correu i telèfon. Correu i telèfon no es demanen a les activitats no oficials per privadesa.
- **Dubtes:**
  - La modalitat s’envia amb els valors de l’`enum` de la BD (`Face-to-Face`, `Online`, `Online and Face-to-Face`); no hi ha contracte escrit.
  - En editar, l’hora d’inici (i de fi) es llegeix del principi de l’horari (accepta «19.00 h», «19:00 h» i «19:00»), perquè el backend la torna a 00.00; el text que la segueix és la nota opcional. Si l’horari s’ha escrit d’una altra manera, es mostra sencer com a nota.
  - Les activitats de l’Agenda Cultural tenen l’horari en text lliure i pot ser llarg: a les targetes se’n mostra la primera línia (màxim 40 caràcters).
- **Codi:** `TODO(DP-059)` al mapper (valors de `modality`) i a la generació de l’horari.
- **Qui decideix:** frontend + backend (valors de `modality`)
- **Resolució:**

### DP-060 · Pestanyes Inici i Mapa (#273): desviació del mockup
- **Estat:** oberta · 2026-11-20 · Claude Code (Opus 5.5) amb confirmació de l’usuari · Taiga #273
- **Context:** `MainShell` (barra inferior, capçaleres i botons flotants), `DiscoverScreen`, `ActivitiesHeader`.
- **Dubte:** al mockup, Inici és el mapa/llista i Descobreix és una pestanya a part. La tasca #273 els intercanvia.
- **Decisions de l’usuari:**
  - Pestanyes: «Inici» (icona de casa) mostra les recomanacions de Descobreix; «Mapa» (icona de mapa), al lloc on era Descobreix, mostra el mapa i la llista. Clau nova `navMap`.
  - Capçalera d’Inici: «AProp!» (el logotip) al centre, el «+» per crear una activitat a l’esquerra i la lupa de la cerca a la dreta. El camp de cerca que hi havia a dalt de les recomanacions desapareix, perquè ja hi és la lupa.
  - El botó «Assistent» surt a Inici i al Mapa; l’assistent s’obre a la pestanya on es prem. El «+» ja no surt al Mapa.
  - **#317 (2026-12-05, comentari del professor):** el Mapa ja no té el botó «Assistent», que tapava els marcadors. Només surt a Inici.
- **Deduït (sense confirmar):**
  - Els enllaços de l’assistent `home` i `discover` porten tots dos a Inici, perquè ara Inici mostra Descobreix. Cap enllaç no porta al Mapa.
  - La pestanya «Mapa» continua obrint-se amb la llista (DP-022: si Google Maps falla, l’app no queda bloquejada). La #274 la deixa només amb el mapa i la llista com a reserva.
  - El logotip de la capçalera d’Inici fa 40 px d’alçada (cap en una barra de 56 px); DP-047 fixava 80 px quan era a la pantalla. Validació de marca pendent.
  - En crear o editar una activitat, les recomanacions d’Inici es tornen a carregar; en tornar del formulari es veu Inici, no la llista.
  - El feed d’Inici deixa 96 px al final perquè el botó «Assistent» no tapi l’última targeta.
- **Qui decideix:** equip (disseny)
- **Resolució:**

### DP-061 · Mapa a pantalla completa (#274): sense llista ni capçalera
- **Estat:** oberta · 2026-11-20 · Claude Code (Opus 5.5) amb confirmació de l’usuari · Taiga #274
- **Context:** `ActivitiesScreen`, `MapFilterBar` (nou; substitueix `ActivitiesHeader`), `google_maps_availability*.dart`, `MainShell`.
- **Decisions de l’usuari:**
  - La pestanya Mapa és només el mapa, a tota la pantalla i sense capçalera. A sobre hi suren el camp «Cerca activitats» (obre la cerca, a la mateixa pestanya) i una sola fila de xips que es desplaça: Dates, Categories i, si hi ha filtres, un xip només amb la icona per treure’ls.
  - Ja no hi ha llista ni selector Mapa / Llista. Per complir el CA3 de la #21 (si Google Maps falla, l’app no queda bloquejada), la llista surt en lloc del mapa quan Google Maps no es pot dibuixar.
- **Deduït (sense confirmar):**
  - «No es pot dibuixar» vol dir que a la web no s’ha carregat el script de Google Maps (`google.maps`, p. ex. sense clau). Al mòbil el mapa és del sistema i es considera sempre disponible: sense clau surt gris i no se’n pot detectar l’error.
  - Els xips mostren la selecció en lloc del nom del filtre («Avui», «Música»), com a Google Maps.
  - Desapareix el xip desactivat «Catalunya» (filtre d’ubicació encara no fet); el botó «La meva ubicació» ja és al mapa.
  - L’avís d’activitats sense categoria ja no ofereix «Veure llista».
  - `ActivitiesViewModel` continua carregant el catàleg per als filtres i per al mapa sense backend, encara que no hi hagi llista.
- **Qui decideix:** equip (disseny)
- **Resolució:**

### DP-066 · Onboarding del test d’interessos (#30): «Ara no» en memòria, `/preferences/test/status` i Demo
- **Estat:** descartada 2026-12-15
- **Context:** `AuthGate` (`_InterestTestOnboardingGate`), `InterestTestRepository.hasCompletedTest`, `HttpInterestTestRepository`, `DemoInterestTestRepository`, `InterestTestScreen`.
- **Dubte:**
  - `GET /preferences/test/status` (`{"completed": bool, "date-taken": RFC3339|null}`) s’implementa en paral·lel al backend i pot no estar desplegat encara.
  - Si l’usuari prem «Ara no» durant l’onboarding, no està decidit si l’omissió ha de durar només l’execució actual o persistir al dispositiu entre reinicis.
  - En mode Demo, mostrar l’onboarding automàticament a tots els comptes interrompria els fluxos de demostració i les proves existents d’`AuthGate`.
- **Opcions:** persistència de «Ara no»: A) només en memòria durant l’execució actual (com ara) · B) persistir per compte a `shared_preferences`. Mode Demo: A) `completed = true` per defecte i configurable al constructor (com ara) · B) `completed = false` per defecte.
- **Provisionalment:** A en tots dos casos. Si `hasCompletedTest()` falla (error HTTP, xarxa o format), l’onboarding s’omet i mai no bloqueja l’entrada a `MainShell`. L’omissió es guarda a `_onboardingHandledUsers` dins d’`AuthGate` durant l’execució actual (`TODO(DP-066)`). `DemoInterestTestRepository` parteix de `completed = true` (passa a `true` en enviar respostes i accepta `completed: false` per provar l’onboarding). Les categories del test reutilitzen `parseActivityCategories` (`agenda:categories/*` i `agenda:ambits/*` netejades i deduplicades, coherent amb `activityFromJson`) i la descripció a la targeta es trunca a 3 línies amb el·lipsi.
- **Qui decideix:** equip + backend (contracte `/preferences/test/status` i UX d’omissió)
- **Resolució:** 2026-12-15 · substituïda per DP-080, que desa al servidor (`POST /preferences/test/prompted`) i al dispositiu que l'onboarding ja s'ha mostrat i fa servir `GET /preferences/test/status`. El mode Demo continua amb `completed = true` per defecte; el `TODO(DP-066)` de `DemoInterestTestRepository` passa a ser un comentari normal. Atenció: el número DP-066 també el fa servir la decisió de l'acceptació d'amistat (#164), que continua oberta i conserva el seu `TODO(DP-066)`.

### DP-075 · Eliminar compte (#10): confirmació i comportament sense backend
- **Estat:** oberta · 2026-11-21 · Claude Code (Opus 5.5) amb confirmació de l’usuari · Taiga #117 (història #10)
- **Identificador:** les DP-071 a DP-074 són a altres branques o PR; es fa servir la DP-075.
- **Context:** `AuthRepository.deleteAccount`, `UserSyncRepository.deleteAccount`, `ProfileSettingsViewModel.deleteAccount`, `_DeleteAccountDialog` a `profile_settings_screen.dart`. Backend consultat a `api-aprop@develop` sense modificar-lo (#116, tancada): `DELETE /users/me` esborra les dades de PostgreSQL, la foto de S3 i el compte de Firebase, i respon 204 (502 si Firebase falla).
- **Decisions de l’usuari:**
  - El diàleg explica què s’esborra i que és irreversible, i el botó coral només s’activa en escriure «ELIMINAR» («DELETE» en anglès).
  - En mode Demo, el compte s’esborra durant l’execució: no s’hi pot tornar a entrar fins a reiniciar l’app.
- **Deduït (sense confirmar):**
  - El mockup (fig. 19) només mostra l’opció en coral; el text del diàleg i dels errors no té mockup.
  - Un 404 es tracta com a esborrat (el compte ja no existia).
  - Si falla, el compte es conserva, la sessió continua oberta i surt un avís a baix (l’error de dalt de Configuració quedaria fora de la pantalla).
  - Amb Firebase però sense backend, l’app esborra el compte de Firebase ella mateixa; Firebase pot demanar haver iniciat sessió fa poc i aleshores surt l’error.
- **Codi:** sense `TODO`; vegeu `docs/profile.md`.
- **Qui decideix:** equip/PO (textos i confirmació)

### DP-113 · Antelació dels recordatoris a Configuració: format de `notification-before` i rang

- **Estat:** oberta · 2026-12-15 · frontend + backend.
- **Context:** el backend ja guarda `notification-before` (per defecte `3 days`) i el fa servir per als recordatoris i les recomanacions. L'app no el podia canviar.
- **Discrepància del contracte:** l'OpenAPI diu `^[0-9]+ days$`, però `GET /users/me/settings` el retorna com `"<m> mons <d> days <u> usecs"` (`intervalToString`). L'app **escriu** `"N days"` per `PATCH /users/me` i **llegeix** tots dos formats; mesos o fraccions de dia no es converteixen i amaguen el control (`parseAdvanceDays`).
- **Rang provisional:** 1–30 dies. El backend no hi posa límit i `0` no avisaria mai. `TODO`/referència `DP-113` a `notification_preferences.dart`.
- **Confirmació:** com la resta de preferències, només és desat si la relectura de `GET /users/me/settings` coincideix; mai es dona un 200 per bo.
- **Petició al backend:** que `GET` retorni el format de l'OpenAPI (o actualitzar l'OpenAPI), i validar el rang acceptat.
- **Qui decideix:** equip (backend per al format; frontend/PO per al rang).

### DP-108 · Gestió de denúncies admin (#324): presentació sense mockup específic

- **Estat:** oberta.
- **Obert per:** 2026-12-08, implementació frontend de la tasca #324 / US #44.
- **Dubte:** no hi ha un mockup aprovat de la cua i del detall de denúncia administrativa.
- **Presentació provisional:** llista paginada amb filtres d’estat/tipus, detall amb dades
  originals i resolució, accés a les fitxes admin existents i confirmació amb motiu que
  explica l’efecte d’acceptar o rebutjar. Responsive, ca/es/en i tema clar/fosc compartits.
- **Contracte confirmat:** GET de llista/detall i POST de resolució ja existeixen. R14/R15,
  motiu d’1–1000 punts Unicode i retirada/desactivació en acceptar provenen del backend.
- **Pendent:** acordar la presentació amb frontend/PO i validar el flux amb servidor desplegat.
- **Codi:** `TODO(DP-108)` a `admin_reports_screen.dart`. Guia: `docs/admin-reports.md`.
- **Qui decideix:** equip frontend/PO.
- **Resolució:** pendent.

### DP-112 · Dia previst per a activitats de llarga durada i indicador del calendari (#368)

- **Estat:** oberta · 2026-12-12 · frontend · Taiga #368.
- **Obert per:** 2026-12-12 · frontend · Taiga #368.
- **Context:** `AgendaViewModel`, `AgendaScreen`, `AgendaDaySheet`, `AgendaPlanCard`, `MonthCalendar`, `PlannedDayRepository`, `SharedPreferencesPlannedDayRepository`.
- **Dubte:** el contracte actual d’inscripció del backend (`POST /events/{id}/signup`, `GET /users/{userId}/events`) no guarda cap dia previst d’assistència; tampoc hi ha mockup aprovat per al selector de dia ni per al nou destacat del calendari mensual.
- **Opcions:** A) desar el dia triat localment per compte a `SharedPreferences`, col·locar per defecte les activitats de llarga durada (>14 dies) o permanents vigents al dia d’avui, oferir «Triar dia» / «Canviar dia» dins la targeta de l’Agenda i destacar els dies amb plans amb fons `secondaryContainer` + punt de 7×7 px · B) afegir un camp de data prevista a la taula d’inscripcions del backend i demanar el dia també en prémer «M’hi apunto».
- **Provisionalment:** opció A. Les activitats vigents de >14 dies o permanents es col·loquen per defecte a `today` (o `startsAt` si comencen en el futur) fins que la persona tria un dia dins del rang vigent (horitzó de 2 anys per a les permanents), desat localment per `userId`. Les activitats curtes (2–14 dies) mantenen l’expansió dia a dia. El calendari destaca els dies amb plans amb cercle `secondaryContainer` i punt de 7×7 px (contrast WCAG AA en clar i fosc). Si el dia triat ja ha passat però l’activitat segueix vigent, el pla passa als plans passats. En desinscriure’s s’esborra el dia desat. Quan es fusioni #134 («Com va anar?»), `startedPlans` haurà d’ometre els plans de llarga durada amb dia previst posterior a avui (seguiment pendent). `TODO(DP-112)` a `planned_day_repository.dart`, `shared_preferences_planned_day_repository.dart`, `agenda_view_model.dart`, `month_calendar.dart` i `agenda_plan_card.dart`.
- **Qui decideix:** equip (frontend / backend / disseny).
- **Resolució:**
### DP-111 · «Com va anar?» compacte/plegable i activitats de llarga durada al final (#367)

- **Estat:** oberta.
- **Obert per:** 2026-12-12 · frontend · Taiga #367.
- **Context:** `lib/features/attendance/presentation/widgets/how_did_it_go_card.dart`, `lib/features/activities/models/activity_start.dart`, `lib/features/agenda/presentation/view_models/agenda_view_model.dart`.
- **Dubte:**
  1. El mockup (fig. 13) no especifica la versió compacta ni el plegat de la targeta «Com va anar?» quan hi ha diverses activitats pendents.
  2. Les exposicions de llarga durada (i les activitats permanents) comencen abans d’acabar i continuen obertes a «Propers plans»: no és invasiu preguntar-ne mentre són vigents? («o mostrar-ho dins de la fitxa / de manera més discreta»).
- **Opcions:** A) mostrar 1 activitat per defecte amb capçalera plegable i comptador, preguntant per totes les iniciades però ordenant les de llarga durada (diversos dies en curs i permanents) al final · B) excloure-les fins que acabin (impedeix valorar les permanents i les exposicions mentre duren) · C) afegir un control d’assistència dins la fitxa.
- **Provisionalment:** A. `HowDidItGoCard` mostra 1 activitat compacta per defecte (`collapsedCount = 1`) amb capçalera plegable i comptador. `activityCanAskAttendance` continua demanant qualsevol activitat iniciada (la targeta és l’únic lloc on respondre assistència/valoració, així que excloure-les les faria impossibles de valorar); `startedPlans` ordena les d’un dia/acabades primer i les de llarga durada (`activityIsLongRunning`) al final. Contrapartida: una exposició en curs només es veu si és l’única pendent o en desplegar «Veure’n N més». Un esdeveniment nocturn (22:00 → 01:00) no compta com de diversos dies. `TODO(DP-111)` a `how_did_it_go_card.dart` i `activity_start.dart`.
- **Qui decideix:** equip frontend / PO.
- **Resolució:** pendent.

### DP-109 · IPA iOS (#289): signatura, distribució i serveis natius

- **Estat:** oberta.
- **Obert per:** 2026-12-09, preparació de la tasca #289 / US #222.
- **Confirmat:** es demana generar una IPA, no publicar a l'App Store. El Mac ja té
  Xcode 27.2, SDK iOS i CocoaPods. Firebase iOS s'ha registrat al projecte existent
  i `main.dart` activa l'accés real. OAuth es deriva del plist local, sense claus
  versionades. Queden validació física (DP-026/085), prova de Maps iOS (DP-020) i push
  només Android (DP-072).
- **Confirmat també:** Personal Team i iPhone de prova de l'usuari, emparejat.
  Certificat/perfil creats amb autorització explícita. Build natiu signat i verificat;
  el perfil autoritza el telèfon i caduca 2026-12-16. Team ID en Signing.xcconfig
  ignorat, no a la configuració compartida.
- **Pendent:** validació funcional i decisió de distribució fora de proves personals. L'equip confirma Google Cloud configurat i aporta la clau iOS el 2026-12-09;
  es desa només a Maps.xcconfig ignorat. El client OAuth coincideix amb Firebase.
  No es modifica facturació ni es fa cap compra. La consulta anterior del servei
  és anterior a la configuració comunicada, no una comprovació actual.
- **Preparat:** comprovació d'eines, archive explícitament sense signar i export
  amb un ExportOptions.plist local. S'ha generat un archive release amb Xcode
  sense firma i una app release signada amb perfil de desenvolupament vàlid.
  Després de rebre la clau Maps s'ha exportat una IPA real amb `method=debugging`,
  verificada (ZIP, firma estricta, bundle, dispositiu al perfil), instal·lada i
  arrencada a l'iPhone. El perfil caduca el 2026-12-16. La generació queda verificada;
  resta validació funcional humana (login, mapa, permisos, foto i Calendar). S'utilitza CocoaPods per compatibilitat
  amb el plugin Maps actual, amb configuració del projecte i lockfile.
- **Mapa (#79):** el responsable confirma que Maps és al projecte
  `natural-client-512213-k8` (aprop-fiveguys), separat de Firebase aprop-919ec.
  Les consultes al projecte Firebase no proven cap error de la clau Maps.
  La branca `feature/fix-mapa-ios` (ba2c64b, 4812468) corregeix el límit mundial
  que el plugin iOS interpretava com una franja al Pacífic, fent servir càmera
  sense límit només a iOS. També difereix la creació fins a primera visibilitat
  i valida les zones demanades al backend. S'incorporen localment els fitxers
  de codi/proves per validar la IPA, sense canviar claus ni serveis.
- **Validació de mapa:** l'usuari confirma que el mapa corregit ja funciona.
  Quedava el toc del marcador: DP-045 reconeix ara també RenderUiKitView;
  regressió reproduïda/corregida, 47 proves mapa i 3 de navegació passen.
  IPA actualitzada instal·lada i arrencada; pendent confirmació física
  de targeta → fitxa, a més de la resta de serveis natius acordats.
- **Identificador:** la branca de #79 també aportava una DP-109; en aquesta
  integració local es recull aquí la seva informació sense crear una DP duplicada.
- **Codi:** `TODO(DP-109)` a `tool/build_ios.sh`, `activities_map.dart` i proves.
  Guia: `docs/ios-build.md`.
- **Qui decideix:** equip/PO i titular del compte Apple.
- **Resolució:** pendent.


### DP-110 · Cobertura Python del tooling iOS a SonarCloud (#289 / PR #131)

- **Estat:** oberta · 2026-12-11 · seguiment de CI de la tasca #289.
- **Context:** GitHub CI passa, però SonarCloud informa 15,7% de cobertura nova:
  `tool/test_build_ios.py` compta com a producció i no s'importa cap informe Python.
  El mapa ja presenta 85,7% de cobertura nova; el llindar és 80%.
- **Decisió provisional:** excloure només `tool/test_*.py` de la mètrica de cobertura,
  igual que les proves Dart existents. Conservar el configurador Python, Dart i Swift
  productius dins l'anàlisi. Afegir proves directes del configurador i mesurar línies
  i branques amb coverage.py 7.10.7, fixat només com a dependència de desenvolupament.
  El job Sonar crea un venv temporal i genera `coverage/python.xml` abans del scan;
  `sonar.python.coverage.reportPaths` importa aquest informe. No es canvien llindars.
- **Verificat:** 24 proves Python correctes, configurador amb 33/34 línies i 11/12
  branques cobertes. Revisió independent sense bloquejants. L'extracció `main(root)`
  permet provar el CLI sense llegir la configuració privada; la seva invocació real
  es conserva i continua coberta per les proves de subprocessos.
- **Codi:** `TODO(DP-110)` a `tool/requirements-test.txt`; configuració a
  `tool/coverage.ini`, `sonar-project.properties` i `.github/workflows/ci.yml`.
- **Qui decideix:** equip en revisar la PR. No hi ha cap paquet nou a Flutter/iOS.
- **Resolució:** pendent importació i Quality Gate del següent push, revisió humana.

### DP-113 · Sincronització automàtica amb Google Calendar des del client (#375)
- **Estat:** oberta
- **Obert per:** 2026-12-15 · agent (Antigravity, Gemini 4 Neon) · Taiga #375
- **Context:** `lib/core/calendar_export/` (`GoogleCalendarExportViewModel`, `GoogleCalendarEventData`, `GoogleCalendarLinkStorage`, `SharedPreferencesGoogleCalendarLinkStorage`), `lib/features/agenda/data/` (`HttpGoogleCalendarExportRepository`, `GoogleSignInCalendarAuthorizer`), `EnrollmentViewModel`, `MainShell`, `AgendaScreen`, `ProfileSettingsScreen`, `SettingsPreferenceTile`, `pubspec.yaml` (`crypto` promogut de transitiu a directe sense canviar versions).
- **Dubte:** el backend actual (`api-aprop@origin/develop`) només exposa l'exportació manual (`POST /users/me/agenda/export-google`) i no persisteix l'estat vinculat ni tokens *offline* de Google Calendar (la branca paral·lela #327 no està fusionada ni desplegada). Cal confirmar si la sincronització automàtica en apuntar-se/desapuntar-se s'ha de fer directament des del client contra Google Calendar API v3 o passar al disseny alternatiu *offline* al servidor de #327.
  - **Solapament i conflicte amb el worktree `-327`:** aquest disseny des del client (#375) es solapa i entra en conflicte amb el disseny alternatiu al servidor del worktree `-327` (que a més feia servir `DP-111`, en conflicte numèric amb la `DP-111` ja fusionada a `develop` per a #367). L'equip ha de triar explícitament una sola arquitectura (#375 client o #327 servidor) abans de fusionar.
- **Opcions:** A) sincronitzar directament des del client contra Google Calendar API v3 reutilitzant l'autoritzador i el mateix ID determinista del backend, sense canvis de backend · B) adoptar el contracte *offline* de backend (#327, `GET/PUT /me/calendar-sync`).
- **Provisionalment:** opció A (`TODO(DP-113)` a `google_calendar_export_view_model.dart`, `shared_preferences_google_calendar_link_storage.dart` i `http_google_calendar_export_repository.dart`).
  - L'estat vinculat (`bool?`) es desa localment per compte a `SharedPreferences` (`google_calendar.auto_sync.<userId>`). La vinculació és sempre explícita des de l'interruptor «Sincronització automàtica» de Configuració (que demana consentiment interactiu i exporta els plans existents); l'exportació manual mai no activa la sincronització automàtica de manera silenciosa.
  - En confirmar una inscripció o baixa a `EnrollmentViewModel` (respectant la finestra de 5 s de «Desfer»; `dispose()` també dispara `onUnenrolled` en confirmar les baixes pendents, tot i que en tancar `MainShell`/sessió `_googleCalendarExport` ja s'ha descartat abans de completar la petició asíncrona per evitar crides fora de sessió), `MainShell` sincronitza l'activitat de manera silenciosa només si es coneix l'UUID del backend (`AppUser.serverId`, mai l'UID de Firebase) sense bloquejar mai la inscripció ni mostrar diàlegs inesperats. Les operacions sobre una mateixa activitat se serialitzen per evitar carreres.
  - Es fa servir el mateix ID determinista que el backend (`"aprop" + sha256("<userId_lowercase>:<activityId>")`, fixat amb vector de prova contra `api-aprop/internal/services/calendar_export_service`): `POST` crea l'esdeveniment (si respon `409 Conflict`, p. ex. reinscripció després d'una baixa, `PUT` amb `status: "confirmed"` el restaura/actualitza) i `DELETE` l'elimina (tractant `404`/`410` com a èxit idempotent). Si el token silenciós caduca o es revoca (després d'un reintent silenciós netejant caché), es marca `needsReauthorization` i Configuració mostra un botó dedicat «Tornar a autoritzar» per reautoritzar sense haver de desactivar l'interruptor.
  - **Limitacions i punts oberts coneguts (documentats a la revisió de #375):**
    - *Esdeveniment cancel·lat (tombstone) vs `409` al backend (punt 4):* després d'un `DELETE` des del client, Google Calendar conserva un esdeveniment cancel·lat amb el mateix ID determinista; si després l'usuari dispara una exportació manual al backend (`CreateEvent`), el backend tracta el `409 Conflict` com a ja exportat (`skipped`) i marca la inscripció sense restaurar l'esdeveniment cancel·lat.
    - *Fus horari de dia (punt 5):* el client calcula `_dateOnly` / `_isCurrentOrFuture` amb el dia local del dispositiu, mentre que el backend (`eventIsCurrentOrFuture`) fa servir `UTC().Date()` comparat amb `Europe/Madrid`; entre les 00:00 i les 02:00 (CEST, o 01:00 CET) hi pot haver una discrepància d'un dia.
    - *Sobreescriptura amb `PUT` i format de `location` (punt 11):* el fallback `PUT` en cas de `409` sobreescriu qualsevol edició manual que la persona hagi fet a l'esdeveniment dins de Google Calendar; a més, el format de `location` construït al client (`directions, municipality`) difereix del del backend (`place, address, municipality`).
    - *Autorització silenciosa a iOS (punt 10):* `authorizationForScopes` a iOS requereix validació en dispositiu físic (vegeu DP-085 / DP-109).
    - *Tractament de `403` i errors silenciosos (punts 8/9):* les respostes `403` de Google Calendar API (p. ex. quota o API deshabilitada) es tracten igual que `401` (`unauthorized`, netejant el token), i els errors de l'autoritzador silenciós que retornen `null`/`false` mostren l'avís de «Tornar a autoritzar» encara que la causa no sigui una revocació real del permís.
    - *Sincronització fora de l'app:* les cancel·lacions o retirades fetes per tercers fora de l'app i els canvis des d'un altre dispositiu no s'actualitzen automàticament fins a una nova exportació o la integració d'un flux *offline* al servidor.
- **Qui decideix:** equip (frontend + backend)
- **Resolució:**

## Resoltes

### DP-058 · Enllaços de la fitxa: obrir-los amb `url_launcher`
- **Estat:** resolta · 2026-11-17 · Claude Code (Opus 5.5) · Taiga #189 (feedback de l’edició d’esdeveniments)
- **Identificador:** es va obrir com a DP-050; renumerada a DP-054 i després a DP-058 en integrar develop (la DP-050 és la fiabilitat visible, #204, i la DP-054 és de #28, idiomes).
- **Context:** `activity_details_screen.dart` (`_ActivityLinkRow`). La fitxa mostra la secció «Enllaços»: l’enllaç per connectar-s’hi, la web de l’activitat (`url`), «Informació d’accés» (`tickets-url`; no es diu «Entrades» per evitar vocabulari transaccional) i els enllaços relacionats (`related-urls` amb els noms d’`url-names`), sense repetir cap adreça.
- **Dubte:** per obrir un enllaç al navegador cal el paquet `url_launcher`, i l’equip no hi ha afegit paquets sense una necessitat concreta.
- **Opcions:** A) afegir `url_launcher` i obrir-los · B) només copiar-los al porta-retalls.
- **Provisionalment (primer):** B, amb `TODO(DP-058)`.
- **Qui decideix:** equip
- **Resolució:** A, per decisió de l’usuari (2026-11-17). S’afegeix `url_launcher` (`lib/core/links/open_external_link.dart`, injectat a `ActivityDetailsScreen` com a `openLink`). Tocar un enllaç l’obre fora de l’app (navegador o app que li correspon); si no es pot, surt «No s’ha pogut obrir l’enllaç.». El botó del costat el continua copiant. A Android s’hi declaren els `<queries>` d’`http`/`https`. Desapareix el botó desactivat «Consultar informació original»: la font continua a la fitxa com a text.

### DP-031 · Enllaços de verificació amb la clau d'API antiga
- **Estat:** resolta 2026-11-09
- **Obert per:** 2026-10-25 · Claude Code (Opus 5.5) amb confirmació de l'usuari · Taiga #73
- **Context:** `VerifyEmailScreen`, `VerifyEmailViewModel`, `AuthRepository.verifyEmailWithLink`, `verificationCodeFromLink`. Relacionada amb DP-004. Els números DP-027, DP-029 i DP-030 són a altres branques sense fusionar.
- **Dubte:** en renovar la clau (DP-004) es va esborrar la «Browser key» original, però Firebase Authentication la continua posant als enllaços dels correus (`client.apiKey` de la configuració, de només lectura: ni la consola ni l'API la deixen canviar). La pàgina de Firebase que obre l'enllaç falla i diu «ha caducat o ja s'ha fet servir»: ningú no pot verificar el correu fent clic a l'enllaç.
- **Opcions:** A) demanar al suport de Firebase que hi associïn la clau nova · B) projecte de Firebase nou · C) recuperar la clau antiga restringida a `aprop-919ec.firebaseapp.com` · D) enganxar l'enllaç a l'app (com ara) · E) pàgina pròpia per als enllaços a Firebase Hosting.
- **Provisionalment:** D, triada per l'usuari (descarta C i E): a «Verifica el teu correu» es pot enganxar l'enllaç del correu; l'app en treu el codi (`oobCode`) i el confirma amb `applyActionCode` i la clau de l'app. Fer clic a l'enllaç continua fallant. `TODO(DP-031)` al repositori i a la pantalla.
- **Opció E en curs (2026-10-27, Claude Code (Opus 5.5) amb confirmació de l'usuari, Taiga #73):** l'usuari descarta pegar l'enllaç perquè queda lleig i prova una pàgina pròpia per als enllaços:
  - si la web s'obre amb `?mode=…&oobCode=…`, `main.dart` en treu l'`EmailAction` i `APropApp` mostra `EmailActionScreen` en lloc de l'inici de sessió;
  - `AuthRepository.confirmEmailVerification` confirma el codi amb `applyActionCode` i la clau de l'app, **sense sessió** (l'enllaç sovint s'obre al navegador del mòbil); si la web ja tenia la sessió del compte, també entra;
  - «Continua a AProp!» passa a l'app normal. Altres tipus d'enllaç (p. ex. `resetPassword`) mostren que no es poden obrir aquí;
  - no es neteja l'adreça: si es recarrega la pàgina, el codi ja s'ha fet servir i surt l'avís de caducat;
  - textos i disseny sense mockup (`TODO(DP-031)`).
  Falta, en aquest ordre: publicar la web amb el canvi a `frontend-aprop.onrender.com`; afegir-hi el domini a *Authorized domains* de Firebase; posar `https://frontend-aprop.onrender.com/` a *Templates → Personalitza l'URL d'acció* (vegeu `docs/firebase-auth.md`); provar-ho amb un compte nou. Quan funcioni, treure l'opció d'enganxar l'enllaç (D) i resoldre aquesta DP amb E.
- **Qui decideix:** equip
- **Resolució:** C, a Google Cloud (2026-11-07, l'usuari). S'ha restaurat la clau antiga, la que Firebase posa als enllaços, i s'ha restringit a llocs web (`aprop-919ec.firebaseapp.com`, `aprop-919ec.web.app`, `frontend-aprop.onrender.com`) i a les API Identity Toolkit i Token Service. Ara la pàgina de Firebase verifica el correu en fer clic a l'enllaç. També s'ha configurat un SMTP propi amb un Gmail de l'equip, però no desbloqueja l'URL d'acció (`EMAIL_TEMPLATE_UPDATE_NOT_ALLOWED`, pla Spark): E no és possible. El 2026-11-09 (Taiga #73) s'esborren l'opció d'enganxar l'enllaç (D) i la pàgina pròpia (E): `EmailActionScreen`, `EmailAction`, `AuthRepository.verifyEmailWithLink`, `confirmEmailVerification`, `verificationCodeFromLink` i `AuthFailure.invalidVerificationLink`. **No esborreu la clau restaurada:** sense ella, els enllaços tornarien a fallar.

### DP-036 · Format UUID de `X-User-ID` i sincronització d'UID de Firebase a Render
- **Estat:** resolta 2026-10-26
- **Obert per:** 2026-10-25 · Antigravity · Taiga #231
- **Identificador:** renumerat de DP-034 a DP-036 en integrar `develop` (PR #22 i #24), que ja feien servir DP-034 i DP-035.
- **Context:** `ApiClient.toCanonicalUuid` (`lib/core/network/api_client.dart`), `HttpEnrollmentRepository`, `main.dart`; `api-aprop` (`normalizeUserID` a `event_service`, `signup_service`, `assistant_service`).
- **Dubte:** en mode tolerant a Render (sense `FIREBASE_CREDENTIALS_FILE`), el middleware d'autenticació llegeix la capçalera `X-User-ID`, però els serveis d'esdeveniments, inscripcions i assistent validen que l'identificador d'usuari tingui format UUID canònic de 36 caràcters (`8-4-4-4-12`), mentre que els UID de Firebase Auth fan 28 caràcters alfanumèrics (i els comptes demo tenen prefix `demo-...`), provocant `HTTP 400: {"error": "invalid user id"}`.
- **Opcions:** A) que el backend resolgui sempre el `firebase_uid` cap a l'UUID intern de `Users` al middleware o accepti `firebase_uid` als serveis · B) transformar de manera determinista qualsevol identificador no UUID a un UUID v4 canònic al client (`ApiClient.toCanonicalUuid`) quan s'envia `X-User-ID`.
- **Provisionalment:** B (`TODO(DP-036)` a `lib/core/network/api_client.dart`), de manera que les peticions a Render amb `X-User-ID` funcionen tant amb UID de Firebase com amb comptes de demostració sense fallar per validació d'UUID.
- **Qui decideix:** backend + frontend
- **Resolució:** A, al backend. `fix/resolve-user-id` (PR #36 d'api-aprop, Tasca #237, Wen) i `feature/esdeveniment-no-ofi` (PR #35, Tasca #236, Arnau) tradueixen l'UID de Firebase del token a l'UUID de `users` (`requester.ID`, `EventService.ResolveUserID` amb `GetByFirebaseUID`) a inscripcions, crear esdeveniments, xatbot i preferències. `X-User-ID` només es llegeix quan el backend funciona sense Firebase. Al frontend (2026-10-26, Taiga #82) ja no s'envia `X-User-ID`: l'usuari surt només del token. `AppUser.serverId` (l'`id` de `POST /auth/sync`) es continua fent servir per a `GET /users/{id}/events` i com a clau de les inscripcions.

### DP-043 · Xatbot: botó `interest-test` i entrada de veu
- **Estat:** resolta 2026-12-12 (`interest-test` integrat amb `InterestTestScreen` de la PR #35; entrada de veu restaurada i resolta a #124 / #369).
- **Context:** `AssistantScreenTarget.fromApi` (`assistant_message.dart`), `_openAssistantTarget` (`main_shell.dart`); contracte `api-aprop/api/openapi.yaml` (`AssistantAction`).
- **Dubte:** el backend pot enviar `screen: interest-test`. A `develop` ja hi ha la pantalla del test d'interessos (PR #35). Entrada de veu: cal triar paquet de dictat.
- **Provisionalment:** `interest-test` obre la pantalla de test d'interessos (`InterestTestScreen`) des de la secció de Perfil (`_openInterestTest`).
- **Qui decideix:** equip frontend i l'usuari (paquet de veu).
- **Resolució:** per #124 i #369 s'adopta `speech_to_text` 7.5.0, amb permisos natius Android/iOS i locale en l'idioma actiu de l'app, després català i finalment el locale del dispositiu. La pantalla permet revisar, cancel·lar i enviar la transcripció marcada `by-voice` (o `false` si s'edita). Causa real de #369: la funcionalitat de veu ja es va fusionar com a PR #88 (squash 9b28c7a, tasca #124) però es va perdre en reescriure's l'historial de develop; develop tenia el botó del micròfon desactivat (`onPressed: null`, tooltip «Entrada per veu disponible properament») i cap dependència `speech_to_text`. Aquesta PR el restaura amb petites millores. A Android es manté `androidNoBluetooth`: evita una petició innecessària de `BLUETOOTH_CONNECT` (el connector només comprova la concessió del micròfon), és inofensiu i no és la causa del bug. Validació en dispositiu físic amb micròfon real pendent de prova manual.

### DP-044 · Assistent: recomanacions amb fila compacta
- **Estat:** oberta 2026-11-07
- **Context:** `assistant_activity_tile.dart`; el mockup 10 (`docs/ai/50-ui-mockups.md`) diu «targeta estàndard».
- **Dubte:** la targeta estàndard (~330 px) deixa veure només una activitat per pantalla al xat.
- **Provisionalment:** fila compacta (miniatura 72 px, títol, municipi · data i la mateixa acció d'apuntar-se). Mateix estat d'inscripcions, mateix detall en tocar. Sense avatar del creador ni «Font». `TODO(DP-044)`: confirmar amb l'equip/mockup.
- **Qui decideix:** equip frontend (UX)

### DP-065 · Llista d’amics (#54): una petició per amic i sense privacitat
- **Estat:** oberta · 2026-11-20 · Claude Code (Opus 5.5) amb confirmació de l’usuari · Taiga #197 (història #54)
- **Context:** `FriendsListScreen`, `FriendsListViewModel`, `HttpFriendsRepository`, `DemoFriendsRepository`, `ProfileHeader` (comptador «Amics»). Backend consultat a `api-aprop@develop` sense modificar-lo: `GET /users/{id}/friends` (i `me`).
- **Decisions de l’usuari:**
  - L’API només retorna els identificadors dels amics. L’app demana el perfil de cada amic (`GET /users/{id}`, de 4 en 4, com els Avisos): 1 + N peticions. Si el backend retornés nom, `username` i foto, només canviaria `HttpFriendsRepository`.
  - El comptador «Amics» obre la llista al perfil propi i també al d’altres persones. Qualsevol la pot veure: el backend no té cap opció de privacitat per als amics.
- **Deduït (sense confirmar):**
  - Un amic que ja no existeix (404) no surt a la llista; qualsevol altre error fa fallar la càrrega, amb reintent.
  - A la pròpia llista no hi surts tu; a la d’una altra persona sí, si en sou amics, i en tocar-te s’obre la pestanya Perfil.
  - Demo: els amics del compte són els exemples marcats com a amics (Laia i Júlia), i Laia i Júlia són amigues entre elles. El comptador de Laia (14) no coincideix amb la llista.
- **Codi:** `TODO(DP-065)` a `http_friends_repository.dart` i `demo_public_profile_repository.dart`.
- **Qui decideix:** backend (dades dels amics a `/users/{id}/friends`) + equip (privacitat de la llista)
- **Resolució:**

### DP-064 · Botó d’amistat al perfil d’una altra persona (#160)
- **Estat:** oberta · 2026-11-20 · Claude Code (Opus 5.5) amb confirmació de l’usuari · Taiga #160 (història #33)
- **Context:** `PublicProfileScreen`, `PublicProfileViewModel`, `HttpPublicProfileRepository.sendFriendRequest`. Backend consultat a `api-aprop@develop` sense modificar-lo: `POST /users/{id}/friend-requests`.
- **Decisions de l’usuari:** botó amb tres estats: «Afegeix com a amic» → (enviant) → «Sol·licitud enviada» (desactivat); «Amics» (desactivat) si ja ho sou. No surt al perfil propi ni amb un bloqueig. Si el servidor diu que ja hi ha una sol·licitud, passa a «Sol·licitud enviada».
- **Dubtes (contracte del backend):**
  - Tots els rebuigs (sol·licitud pendent, ja amics, bloqueig, a un mateix) són un 400; l’app els distingeix pel text de l’error. Si el backend canvia el text, el rebuig es mostra com un error que es pot tornar a provar. Caldria un codi d’estat (p. ex. 409) o un camp `code`.
  - `GET /users/{id}` no diu si hi ha una sol·licitud pendent ni si hi ha un bloqueig. En obrir el perfil surt «Afegeix com a amic» i l’app ho descobreix quan el servidor la rebutja. La pantalla recorda la sol·licitud mentre és oberta.
  - «Ja hi ha una sol·licitud» pot ser una que t’ha enviat l’altra persona; també es mostra «Sol·licitud enviada». Es podria indicar que la responguis a Avisos amb `GET /users/me/friend-requests`.
  - Amb bloqueig no hi ha botó i un text diu que no hi pots enviar una sol·licitud.
- **Deduït:** en Demo, les sol·licituds enviades es recorden durant l’execució; Laia i Júlia ja són amigues.
- **Codi:** `TODO(DP-064)` a `http_public_profile_repository.dart` i `public_profile_view_model.dart`.
- **Qui decideix:** backend (codis d’error i estat de la sol·licitud a `GET /users/{id}`)
- **Resolució:**

### DP-063 · Perfil d’una altra persona (#277): plans fets, privacitat i dades Demo
- **Estat:** oberta · 2026-11-20 · Claude Code (Opus 5.5) amb confirmació de l’usuari · Taiga #277 (història #36, CA3)
- **Context:** `PublicProfileScreen`, `HttpPublicProfileRepository` i `DemoPublicProfileRepository`. Backend consultat a `api-aprop@develop` sense modificar-lo: `GET /users/{id}` (amb `is-friend` i `plans-visible`), `GET /users/{id}/created-events` i `GET /users/{userId}/events`. No hi ha mockup del perfil d’una altra persona.
- **Decisions de l’usuari:** es fa com la fig. 18, sense «Editar perfil» ni engranatge; «Compartir perfil» copia el `username`. S’obre des de «Veure perfil» de la fitxa i des dels avisos d’una persona. La cerca de persones continua desactivada (DP-024) i el botó d’amistat és la #160.
- **Deduït (sense confirmar):**
  - «Plans fets» són les inscripcions de `GET /users/{id}/events` que ja han començat, de més nova a més antiga: l’API no confirma l’assistència (com a DP-053).
  - Els plans només es demanen si el servidor diu `plans-visible: true`; si el camp falta, es tracten com a privats. Si són privats, el text diu «no comparteix els seus plans» quan `is-friend` és cert i «només els poden veure els seus amics» si no.
  - Sense plans visibles, el perfil s’obre a «Creats»; amb plans, a «Plans fets».
  - No es mostren la barra d’XP ni les insígnies d’una altra persona; l’API només dona `level` com a identificador (DP-040).
  - Si l’ID és el de la mateixa persona, «Veure perfil» porta a la pestanya Perfil.
  - Demo: Laia (amiga, plans visibles), Marc (no amic) i Júlia (amiga, plans ocults) són exemples fixos, sense graf d’amistats.
- **Risc del backend:** `GET /users/{userId}/events` no comprova la privacitat; qualsevol que cridi l’API veu els plans d’una altra persona. L’app respecta `plans-visible`, però la protecció ha de ser al servidor.
- **Codi:** `TODO(DP-063)` a `http_public_profile_repository.dart`, `demo_public_profile_repository.dart` i `public_profile_screen.dart`.
- **Qui decideix:** equip (què és un «pla fet») + backend (privacitat de `/users/{id}/events`)
- **Resolució:**

### DP-062 · Xat de l’activitat (#26): sense temps real i disseny sense mockup
- **Estat:** oberta
- **Obert per:** 2026-11-20 · Claude Code (Opus 5.5) a petició de l'usuari · Taiga #26 / #148
- **Identificador:** la DP-060 (#273) i la DP-061 (#274) són a branques sense fusionar; es fa servir DP-062 per no col·lidir-hi.
- **Context:** `lib/features/activity_chat/` (`ActivityChatScreen`, `ActivityChatViewModel`, `HttpActivityChatRepository`), botó «Xat de l’activitat» d’`ActivityDetailsScreen`, `MainShell._openActivityChat`.
- **Dubte:**
  - El backend (`GET`/`POST /events/{id}/messages`, #147) no avisa dels missatges nous: no hi ha websockets ni cap altre mecanisme de temps real.
  - Els missatges no tenen identificador.
  - El mockup (fig. 9) només mostra el botó; no hi ha disseny de la pantalla del xat.
- **Opcions:** A) demanar els missatges nous cada pocs segons mentre el xat és obert (fet) · B) temps real al backend (websockets o SSE), fora de l’abast actual.
- **Provisionalment:** A.
  - Cada 5 s es torna a demanar la pàgina més recent i s’hi afegeixen els missatges nous; quan es tanca el xat, s’atura. Si falla, es torna a provar sense avisar. Mai no hi ha dues peticions de refresc alhora, i mentre l’app és en segon pla no se’n fa cap; en tornar, es refresca de seguida (revisió de la PR #59).
  - Un missatge s’identifica per autor i data d’enviament: el backend no deixa enviar-ne dos al mateix instant (409).
  - Pàgines de 50, de la més recent a la més antiga, amb «Veure missatges anteriors». Les pàgines van per posició: la que es demana es calcula amb els missatges que ja es tenen, perquè els nous no la desplacin. Si n’arriben més de 50 entre dos refrescos (per exemple, després d’un tall llarg), pot quedar un forat a l’historial sense cap avís; ho resoldria una paginació per data al backend (`before=<date-sent>`), que no existeix.
  - Si arriben missatges mentre es llegeix l’historial, la llista es desplaça (els nous entren a baix). Es podria mostrar «Missatges nous ↓» en lloc de moure-la; queda per a la revisió visual.
  - Pantalla completa per sobre de la barra inferior, com el xat de l’Assistent (#261). Missatges propis a la dreta (color principal) i dels altres a l’esquerra amb el nom. Hora al peu: només l’hora si és d’avui, «Ahir · …» o la data si és més antic. No es mostra la foto de perfil.
  - Màxim 1.000 runes (punts de codi), com compta el backend: un emoji compost en pot ocupar més d’una. El camp talla el text sense partir cap caràcter i el comptador només surt a prop del límit. Si el backend rebutja el text (400), es diu que és massa llarg, no que es torni a provar.
  - Sense inscripció, el botó de la fitxa queda desactivat i el backend respon 403, que es mostra com a avís amb «Tornar a la fitxa» en lloc de reintentar.
  - Un missatge sense data vàlida es descarta i no amaga la resta de la pàgina.
  - Sense backend, un xat de demostració en memòria.
  - Textos i disseny sense mockup. `TODO(DP-062)` al ViewModel.
- **Qui decideix:** equip + disseny (temps real: backend)
- **Resolució:**

### DP-053 · Valoració d'activitats (#185): requisit d'assistència i contracte de #184
- **Estat:** oberta 2026-11-17
- **Context:** `features/ratings/`, `_buildRating` a `main_shell.dart`; R8–R10 (`docs/ai/20-model-domini.md`); mockup 13 «Com va anar?».
- **Dubte:** (1) el `develop` del backend ja té `PATCH /events/{id}/enrollment/attendance` (`{"attendance": true|false|null}`), però el frontend encara no modela ni té UI per confirmar l'assistència («Sí, hi vaig anar»); R10 exigeix assistència certa per valorar. (2) #184 (`POST /events/{id}/ratings`, `{score}`) respon `409` (ja valorada), `403` (sense assistència) i `404` (no trobada) a `feature/event-rating` (PR #59), però encara no és desplegat a Render i no hi ha consulta prèvia de la valoració pròpia.
- **Actualització (2026-11-21, #64):** les estrelles només surten si la persona ha contestat «Sí, hi vaig anar» a «Com va anar?» (DP-068); el punt (1) queda resolt al frontend.
- **Actualització (2026-12-15, Issue #377):** sense mockup per a aquest bloc. A la targeta de l'Agenda la valoració passa a ocupar tota l'amplada sota la miniatura, dins d'un requadre daurat suau (`ProfilePalette.goldSoft`, estrelles `gold`/`goldInk`), perquè les 5 estrelles de 48 dp no hi cabien en mòbils de 360 dp (desbordaven ~20 px). Les estrelles només s'encongeixen si l'espai és menor que 5 × 48 dp.
- **Provisionalment (abans de #64):** les estrelles surten a la fitxa i a l'Agenda si l'usuari és inscrit i l'activitat ja ha començat (sense data de fi al model: `startsAt` fa de substitut, de manera que l'usuari pot valorar durant l'esdeveniment; R10 només es compleix al servidor); el servidor farà valdre R8–R10. `main.dart` injecta `HttpRatingRepository` quan `ApiConfig.isConfigured` és cert (mentre #184 no estigui desplegat, valorar mostrarà l'error de desament), i tradueix `409` a `AlreadyRatedException`. En mode Demo, `DemoRatingRepository` (en memòria) és el per defecte. Sense consulta prèvia de la valoració pròpia, l'estat «ja valorada» abans d'enviar només es coneix en Demo durant la sessió o en rebre `409`. `TODO(DP-053)` al codi.
- **Qui decideix:** equip (frontend i backend)

### DP-049 · Fiabilitat de l'organitzador (#203): recàlcul en Demo i contracte HTTP
- **Estat:** oberta 2026-11-17
- **Context:** `ActivityRating` (organitzador destacat), `DemoProfileRepository.organizerRating`; `/fiabilitat` = mitjana de les valoracions dels esdeveniments NoOficial creats per l'usuari (R9/R10, `docs/ai/20-model-domini.md`).
- **Dubte:** (1) en Demo, què passa amb el 4,7 sembrat del compte d'exemple quan arriben valoracions reals; (2) amb HTTP no es coneix cap endpoint de valoració ni si `reliability` es recalcula al servidor en valorar (#184).
- **Provisionalment:** Demo: `organizerRating` = mitjana de les puntuacions de `DemoRatingRepository` dels esdeveniments comunitaris creats per l'usuari; si cap no està valorat, queda el sembrat (4,7 només al compte d'exemple, `null` als altres). Amb la primera valoració real el sembrat se substitueix. Només compta el que es valora en aquesta sessió. HTTP: sense canvis; el perfil es torna a carregar en obrir la pestanya Perfil (`MainShell._selectDestination`) i mostra el `reliability` del servidor. `TODO(DP-049)` al codi. L'organitzador no pot valorar el seu propi esdeveniment (no hi ha cap regla R que ho digui; s'oculta per no inflar la pròpia fiabilitat, comparant `creator.userId` amb l'id de Firebase i el del servidor). Sense `creator.userId` es mostra el bloc genèric. El perfil de Demo depèn de `DemoRatingRepository` concret (cablejat provisional a `auth_gate`); caldria un contracte de lectura.
- **Actualització (2026-12-15, Issue #374):** des de la migració `000024_correct_ratings` del backend (20-nov), `Users.Rating` és la mitjana de `UserRatings`, que només s'omple amb `POST /events/{id}/creator/ratings`; valorar l'activitat ja no compta per a l'organitzador/a. Com que l'equip va decidir que la valoració de l'organitzador/a és la de l'activitat, el frontend envia la mateixa puntuació a totes dues rutes quan l'activitat és comunitària i d'una altra persona (també en modificar-la i eliminar-la). Un reintent completa la de l'organitzador/a si la de l'activitat ja hi era (409), i en modificar una valoració antiga es crea la que faltava. Seria millor que el backend ho fes en una sola crida, com el trigger d'abans de la migració 24. `TODO(DP-049)` a `HttpRatingRepository`.
- **Qui decideix:** equip (frontend i backend)

### DP-050 · Fiabilitat visible (#204): contracte `creator-reliability` i valors deduïts
- **Estat:** oberta 2026-11-18
- **Context:** `ActivityCreator.reliability`, `activityFromJson`, bloc «Publicat per» de la fitxa (mockup 9) i tercer comptador de `ProfileHeader` (mockup 18).
- **Dubte:** (1) `GET /events/{id}` publica `creator-name`/`creator-reliability` a `api-aprop` (`float32` nul·lable a `api/openapi.yaml` del `develop` del backend); (2) què vol dir un `0`; (3) l'etiqueta i el text del bloc.
- **Provisionalment:** `creator-reliability` = nombre finit 0–5 o nul; un valor no vàlid s'ignora (`reliability` nul) en lloc de fer fallar tota l'activitat. Com al perfil, `0` es tracta com a «sense valoracions» (les valoracions són 1–5). Nul → «—» als dos llocs, sense estrella. Text del bloc: «Fiabilitat 4,7 ★»; etiquetes Semantics «Fiabilitat de l'organitzador: …». El tercer comptador del perfil ja existia («Valoració»); només s'hi ha afegit Semantics i el format compartit (`core/formatters/reliability_formatter.dart`). Demo: el 4,7 sembrat de Laia Soler a l'activitat demo coincideix amb el perfil, però no es recalcula amb les valoracions de la sessió (DP-049 queda oberta, no es resol).
- **Qui decideix:** equip (frontend i backend)

### DP-052 · Modificar o eliminar la valoració pròpia (#206): contracte de #205 i estat inicial
- **Estat:** oberta 2026-11-18
- **Context:** `features/ratings/` (`RatingRepository.updateRating`/`deleteRating`, `ActivityRating`), `ApiClient.put`/`putJson`; contracte `api-aprop-205/api/openapi.yaml` (`PUT`/`DELETE /events/{id}/ratings/me`, branca de #205 sense fusionar ni desplegada). Es basa en #185 (DP-053), ja a `develop`.
- **Dubte:** (1) cap endpoint no retorna la valoració pròpia (DP-053): l'app no sap el `score` d'una valoració feta en una sessió anterior. (2) `GET /events/{id}` ja exposa `creator-reliability` (#204, DP-050), però no es torna a llegir en editar o eliminar la valoració.
- **Provisionalment:** (1) «Modifica» i «Elimina» surten sempre que l'activitat consta com a valorada (sessió actual o `409`); si el `score` és desconegut, en editar es mostren les estrelles buides i el valor nou substitueix el del servidor. (2) Després d'editar/eliminar només s'actualitza `RatingViewModel`; quan #204 mostri la fiabilitat a la fitxa/perfil, caldrà tornar-la a llegir (cal verificar si el perfil recarrega la fiabilitat en obrir-lo). `404` → `RatingNotFoundException`: es deixa de mostrar com a valorada. `TODO(DP-052)` a `http_rating_repository.dart`. (3) «Modifica» i «Elimina» també apareixen a les targetes d'Agenda, perquè el bloc de valoració és el mateix que el de la fitxa (decidit: es deixen; el requisit de #61 només esmenta la fitxa).
- **Qui decideix:** equip (frontend i backend)

### DP-054 · Canviar idioma (#28): contracte `language` al backend i sincronització
- **Estat:** resolta 2026-12-15
- **Context:** `ProfileSettingsRepository.updateLanguage`, `HttpProfileSettingsRepository`, `ApiClient.language`, `LocaleController` (`lib/core/l10n/`).
- **Dubte:** (1) el backend afegeix `language` (`ca`/`es`/`en`) a la configuració d'usuari i al `PATCH /users/me`, i el paràmetre opcional `lang` als endpoints d'`events`; el contracte encara no és al `develop` del backend ni desplegat. (2) Si el valor del servidor ha de guanyar sobre el local en entrar des d'un altre dispositiu.
- **Provisionalment:** l'idioma s'aplica a l'instant i es desa localment (`shared_preferences`, clau `ui-language`; per defecte `ca`); alhora s'envia `{"language": "<codi>"}` a `PATCH /users/me` (sense llegir-lo a la resposta). Si l'enviament falla, es manté el nou idioma i es mostra un avís. En Demo no s'envia res. No es llegeix `language` del servidor ni se sincronitza en iniciar sessió: el local és la font de veritat. `ApiClient` afegeix `?lang=<idioma actual>` a totes les peticions `events…` (si el servidor no el coneix, l'ignora). `TODO(DP-054)` a `http_profile_settings_repository.dart`.
- **Qui decideix:** equip (frontend i backend)
- **Resolució:** 2026-12-15 · contracte a `api-aprop` `origin/main`: `language` a la configuració de l'usuari i al `PATCH /users/me`, i `?lang=` als endpoints traduïts. El punt (2) el va decidir l'usuari a DP-079: en iniciar sessió s'aplica l'idioma del perfil i, si no en té, s'hi envia el local. El `TODO(DP-054)` passa a ser un comentari normal.

### DP-055 · Internacionalització (#28): textos que continuen en català
- **Estat:** oberta 2026-11-19
- **Context:** `lib/features/*/data/` (repositoris HTTP i Demo), `models/` (excepcions), ViewModels.
- **Dubte:** els models i els contractes han de ser independents de Flutter (`AGENTS.md`), i els ViewModels no tenen `BuildContext`.
- **Provisionalment:** (1) Els ViewModels, validadors i formatadors fan servir `currentL10n` (`LocaleController.active`, global) i els widgets `context.l10n`. Els missatges d'error que un ViewModel ja ha desat (p. ex. «No hem pogut carregar…») no es tornen a traduir fins al pròxim intent; els widgets sí que es redibuixen. El missatge de benvinguda de l'assistent es resol en cada renderitzat i els xips de suggeriments es tornen a demanar en canviar d'idioma. Els errors d'avatar (`AvatarSelectionException`) són un enum que el ViewModel tradueix. (2) Es queden en català: les dades de demostració (`demo_*_repository`: respostes de l'assistent, activitats, avisos), els missatges `ApiException`/`StateError` dels repositoris HTTP que no es mostren tal qual i els errors `{"error": "…"}` del backend. `updateLanguage` fa un `GET users/me` addicional abans del `PATCH` (acceptat, pendent de simplificar quan el backend ho permeti). (3) Els noms de categories i el contingut dels esdeveniments (títol, descripció) no van als ARB; la traducció d'esdeveniments és del backend (`?lang=`). (4) Mockup fig. 19 només mostrava ca/es: s'afegeix l'anglès per decisió de l'usuari.
- **Qui decideix:** equip

### DP-066 · Acceptació d’amistat i targetes rebudes sense avís automàtic (#164)
- **Estat:** oberta · 2026-11-20 · Taiga #164, història #35 · només frontend.
- **Identificador:** renumerada de DP-065 a DP-066 en integrar `origin/develop@8b4b5dd`, per conservar la DP-065 de la llista d’amics #197.
- **Context:** backend contrastat a `454e22b`. Hi ha consulta de rebudes i resposta amb data exacta; acceptar confirma l’amistat recíproca en transacció. Enviar no crea avís; la bústia només exposa Social genèric i l’historial de sol·licituds resoltes no és consultable.
- **Decisió provisional:** afegir targetes socials des de les sol·licituds rebudes, no des de text lliure. Correlació amb avisos existents per remitent i `request-date` exactes; quan manca l’avís, ID de presentació separat, sense punt de no llegit ni escriptura de lectura fictícia. Cache de confirmacions per compte durant l’execució, sense inventar històric en reiniciar. Comptadors recarregats del perfil, privacitat de plans controlada pel servidor.
- **Data:** el camp `request-date` de PostgreSQL pot ometre zona; es compara com a UTC amb `date-sent`. Les mutacions retenen el `date-sent` autoritatiu amb microsegons i UTC `Z`. Aquesta regla és només per identificar sol·licituds, no canvia l’horari general d’Avisos.
- **Textos:** distintiu inclusiu «Amiga/Amic» (guia i18n); la informació de gènere no forma part del contracte. Mateixos estats/accions amb traduccions ca/es/en.
- **Pendent backend/equip:** generar el primer avís Social amb remitent/data i definir la política de zona horària. Historial resolt i lectura de sol·licituds, si es requereixen després de reiniciar, necessiten contracte. Es conserva el risc d’autorització de lectura d’avisos de DP-039.
- **Codi:** `TODO(DP-066)` a `notification_json_mapper.dart` i `http_notification_repository.dart`. Guia: `docs/friend-requests.md`.
- **Resolució:**

**Actualització #164 de DP-023/DP-039/DP-064 (2026-11-20):** l’abast fora de l’Sprint 1 es manté com a històric. A l’Sprint 2 ja hi ha acceptació/rebuig amb HTTP i estat compartit. Les sol·licituds **rebudes** es consulten i permeten «Acceptar» al perfil; les sortints i els bloquejos continuen sense estat explícit al DTO del perfil (DP-064). No es crea ni es modifica cap endpoint.

### DP-067 · Accions rebudes i feedback de rebuig al perfil (#193)
- **Estat:** oberta · 2026-11-21 · Taiga #193, història #52 · només frontend.
- **Context:** el backend `fb266a7` ja retorna `Rejected` amb `/users/{sender}/friend-requests/{date}/deny`. #164 aporta el repositori compartit i Avisos ja té les dues accions. No hi ha mockup específic de la petició rebuda dins del perfil públic.
- **Deduït de la figura 17 i del flux existent:** afegir «Rebutjar» com a botó secundari al costat d’«Acceptar», amb Compartir a sota. Totes dues accions queden desactivades mentre es confirma la resposta; cap diàleg addicional, igual que a Avisos.
- **Després de confirmar:** mostrar «Sol·licitud rebutjada» i recuperar l’acció normal «Afegeix com a amic». No s’envia una nova petició automàticament; no es bloqueja la persona ni es canvien comptadors o privacitat. Una petició pendent posterior substitueix aquest feedback. Les confirmacions són de sessió com a DP-066, sense historial resolt inventat en reiniciar.
- **Dependència de lliurament:** branca #193 sobre `94793c2` de #164 mentre aquella PR és pendent. Per revisar només #193 es compara amb la pare; abans de fusionar #193 cap a `develop`, #164 ha d’estar integrada.
- **Codi:** `TODO(DP-067)` a `public_profile_screen.dart`. Documentació del flux a `docs/friend-requests.md`.
- **Qui decideix:** equip frontend (presentació i acció posterior al rebuig).
- **Resolució:**

### DP-068 · Confirmar l’assistència (#64): el «No» només es recorda al dispositiu
- **Estat:** resolta 2026-12-05 · obert 2026-11-21 · Claude Code (Opus 5.5) amb confirmació de l’usuari · Taiga #212 (història #64)
- **Context:** `features/attendance/` (`AttendanceViewModel`, `HowDidItGoCard`, `HttpAttendanceRepository`, `RememberedAttendanceRepository`), `AgendaScreen`, `_buildRating` a `main_shell.dart`. Backend consultat a `api-aprop@develop` sense modificar-lo: `PATCH /events/{id}/enrollment/attendance` (`{"attendance": true|false|null}`, 404 sense inscripció, 409 abans de començar) i `GET /events/{id}/enrollment/attendance` (`{has-attended}`).
- **Dubte:** el backend desa true/false/null, però cap resposta de lectura no torna el valor: `GET` només diu `has-attended`. L’app no pot distingir «No hi vaig anar» de «sense contestar», i el CA1 demana preguntar només en el segon cas.
- **Decisió de l’usuari:** l’app recorda al dispositiu (`shared_preferences`, per compte) les activitats contestades «No», i es demana al backend que torni el valor (per exemple, `attendance` a `GET /events/{id}/enrollment`). Quan hi sigui, només canvia `HttpAttendanceRepository` i sobra `RememberedAttendanceRepository`.
- **Limitació:** en un altre dispositiu o després de reinstal·lar, a qui va contestar «No» se li torna a preguntar.
- **Deduït (sense confirmar):**
  - «Com va anar?» surt a dalt de l’Agenda, sigui quin sigui el dia, per als plans que ja han començat i sense resposta (el model no té data de fi).
  - **Actualització (2026-11-21, prova a l’emulador):** el backend desa l’inici a les 00:00 (DP-029), i amb `startsAt` l’app preguntava pel concert del vespre al matí. Ara l’hora d’inici és la de `startsAt` si no és mitjanit; si no, la primera hora de l’«Horari» («20 h», «19.30 h», «19:00 – 21:00»); i, sense cap hora, el pla compta com a començat quan s’ha acabat el dia (`activity_start.dart`). La mateixa regla decideix si surten les estrelles.
  - Amb més de tres plans per contestar, el quadre en mostra tres i «Veure’n N més»: si no, empeny el calendari molt avall.
  - «Més tard» l’amaga fins a la propera vegada que s’obre la pestanya Agenda.
  - Si no es pot llegir l’assistència, no es pregunta (millor no preguntar que preguntar per error).
  - Les estrelles de valoració (fitxa i Agenda) surten només si s’ha contestat «Sí, hi vaig anar» (R10): substitueix el criteri provisional de DP-053.
- **Codi:** `TODO(DP-068)` a `http_attendance_repository.dart` i `main.dart`.
- **Qui decideix:** backend (tornar el valor de l’assistència)
- **Resolució:** 2026-12-05 · Taiga #319. Des del commit `85b3621` del backend (2026-11-21), `GET /events/{id}/enrollment` torna `has-attended` amb el valor desat (true, false o null). `HttpAttendanceRepository` el llegeix d’aquí i desapareixen `RememberedAttendanceRepository` i la memòria del dispositiu: el «No» ja no es torna a preguntar en un altre mòbil. Sense inscripció (`is-enrolled: false`) es tracta com a «sense resposta»; si el camp no hi és, és un error (no «sense resposta»).

### DP-069 · Cancel·lar una activitat (#46): l'estat només es coneix durant la sessió
- **Estat:** resolta 2026-12-05 · obert 2026-11-21 · Claude Code (Opus 5.5) amb confirmació de l’usuari · Taiga #181 (història #46)
- **Context:** botó «Cancel·lar l’activitat» d’`ActivityDetailsScreen`, `MainShell._cancelActivity`, `ActivityRepository.cancelActivity`, `EnrollmentViewModel.isCancelled`, `EnrollmentAction` (distintiu «Cancel·lada»). Backend consultat a `api-aprop@develop` sense modificar-lo: `POST /events/{id}/cancel` (només qui l’ha creada; 409 si ja ha acabat o ja no està activa; 422 si és oficial) marca l’activitat `Cancelled` i crea un avís «Cancelacio» per a cada persona apuntada.
- **Dubte:** cap resposta d’activitats (`GET /events`, `/events/{id}`, mapa, cerca) no porta l’estat, i apuntar-se a una activitat cancel·lada continua funcionant al backend.
- **Decisió de l’usuari:** després de cancel·lar, l’app la marca «Cancel·lada» durant la sessió a la fitxa, l’Agenda, el mapa, Inici i la cerca (on hi ha el botó d’apuntar-se), i no deixa apuntar-s’hi. En tornar a obrir l’app es torna a veure normal. Es demana al backend que torni `state` a l’activitat i que rebutgi les inscripcions a les cancel·lades; aleshores el mapper la marcarà en llegir-la.
- **Deduït (sense confirmar):**
  - El botó és a la fitxa, en vermell, sota el xat, només per a qui la pot editar (creadora i abans que comenci); el diàleg avisa que no es pot desfer i que s’avisarà les persones apuntades.
  - Una activitat cancel·lada ja no es pot editar (el backend respondria 409).
  - Si el servidor diu que ja no està activa (409), es tracta com a cancel·lada.
  - Qui hi estava apuntat la continua tenint a l’Agenda: l’avís de cancel·lació és la #47.
- **Codi:** `TODO(DP-069)` a `enrollment_view_model.dart`.
- **Qui decideix:** backend (`state` a l’activitat i bloqueig d’inscripcions)
- **Resolució:** 2026-12-05 · Taiga #320. El backend ja ho fa des del 2026-11-21 (commits `7731dd3` i `56f6c72`): `GET /events/{id}` i l’Agenda (`/users/{id}/events`) porten `state`; les llistes, el mapa i les recomanacions ja no hi inclouen les no actives; i `POST /events/{id}/signup` respon 400 «event has been canceled». L’app llegeix `state` (`Activity.isCancelled`; «Withdrawn» també compta com a cancel·lada perquè tampoc no admet inscripcions) i, si el servidor rebutja una inscripció per cancel·lada, la marca a totes les pantalles. Ja no cal haver-la cancel·lat en la mateixa sessió.

### DP-070 · Avís d’amistat acceptada sense subtipus al backend (#170)
- **Estat:** resolta 2026-12-15
- **Identificador:** renumerada de DP-069 a DP-070 en integrar `origin/develop@085a03a`, per conservar la DP-069 de cancel·lació d’activitats #181.
- **Context:** backend `fb266a7`: acceptar crea un avís amb tipus Social, `friend-id`, `request-date` i text lliure. El DTO de notificacions no conté un subtipus/estat d’acceptació. `/users/me/friend-requests` només retorna rebudes Pending; no és historial d’acceptacions sortints. L’usuari confirma que no hi ha una altra branca.
- **Presentació:** reutilitzar `AppNotification.friendRequestAccepted`, el missatge i la navegació ja existents; afegir l’accés explícit «Veure perfil» amb nom accessible. Cap Acceptar/Rebutjar. Mateix flux de lectura confirmada, errors i protecció de respostes tardanes de la bústia.
- **Límit:** es completa la interfície amb el model tipat/Demo i proves. La classificació HTTP d’acceptacions queda pendent: un Social genèric continua genèric, encara que el text digui «ha acceptat». Ni el text ni ser amics ara demostren l’esdeveniment concret. No es crea cap historial ni avís fictici.
- **Pendent backend/equip:** acordar un discriminador estructurat d’acceptació i publicar-ne l’esquema, amb destinatari, persona que accepta, data i referència de sol·licitud. Els noms del nou camp/subtipus s’han d’acordar; no es pressuposa un endpoint o camp nou. Després, adaptar `notification_json_mapper.dart`/`HttpNotificationRepository` i afegir una prova del JSON real.
- **Codi:** `TODO(DP-070)` a `http_notification_repository.dart`. Flux i missatge de traspàs a `docs/accepted-friendship-notification.md`. Backend intacte; segueixen obertes DP-039/DP-066.
- **Qui decideix:** equip frontend/backend (contracte de l’avís).
- **Resolució:** 2026-12-15 · el backend afegeix el camp estructurat `action` als avisos (issue #355, DP-092): una amistat acceptada arriba amb `action: friend-accepted` i `HttpNotificationRepository` la mostra com a `friendRequestAccepted`. Un Social sense `action` (avisos antics) continua sent genèric; el `TODO(DP-070)` passa a ser un comentari normal.

### DP-071 · Avís de cancel·lació (#47): filtre i estat de l’activitat
- **Estat:** oberta · 2026-11-21 · Claude Code (Opus 5.5) a petició de l’usuari · Taiga #183 (història #47)
- **Identificador:** la DP-070 és de la #170 (Adam); es fa servir la DP-071 per no col·lidir-hi.
- **Context:** `NotificationType.activityCancelled`, `notificationTypesFromJson`, `notificationMessage`, `NotificationsScreen.onActivitiesCancelled`, `MainShell`. Backend consultat a `api-aprop@develop` sense modificar-lo: en cancel·lar una activitat (#46) es crea un avís de tipus «Cancelacio» (amb l’activitat) per a cada persona apuntada, excepte qui l’ha creada.
- **Deduït (sense confirmar):**
  - El mockup (fig. 17) només té els filtres Tots / Social / Recordatoris / Recomanacions. La cancel·lació va a «Recordatoris» perquè parla dels plans de la persona; el distintiu de la targeta diu «Recordatori» i el text diu «S’ha cancel·lat «…»».
  - Com que l’API no diu si una activitat està cancel·lada (DP-069), l’avís és l’única manera que en té qui s’hi havia apuntat: en carregar els avisos, l’app marca l’activitat «Cancel·lada» a tota l’app i ja no s’hi pot apuntar.
  - Demo: no hi ha cap avís de cancel·lació d’exemple, perquè marcaria com a cancel·lada una activitat del catàleg de demostració.
- **Codi:** `TODO(DP-071)` a `app_notification.dart`; `TODO(DP-069)` a `notifications_screen.dart`.
- **Qui decideix:** equip/PO (filtre i distintiu de les cancel·lacions)

### DP-072 · Notificacions push (#265): paquet i plataformes
- **Estat:** oberta · 2026-11-21 · Claude Code (Opus 5.5) a petició de l’usuari · Taiga #276 (història #265)
- **Identificador:** la DP-070 és de la #170 (Adam) i la DP-071 de la #47 (sense fusionar); es fa servir la DP-072.
- **Context:** `features/push/` (`PushViewModel`, `FirebasePushMessaging`, `HttpPushDeviceRepository`), `MainShell` i `main.dart`. Backend: #275 (Arnau), fusionada a `develop` d’`api-aprop` amb la PR #77 (2026-11-22) i comprovada de nou: `PUT /users/me/devices` (`{"token", "platform": "android|ios|web"}`, 204), `DELETE /users/me/devices/{token}` (204) i, a cada push, títol, text i les dades `notification-id`, `type`, `event-id` i `friend-id`.
- **Decisions de l’usuari:** es va fer contra el contracte de la PR d’Arnau abans que es fusionés; el contracte final és el mateix. La història no té criteris a Taiga: els proposa l’agent (vegeu `docs/push-notifications.md`) i l’usuari els hi posarà.
- **Paquet nou:** `firebase_messaging` (de la mateixa família que `firebase_core` i `firebase_auth`). Fa servir l’API nova (`register()` i `onRegistered`, que dona el Firebase Installation ID); el backend accepta tant aquests ID com els tokens antics.
- **Deduït (sense confirmar):**
  - Només Android, on Firebase ja està configurat per al login. iOS no té configuració de Firebase (DP-026) i la web només serveix per desenvolupar (caldria un *service worker* i una clau VAPID).
  - El permís de notificacions es demana en entrar a l’app; si es denega, l’app funciona igual i els avisos continuen a Avisos.
  - Amb l’app tancada o en segon pla, el sistema mostra el push; en tocar-lo s’obre Avisos i, si parla d’una activitat, la seva fitxa. Amb l’app oberta, el sistema no el mostra: surt un avís a baix amb «Veure» i Avisos es torna a carregar.
  - En tancar la sessió (abans de perdre el token), el mòbil es dona de baixa perquè la propera persona no rebi els pushes del compte anterior. L’espera màxima és de 5 s (Render pot estar adormit): passat el temps, la sessió es tanca igualment i la petició continua. Si no arriba mai, el backend passa el mòbil al compte següent que hi entri.
  - Els pushes van al canal `avisos`, d’importància alta, i surten també a dalt de la pantalla (demanat per l’usuari, 2026-11-25). Deduït: un sol canal per a tots els tipus, amb el nom de la pestanya («Avisos» / «Alerts») segons l’idioma del mòbil.
  - No hi ha un interruptor general de push a Configuració (el backend té `push-enabled`). Els tipus d’avís que es reben es trien amb la #132 (DP-084).
- **Comprovat (2026-11-24):** a l’emulador d’Android amb el backend local i FCM real: registre, push amb l’app oberta, en segon pla i tancada, i obertura de la fitxa en tocar-lo. `register()` necessita `firebase_messaging_installation_id_enabled` a l’`AndroidManifest.xml`; sense això falla i el mòbil no es registra.
- **Pendent:** prova amb el backend desplegat i en un mòbil real; tancar la sessió i tornar a entrar sense tancar l’app. Si Android agrupa diversos avisos i es toca el grup, l’app s’obre a Inici: el sistema no diu quin avís era.
- **Codi:** `TODO(DP-072)` a `firebase_push_messaging.dart` i `main.dart`.
- **Qui decideix:** equip (paquet, plataformes)

### DP-074 · Mapa: zoom a la persona en obrir-lo i límit d’allunyament
- **Estat:** oberta · 2026-11-21 · Claude Code (Opus 5.5) a petició de l’usuari · Taiga pendent (millora de la geolocalització, #266)
- **Identificador:** la DP-070 és de la #170, la DP-071 de la #47, la DP-072 de la #265 (sense fusionar) i la DP-073 es va proposar a la #30 (PR #67); es fa servir la DP-074.
- **Context:** `ActivitiesMap` (`_locateOnOpen`, `minimumZoomFor`, `boundsAround`).
- **Decisions de l’usuari:**
  - En obrir la pestanya Mapa per primer cop es demana el permís d’ubicació (si cal) i, si es dona, el mapa mostra uns 5 km al voltant de la persona. Si no, es queda a Catalunya com abans, sense cap avís (el botó «La meva ubicació» explica el motiu).
  - Es pot allunyar fins a veure el món sencer, però no més: abans, a la web, el món es repetia de costat i quedaven franges grises.
- **Deduït (sense confirmar):**
  - El zoom mínim depèn de la mida del mapa: el món (256 px a zoom 0) ha d’omplir l’amplada i l’alçada. En un mòbil vertical és ≈ 1,7; en una finestra ampla, ≈ 2,9.
  - El permís es demana en veure la pestanya i no en obrir l’app, perquè `MainShell` construeix totes les pestanyes alhora.
  - No es limita l’apropament (el màxim és el de Google).
  - **Actualització (2026-11-21, prova a l’emulador):** si el GPS tarda més que l’espera del primer intent, el mapa no feia el zoom. Ara, si la ubicació arriba durant els 30 s següents, s’hi apropa igualment; si mentrestant la persona prem «La meva ubicació», mana el botó.
- **Codi:** `TODO(DP-074)` a `activities_map.dart`.
- **Qui decideix:** equip/PO (radi inicial i moment de demanar el permís)
- **Resolució:**

### DP-076 · Ubicació de l’acció d’eliminar amistat (#195)
- **Estat:** oberta · 2026-11-21 · Taiga #195, història #53 · només frontend.
- **Context:** la tasca diu `FriendsListScreen` i `ProfileScreen`; `ProfileScreen` és el perfil propi i no representa una relació amb una altra persona. Els mockups no concreten el diàleg ni la ubicació d’eliminar.
- **Deduït:** acció visible a cada fila de la llista pròpia i al menú superior de `PublicProfileScreen` quan consta amistat. El perfil propi dona accés a la seva llista amb el comptador Amics; no hi ha autoeliminació ni gestió de relacions alienes. Mateix diàleg per a totes dues entrades, amb nom, Cancel·lar i Eliminar amistat; tornar/cancel·lar no escriu res.
- **Comportament:** només una confirmació correcta de `POST /users/{id}/unfriend` retira la relació i provoca la recàrrega de comptadors. No es bloqueja la persona, no s’esborren activitats ni es tanquen perfils. Un error conserva l’amistat i permet reintentar. El frontend no interpreta el text dels errors 400 ni promet la possibilitat de tornar a enviar una petició (això depèn del contracte de sol·licituds del servidor).
- **Demo:** conserva els recomptes i persones sembrats dels mockups, amb acceptacions/eliminacions confirmades per compte durant l’execució. No s’inventa un graf complet per justificar els recomptes d’exemple. HTTP recarrega els recomptes reals i el servidor determina la privacitat dels plans; una eliminació confirmada amaga qualsevol còpia local anterior.
- **#318 (2026-12-05, comentari del professor):** al perfil de l’altra persona, el botó «Amiga/Amic ⌄» també obre un panell amb «Eliminar amistat», que porta a la mateixa confirmació. El menú ⋮ es manté (també hi ha Bloquejar).
- **Codi:** `TODO(DP-076)` a `public_profile_screen.dart`. Guia `docs/remove-friend.md`.
- **Qui decideix:** equip frontend/PO (presentació i interpretació del nom de pantalla de la tasca).
- **Resolució:**

### DP-077 · Bloqueig personal: confirmació, abast i dependència (#179)
- **Estat:** oberta · 2026-11-21 · Taiga #179, història #45 · només frontend.
- **Context:** backend `4f98835`: `GET /users/me/blocked`, `POST /users/{id}/block` (201 amb persona/data) i `DELETE /users/{id}/block` (204). Bloquejar elimina l’amistat i rebutja peticions Pending/Accepted en transacció; desbloquejar no recupera l’amistat. La cerca del servidor exclou bloquejos, però el backend no oculta activitats, xats ni avisos per aquest motiu (DP-042 backend).
- **Deduït:** al menú del perfil aliè hi ha Bloquejar o Desbloquejar segons els bloquejos propis coneguts. Confirmació amb nom i efecte exacte, sense prometre amagar contingut. Configuració → Usuaris bloquejats mostra recompte carregat, llista, buit, càrrega, error/reintent i acció de desbloqueig amb confirmació. La navegació al perfil conserva Configuració i la llista.
- **Estat compartit:** contracte `UserBlockingRepository` implementat per la mateixa font d’amistat, amb snapshots per compte. Una llista desconeguda no es presenta com a zero; 409/404 només es reconcilien consultant la llista pròpia autenticada. Les peticions antigues queden resoltes i no es recupera l’amistat en desbloquejar.
- **Límits:** només es poden gestionar els bloquejos fets pel compte actual; no es dedueix que l’altra persona t’hagi bloquejat. No es creen controls de moderació ni un filtre general de contingut. Demo conserva els canvis en memòria durant l’execució.
- **Dependència:** branca #179 sobre `fd95352` de #195, encara pendent de merge en començar. Per revisar només #179: comparar amb `feature/remove-friend-195`. Abans de fusionar #179 cap a develop, #195 ha d’estar integrada.
- **Actualització (2026-11-21):** #195 integrada a develop amb PR #75 (`a5ed55f`); dependència de branca satisfeta. El merge local amb `ee9e34f` conserva #179 i els ajustos de PR #76.
- **Codi:** `TODO(DP-077)` a `public_profile_screen.dart` i `blocked_users_screen.dart`. Guia `docs/user-blocking.md`.
- **Qui decideix:** equip/PO (presentació i abast del bloqueig).
- **Resolució:**

### DP-078 · Compartició de plans: confirmació, reintent i autorització (#199)
- **Estat:** oberta · 2026-11-21 · Taiga #199, història #55 · només frontend. DP-077 correspon a #179, integrada a develop amb PR #77.
- **Context:** fig. 19 i `api-aprop@4f98835`: `GET /users/me` i `PATCH /users/me` amb `show-plans`; el perfil propi té `plans-visible=true` fins i tot quan no comparteix. En un perfil aliè el servei calcula `plans-visible = amistat && show-plans`.
- **Deduït:** es conserven els noms reals `ProfileSettingsScreen`/`ProfileSettingsViewModel`; no es creen duplicats anomenats `SettingsScreen`. Estat textual de compartició sota el switch, progrés i error amb reintent al mateix control. El switch manté el valor anterior fins que el repositori confirma el canvi; no hi ha un botó Desar separat.
- **Identitat i dades:** la resposta ha de conservar el UUID real capturat i confirmar el booleà demanat; JSON invàlid o una resposta que ignora el canvi són errors. La lectura usa `show-plans`, mai `plans-visible` del perfil propi. No se sobreescriu un valor inicial real del servidor (la migració 000007 té default true) amb el default false del model Demo.
- **Concurrència (Issue #376, 2026-12-15):** la sincronització d’idioma ja no bloqueja els controls de Configuració. Les escriptures d’idioma, privacitat, avisos i antelació es serialitzen a la instància compartida de `HttpProfileSettingsRepository`, amb sessió capturada abans d’esperar i confirmació d’avisos dins del torn. Cap reintent duplicat ni resposta d’un compte anterior modifica la pantalla actual. La cua no coordina altres clients o escriptors, ni resol el PATCH tardà d’inici de sessió de DP-079.
- **Abast:** compartir només afecta els plans personals per a amistats; no es retiren activitats publicades, inscripcions de l’Agenda ni avisos. Demo conserva preferències per compte en memòria i perfils públics sembrats; no prova privacitat entre comptes reals.
- **Pendent backend (mateixa carència que DP-011):** `SignUpHandler.ListUserEvents` / `SignUpService.ListUserEvents` encara no comproven el sol·licitant, l’amistat ni `show-plans` a `GET /users/{userId}/events`. Cal autoritzar el propietari o una amistat amb compartició activada, i rebutjar la resta, també quan es crida l’endpoint directament. Ocultar la llista al client no substitueix aquest control. No s’ha modificat el backend.
- **Codi:** `TODO(DP-078)` a `profile_settings_screen.dart`; guia `docs/plan-visibility.md` amb missatge per al backend i prova manual de dos comptes.
- **Qui decideix:** frontend/PO per a la presentació; backend per a l’autorització i proves reals.

### DP-079 · Selector d’idioma en el primer arrencament i sincronització en iniciar sessió
- **Estat:** oberta · 2026-11-21 · agent (Antigravity, Gemini 4 Neon) · branca `fix/app-improvements-lang`
- **Context:** `LanguageSelectionScreen`, `LocaleController.needsInitialSelection` / `previewLocale`, `APropApp`, `AuthGate` (`_LanguageSyncGate`), `HttpProfileSettingsRepository`, `HttpUserSyncRepository.updateLanguage`, `FirebaseAuthRepository`, `ApiClient._translatedPaths` (`preferences/test`). Relacionada amb DP-054.
- **Decisions de l’usuari:**
  - En el primer arrencament (sense preferència desada a `shared_preferences`, abans del login/registre) es mostra una pantalla per triar idioma (`ca`/`es`/`en`), s’aplica a l’instant a tota l’app i no es torna a mostrar mai més un cop confirmada; el selector de Configuració continua funcionant i sincronitzat.
  - En iniciar sessió, si el perfil del backend té un idioma definit s’aplica localment; si no en té, s’hi envia l’idioma local.
  - El test d’interessos (`GET /preferences/test`) rep l’idioma actiu (`?lang=`) per mostrar títol i descripció traduïts.
- **Dubte / deduït (sense confirmar):**
  - **Disseny sense mockup:** `LanguageSelectionScreen` reutilitza el disseny i el logotip de `LoginScreen` amb targetes seleccionables (Català / Castellano / English), previsualització en directe en tocar una opció (`previewLocale`) i botó «Continua» que confirma i desa la tria (`setLocale`). Alternativa: confirmar directament en tocar una opció sense botó «Continua».
  - **Comptes nous vs existents amb `Settings.Language NOT NULL DEFAULT 'ca'`:** al backend (#28, migració 000022), `Settings.Language` és `NOT NULL DEFAULT 'ca'`. Per evitar que un compte acabat de crear (on l’usuari acaba de triar `en` o `es` al selector inicial) es reverteixi a `ca` en sincronitzar després del login, `FirebaseAuthRepository` envia `PATCH /users/me {"language": ...}` immediatament quan `POST /auth/sync` crea el compte (`201 Created`). Per a comptes previs existents on `GET /users/me` retorna `ca` (per defecte de BD), la sincronització post-login interpreta `ca` com l’idioma del perfil i l’aplica; si `language` és absent o nul al perfil, hi envia l’idioma local.
  - **Timeout de sincronització:** `_LanguageSyncGate` espera com a màxim 3 s abans d’entrar al test d’interessos / `MainShell` i no bloqueja mai l’accés si hi ha error de xarxa. La tria no confirmada es conserva localment per compte i es reintenta en entrar. Un timeout no cancel·la la petició HTTP: un `PATCH` tardà pot competir amb un canvi posterior des de Configuració (`TODO(DP-079)`); l’ordenació al servidor continua pendent. La tria pendent no es transfereix a altres dispositius.
- **Opcions:** A) mantenir previsualització + «Continua» i `Settings.Language` reutilitzat tal com està · B) confirmar en un sol toc sense «Continua» i/o fer `Settings.Language` nul·lable al backend (requereix migració i regenerar `sqlc`).
- **Provisionalment:** A (`TODO(DP-079)` a `language_selection_screen.dart` i `firebase_auth_repository.dart`).
- **Qui decideix:** equip (disseny + backend/frontend)
### DP-080 · Test d’interessos: onboarding només al registre, targeta i progrés parcial («Més tard»)
- **Estat:** oberta
- **Obert per:** 2026-11-21 · Antigravity (Gemini 4 Neon) · branca `fix/app-improvements-interest`
- **Context:** `auth_gate.dart` (`_InterestTestOnboardingGate`), `main_shell.dart`, `main.dart`, `content_image.dart`, `features/interest_test/` (`InterestTestStatus`, `InterestTestOnboardingMemory`, `SharedPreferencesInterestTestOnboardingMemory`, `HttpInterestTestRepository`, `DemoInterestTestRepository`, `InterestTestViewModel`, `InterestTestScreen`), `lib/l10n/app_{ca,es,en}.arb`. Relacionada amb `api-aprop` DP-045.
- **Dubte / supòsits:**
  1. **Onboarding només després del primer registre:** es consulta `GET /preferences/test/status` (`prompted`, `completed`, `in-progress`, `answered-count`, compatible amb respostes antigues sense aquests camps). Quan s’obre l’onboarding per a un compte nou (`shouldPromptOnboarding`), es marca de seguida com a `prompted` tant al servidor (`POST /preferences/test/prompted`) com localment per UID (`SharedPreferencesInterestTestOnboardingMemory`), de manera que ometre’l o tancar l’app sense acabar-lo no el torna a obrir en inicis de sessió posteriors; només es reobre des de Configuració › Compte (o des de l’Assistent).
  2. **Imatge i descripció de la targeta:** l’API de Gencat només exposa un camp `imatges` sense versió d’alta resolució. La imatge passa a una franja 16:9 limitada (`96..196 px` i ≤ 38 % de l’alçada de la targeta) amb `BoxFit.cover`, `FilterQuality.high` i `ResizeImage(..., allowUpscaling: false)` (evita escalar cap amunt ni pixelar portades petites). La descripció guanya espai i es trunca a 5 línies amb botó «Llegir més» / «Llegir menys» (ca/es/en, 48 px) només quan supera les 5 línies.
  3. **«Més tard», desat parcial i represa:** el botó «Ara no» passa a dir-se «Més tard» (`Más tarde` / `Later`) i també es mostra en obrir el test des de Configuració o l’Assistent (la fletxa enrere també desa les respostes pendents). En prémer-lo amb respostes noves s’envia `POST /preferences/test` amb `partial: true`; si falla el desat, es mostra un avís amb «Sortir sense desar» per no bloquejar la sortida. En reobrir el test, es reprenen les preguntes pendents (`answeredCount + 1` de `totalCount`) sense repetir les ja contestades; completar una repetició continua substituint el test anterior (R1).
- **Opcions:** A) mantenir estat `prompted` al servidor + fallback local per UID i desat parcial amb represa · B) guardar el progrés parcial només al dispositiu.
- **Provisionalment:** A (`TODO(DP-080)` a `auth_gate.dart`, `http_interest_test_repository.dart`, `shared_preferences_interest_test_onboarding_memory.dart` i `interest_test_screen.dart`).
- **Qui decideix:** equip (frontend + backend)
### DP-081 · Agenda: llista completa de propers plans, secció «Passats» plegable i modal de dia
- **Estat:** oberta · 2026-11-21 · implementació de millora del calendari · només frontend.
- **Context:** `AgendaScreen`, `AgendaViewModel`, `AgendaDaySheet`, `agenda_date_formatter.dart`, `docs/ai/50-ui-mockups.md` (fig. 11).
- **Dubte:** el mockup (fig. 11) mostrava sota el calendari només els plans del dia seleccionat, de manera que si l’usuari oblidava la data d’un pla no el trobava. L’usuari ha aprovat mostrar a sota del calendari tots els plans propers ordenats per data i obrir un panell inferior (modal) en tocar un dia del calendari. Falta validar amb l’equip els detalls no especificats al mockup:
  - el criteri de separació entre «Propers plans» i «Plans passats»;
  - l’ordre dels plans passats i si la secció ha de començar plegada;
  - les accions dins la targeta del modal de dia (sense «Desapunta’m» en línia perquè el SnackBar «Desfer» quedaria darrere la barrera modal);
  - els textos nous (ca/es/en) de capçaleres, estats buits i tancament del modal.
- **Opcions:** A) incloure el dia d’avui sencer a «Propers plans», mostrar els dies estrictament anteriors a «Plans passats (N)» plegats per defecte (més recent primer) i deixar «Desapunta’m» a la llista principal i a la fitxa · B) ometre els plans passats o separar per hora exacta d’inici.
- **Provisionalment:** opció A. El dia d’avui es manté a «Propers plans» (compatible amb esdeveniments del backend a 00:00 de DP-029 i amb les valoracions del mateix dia); els dies anteriors surten a «Plans passats (N)» plegats per defecte i ordenats del més recent al més antic. En tocar un dia al calendari s’obre `AgendaDaySheet` amb només els plans d’aquell dia (targeta `AgendaPlanCard` amb distintiu «Apuntat» i valoració si escau; tocar-ne un tanca el modal i obre la fitxa). Sense canvis al backend (`GET /users/{userId}/events` sense `from`/`to` ja retorna totes les inscripcions). `TODO(DP-081)` a `agenda_view_model.dart`, `agenda_screen.dart` i `agenda_day_sheet.dart`.
- **Qui decideix:** equip frontend / disseny (validació de detalls del redisseny aprovat).
- **Resolució:**

### DP-082 · Activitats passades: ocultar-les d'Inici i del mapa i bloquejar «M'hi apunto»

- **Context:** l'API encara llista esdeveniments d'un sol dia amb data passada quan no tenen data de fi (p. ex. «Activitat rural», 19 de novembre).
- **Decisió provisional:** `activityHasEnded` (dia de fi, o d'inici si no n'hi ha; les permanents sense fi no acaben, i una fi explícita preval sobre el flag permanent, Issue #380) filtra les llistes HTTP d'Inici, mapa i cerca de descobriment, i la fitxa mostra «Aquesta activitat ja ha passat» en lloc del botó. Les fitxes obertes per ID (agenda) no es filtren. Un esdeveniment sense data de fi però de diversos dies es consideraria passat el dia d'inici (`TODO(DP-082)`).
- **Opcions:** A) filtre al frontend (actual) · B) filtrar al backend (`events.sql`: `enddate is null and startdate < now()`), que requereix tocar sqlc.
- **Provisionalment:** A.

### DP-083 · Diccionari localitzat de categories (ca/es/en) i priorització per filtre
- **Estat:** oberta · 2026-11-21 · Antigravity (Gemini 4 Neon) · branca `fix/app-improvements` (incidència A4)
- **Context:** `lib/features/activities/models/activity_category_labels.dart`, `activity_json_mapper.dart`, `activity_filters.dart`, `http_activity_repository.dart`, `activity_badges.dart`, `activity_card.dart`, `activities_map.dart`, `activities_screen.dart`, `activity_details_screen.dart`, `activity_categories_filter_sheet.dart`, `create_activity_screen.dart`, `interest_test_screen.dart`.
- **Dubte / supòsits:**
  1. **Diccionari estàtic al frontend (`ca`/`es`/`en`):** `GET /categories` retorna només etiquetes brutes de Gencat (`agenda:categories/*`, `agenda:ambits/*`, p. ex. `agenda:ambits/zz-altres-ambits`, `agenda:ambits/za-any-europeu-patrimoni`, `agenda:categories/any-gaudi`, `agenda:ambits/espectacles`) sense traduccions ni accents. S’ha creat un diccionari per idioma (`ca`/`es`/`en`) amb totes les 34 claus reals del conjunt de dades de l’Agenda Cultural de la Generalitat (24 `tags_categor_es` + 10 `tags_mbits`) més `cultura-popular` (Demo) i el valor de reserva `activitat`. Les claus desconegudes s’embelleixen automàticament (s’eliminen prefixos de namespace i claus d’ordenació `z[a-z]-`/`zz ` i s’aplica Title Case respectant connectors).
  2. **Matching canònic entre idiomes:** les comparacions de filtres (`ActivityFilters`, `HttpActivityRepository.getActivitiesPage`, `ActivityCategoriesFilterSheet`, `CreateActivityViewModel`) i els colors/icones de categories es fan per clau canònica independent d’idioma, de manera que canviar d’idioma no trenca filtres actius ni perd colors.
  3. **Targetes amb filtre actiu:** quan hi ha un filtre de categories actiu, `ActivityCard` i la targeta del mapa (`ActivitiesMap`) mostren primer la categoria de l’activitat que coincideix amb el filtre i mantenen el comptador `+N` per a la resta; sense filtre mantenen l’ordre original.
  4. **Categories a la fitxa (`ActivityDetailsScreen`):** arran de la revisió de la PR #80, la fitxa mostra totes les categories. Les targetes mantenen el resum compacte amb `+N`.
- **Opcions:** A) mantenir el diccionari estàtic al frontend · B) servir noms localitzats des de `GET /categories` al backend.
- **Provisionalment:** A (`TODO(DP-083)` a `activity_category_labels.dart`); la fitxa mostra totes les categories.
- **Qui decideix:** equip (frontend + backend + disseny)
- **Resolució:**

### DP-084 · Configurar avisos: tipus reals i persistència bloquejada (#132)
- **Estat:** resolta 2026-12-15
- **Decisió de l’usuari:** es trien els quatre tipus reals del backend: Social, Recordatori, Recomanacio i Cancelacio. No s’inventa una separació entre activitats dels amics i sol·licituds d’amistat.
- **Contracte contrastat:** `api-aprop@4f98835`: GET `/users/me/settings` retorna `id`, `show-plans`, `notification-before`, `allowed-notif-types` i `language`; GET `/notificationtypes` retorna IDs generats i noms; PATCH `/users/me` accepta `allowed-notif-types` però retorna `UserProfile`, sense aquella llista.
- **Frontend:** snapshots separats de privacitat i preferències d’avisos; càrregues/errors independents, estat confirmat, progrés i reintent. Un canvi llegeix de nou el conjunt, conserva altres IDs (també els desconeguts), envia només `allowed-notif-types` i confirma la lectura posterior amb el mateix bearer/registre de Settings. No hi ha filtratge retroactiu ni esborrat de la bústia, permisos push o notificacions de dispositiu simulades.
- **Bloqueig real al backend:** `internal/repositories/postgres/user_repository.go`, `UpdateSettings`, fa `return nil` dins de `if settings.Language != ""` abans d’actualitzar `AllowedNotifications`. En aquest camí el PATCH pot retornar 200 sense persistir les preferències. El frontend detecta la discrepància i conserva l’estat anterior amb error/reintent; no s’ha aplicat cap workaround ni canvi al backend.
- **Petició al backend:** executar l’actualització de camps i de `AllowedNotifications` al camí comú, amb el mateix `qtx` i un `Commit`, sense el retorn anticipat. Provar amb `language="ca"`, conjunt buit, alternar un tipus i conservar la resta. Els productors SQL i `NotificationRepository.Create` ja consulten els tipus permesos; falta verificar el recorregut real després d’aquest canvi.
- **Demo:** preferències en memòria i separades per compte; no simula generació ni lliurament. Els valors d’exemple no substitueixen una resposta del servidor.
- **Deduït:** la càrrega fallida no dibuixa quatre switches apagats; la secció conserva valors confirmats en refrescar, amb error/reintent propi. Tipus absents al catàleg es mostren no disponibles. Un catàleg buit/invàlid és error.
- **Codi:** `TODO(DP-084)` a `profile_settings_screen.dart` i `http_profile_settings_repository.dart`. Guia `docs/notification-settings.md`.
- **Qui decideix:** presentació resolta per l’usuari; backend/equip per a persistència i prova real.
- **Resolució:** 2026-12-15 · persistència resolta al backend: a `origin/main`, `UserRepository.UpdateSettings` desa la configuració, `push-enabled` i `AllowedNotifications` en una sola transacció, sense el retorn anticipat quan hi ha `language`. L'app conserva la lectura posterior per confirmar el canvi. La presentació (quatre tipus reals) la va decidir l'usuari. Els dos `TODO(DP-084)` passen a ser comentaris normals.

### DP-085 · Exportació a Google Calendar (#201): configuració OAuth nativa (Android/iOS/Web) i detall de presentació
- **Estat:** oberta · 2026-12-02 · implementació #201 (història #57) · només frontend.
- **Context:** `GoogleSignInCalendarAuthorizer`, `HttpGoogleCalendarExportRepository`, `GoogleCalendarExportViewModel` (a `core/calendar_export/`, amb el model i el contracte, una sola instància creada a `MainShell` i compartida per Agenda i Configuració), `AgendaScreen`, `ProfileSettingsScreen`, `ProfileSettingsViewModel`, `main.dart`. Contracte backend consumit: `POST /users/me/agenda/export-google` amb `{"access-token": "<token>"}` → `200 {"exported": int, "skipped": int, "failed": int}` (`failed` absent es tracta com a 0; si `failed` > 0, SnackBar d’avís no bloquejant amb els recomptes). 401 amb missatge `"google token rejected"` (o qualsevol 401 que no sigui de sessió Firebase) esborra el token de Google en memòria i demana tornar a donar permís. Els 401 de Firebase (`missing bearer token`, `invalid token`, `token revoked`, `user not found`, `user disabled`) no esborren el token de Calendar. 502 només quan no s’ha exportat res.
- **Dubte:**
  1. **Configuració OAuth nativa per plataforma (no s’han inventat secrets ni client IDs):**
     - **Android:** cal activar la *Google Calendar API* al projecte de Google Cloud (`aprop-919ec`), afegir el scope `https://www.googleapis.com/auth/calendar.events` a la pantalla de consentiment OAuth (amb usuaris de prova si continua en mode *Testing*) i assegurar que l’SHA-1 del keystore coincideix amb el client OAuth d’`android/app/google-services.json`.
     - **iOS:** actualització #289 (2026-12-09): `GoogleService-Info.plist` local generat amb FlutterFire, `GIDClientID` i esquema URL invertit (`CFBundleURLTypes`) derivats a través de `Firebase.xcconfig` ignorat. Resta validar consentiment/scopes i retorn OAuth en dispositiu; la preparació no es presenta com una prova real superada.
     - **Web:** no hi ha `<meta name="google-signin-client_id">` a `web/index.html`. S’admet `--dart-define=GOOGLE_WEB_CLIENT_ID=...` per a `google_sign_in_web`; sense aquest paràmetre, es fa servir el fallback de `FirebaseAuth.currentUser.reauthenticateWithPopup(GoogleAuthProvider()..addScope(...))`, que només aplica a comptes vinculats amb Google. Els codis `user-mismatch` i `no-such-provider` d’aquest popup es tracten com a `unavailable` (compte no vinculat a Google o usuari diferent), no com a error d’autorització recuperable. `ensureGoogleSignInInitialized` recorda el primer `clientId` i afirma que les crides següents fan servir el mateix.
  2. **Ubicació a l’Agenda i estat a Configuració:** al mockup (fig. 11) no hi ha el botó d’exportació a l’Agenda; s’ha situat un botó `OutlinedButton` («Exportar a Google Calendar») sota `MonthCalendar`. A Configuració (fig. 19), com que l’exportació és una acció puntual amb token OAuth de curta durada sense estat persistent al servidor, el `ListTile` «Google Calendar» mostra «Exportar a Google Calendar» i dispara el flux amb feedback per `SnackBar` (sense fingir un estat «Connectat» persistent).
- **Opcions:** A) mantenir exportació sota demanda amb `google_sign_in` (`authorizeScopes`) i configurar Google Cloud/Android/iOS per entorn · B) desar refresh tokens al backend per mostrar estat «Connectat» persistent.
- **Provisionalment:** A (`TODO(DP-085)` a `google_sign_in_calendar_authorizer.dart`). En mode Demo (sense `googleCalendarExportRepository` injectat) l’opció de Configuració continua com a pendent i el botó no surt a l’Agenda.
- **Qui decideix:** equip (configuració Google Cloud / OAuth i validació visual).
- **Actualització 2026-12-03:** la configuració de Google Cloud (OAuth, client IDs d'Android/iOS) la farà l'usuari, que hi té accés. Continua oberta fins que estigui configurada.
- **Resolució:**

### DP-087 · Mode fosc: preferència al dispositiu i opció «Automàtic» (#29)
- **Estat:** resolta 2026-12-15
- **Dubte:** el criteri demana persistència a `Configuració.tema`, però `GET /users/me/settings` no té cap camp de tema i no s'inventa contracte.
- **Provisionalment:** el tema es guarda al dispositiu (`SharedPreferences`, clau `ui-theme`) com l'idioma, i s'aplica a l'instant a tota l'app. Per petició de l'usuari s'afegeix «Automàtic» (segueix el tema del mòbil), que no surt al mockup de la figura 19 i és l'opció per defecte; «Clar» i «Fosc» el forcen.
- **Abast:** paleta fosca a `AppTheme.dark` amb contrast WCAG AA comprovat per proves; el logotip es mostra sobre una pastilla crema en mode fosc. El mapa de Google i les insígnies de categoria (colors pastís amb text fosc, contrast propi) es queden igual que en mode clar.
- **Codi:** `TODO(DP-087)` a `lib/core/theme/theme_mode_controller.dart`.
- **Qui decideix:** frontend; backend si es vol desar el tema al compte.
- **Resolució:** 2026-12-15 · decisió de frontend (l'usuari): el tema es desa al dispositiu, com l'idioma, amb «Automàtic» per defecte. No es desa al compte perquè el backend no té cap camp de tema; si mai s'hi afegeix, només cal canviar `ThemeModeController`. El `TODO(DP-087)` passa a ser un comentari normal.

### DP-088 · Avís d'un amic que s'apunta (#17): com es reconeix al backend
- **Estat:** resolta 2026-12-15
- **Contracte contrastat:** `api-aprop@origin/develop` (`CreateFriendSignupNotifications`): en apuntar-se o desapuntar-se, cada amic rep un avís de tipus Social amb `friend-id`, `event`, `request-date` nul i el text lliure «<usuari> s'ha apuntat a <títol>» o «… s'ha desapuntat de …». No hi ha cap camp que distingeixi apuntar-se de desapuntar-se.
- **Provisionalment:** un Social amb `friend-id` i `event` i sense `request-date` es mostra com la targeta «X s'ha apuntat a “…”», que obre la fitxa. Si el text diu «s'ha desapuntat de», es queda com a avís social genèric. Si no es pot carregar l'activitat o la persona, també queda genèric (el mateix que fins ara).
- **Límit:** dependre del text és fràgil; si el backend el canvia, un «desapuntat» es podria mostrar com «apuntat».
- **Petició al backend:** un camp o subtipus estructurat (per exemple, distingir apuntar-se i desapuntar-se) per no haver de llegir el text.
- **Codi:** `TODO(DP-088)` a `lib/features/notifications/data/notification_json_mapper.dart`.
- **Qui decideix:** frontend + backend (Lluc, #127).
- **Resolució:** 2026-12-15 · el backend envia `action` (`friend-signup` o `friend-unenroll`, issue #355) i el mapper d'avisos el fa servir abans que el text, que només queda com a reserva per als avisos antics.

### DP-089 · Distintiu actiu del perfil (#67): marcs per nivell i opció «El del meu nivell»
- **Estat:** oberta · 2026-12-05 · Taiga #218, història #67 · frontend sobre el contracte #217 del backend.
- **Contracte contrastat:** `api-aprop@origin/develop` (#217): `GET /users/me` i `GET /users/{id}` retornen `active-badge` (1..5 o `null`); es canvia amb `PATCH /users/me` `{"active-badge": n}` (`null` el treu) i respon 403 si el nivell no està desbloquejat.
- **Provisionalment:**
  1. El distintiu triat decideix el marc de la foto, la icona i el títol que es veuen al perfil (propi i aliè). La secció de progrés continua mostrant el nivell real.
  2. Cada nivell desbloqueja un marc: Curiós/a verd, Explorador/a vermell, Aventurer/a blau, Descobridor/a lila i Ambaixador/a daurat. El mockup (disseny B) només en mostra un; la resta de colors són deduïts (`frameBlue` i `framePurple` a `AppTheme`).
  3. «Decora» (del disseny A) obre un selector amb l'opció **El del meu nivell** (`active-badge: null`, canvia sol en pujar de nivell) i els cinc nivells; els no assolits surten bloquejats amb el nivell que cal.
  4. Si el distintiu desat ja no està desbloquejat, es mostra el del nivell actual.
- **Codi:** `TODO(DP-089)` a `lib/app/theme/app_theme.dart`.
- **Qui decideix:** frontend i equip (colors i textos dels marcs).

- **Mode fosc (en fusionar amb la #153):** `AppTheme.dark` fa servir un blau (`#7FB0E0`) i un lila (`#B69CE8`) més clars, també deduïts.
- **Resolució:**

### DP-090 · Recordatori per valorar (#62): comptes antics sense el tipus `Valoracio`
- **Estat:** resolta 2026-12-15
- **Contracte contrastat:** `api-aprop@origin/develop` (PR #90, #207): tipus `Valoracio` al catàleg de `/notificationtypes`; `CreateRatingReminders` crea un avís amb `event` i el text «No t'oblidis de valorar l'esdeveniment …!» per a cada assistència confirmada (`attendance`) sense valoració, una sola vegada, i només si el compte té el tipus permès.
- **Frontend:** `valoracio` es mostra com la targeta «Com va anar “…”? Valora-la.» amb el botó «Valorar», a Avisos › Recordatoris. A Configuració hi ha l'interruptor «Recordatoris per valorar» (el recordatori es pot desactivar, decisió de l'equip).
- **Dubte:** el backend afegeix el tipus en arrencar, però els comptes creats abans no el tenen a `AllowedNotifications`, així que no reben el recordatori fins que activin l'interruptor.
- **Petició al backend:** una migració que afegeixi `Valoracio` als permesos de tots els comptes existents (i comprovar que el registre l'afegeix als nous).
- **Codi:** `TODO(DP-090)` a `lib/features/profile/data/notification_preferences_payload.dart`.
- **Qui decideix:** backend (Lluc, #207).
- **Resolució:** 2026-12-15 · la migració `000043_enable_valoracio_notifications` del backend afegeix `Valoracio` als tipus permesos de tots els comptes existents (Taiga #354). Se'n treu el `TODO(DP-090)`.

### DP-091 · Avís de pujada de nivell (#66): el nivell només arriba dins del text
- **Estat:** oberta · 2026-12-05, actualitzada 2026-12-08 · Taiga #216, història #66 · frontend + backend.
- **Context:** des de la PR #98 del backend (tasca #215, migració `000039_level_notifications`), en pujar de nivell es crea un avís del tipus `Nivell` amb el text `Has assolit el nivell "<nom>". Enhorabona!`. No hi ha cap camp estructurat amb el nivell.
- **Provisionalment:** l'app mapeja `Nivell` a `levelUp` i treu el nivell del nom entre cometes, amb els mateixos noms que el perfil (`profileLevelFromName`). Llavors mostra la frase traduïda («Has pujat de nivell! Ara ets Explorador/a.»), la icona de trofeu i «Veure perfil». Si no reconeix el nom, mostra el text del backend i manté «Veure perfil».
- **Filtre:** el mockup només té Tots, Social, Recordatoris i Recomanacions; cap encaixa amb els nivells, i l'avís surt només a «Tots».
- **Petició al backend:** afegir el nivell assolit com a camp estructurat (p. ex. `level`: 1–5) perquè l'app no depengui del text.
- **Codi:** `TODO(DP-091)` a `http_notification_repository.dart`; comentaris DP-091 a `app_notification.dart`.
- **Qui decideix:** frontend + backend.

### DP-092 · Text dels avisos (#311): el backend l'escriu només en català
- **Estat:** resolta 2026-12-07 · obert 2026-12-05 · issue #311 / #355 · frontend + backend.
- **Context:** la #311 demana mostrar el text que envia el backend en lloc dels genèrics («Tens un nou avís social.»). Ara la targeta mostra el `text` de l'avís quan l'app no té una frase pròpia: recordatoris, avisos socials (amistat acceptada, rebutjada o eliminada; un amic que s'apunta), recomanacions i cancel·lacions sense activitat, i «altres». Quan l'app sap què ha passat i té l'activitat (cancel·lació, recomanació), es queda la seva frase traduïda.
- **Dubte:** el backend escriu el text en català en crear l'avís (`notifications.sql`, `user_service.go`), així que en castellà o anglès aquests avisos barregen idiomes.
- **Opcions:** A) mostrar el text del backend tal com arriba · B) que el backend desi l'avís amb un subtipus i les dades (persona, activitat) i l'app el tradueixi · C) que el backend escrigui el text en l'idioma de la persona (`language`).
- **Provisionalment:** A (`TODO(DP-092)` a `notification_formatter.dart`). Sense text o amb text buit, es manté el missatge de l'app.
- **Qui decideix:** equip (backend: Lluc).
- **Resolució:** 2026-12-07 · Issue #355 (opció B). El backend retorna camps estructurats opcionals (`type-name`, `action`, `friend-username`, `friend-name`, `event-title`) i accepta `?lang=` als endpoints de `/notifications` per traduir `event-title`. El frontend afegeix `/notifications` a `ApiClient._translatedPaths`, parseja els camps estructurats a `NotificationRecord`/`AppNotification` i `notificationMessage()` sempre construeix el missatge traduït (`ca`/`es`/`en` via ARB: `notifMessageReminderFor`, `notifMessageFriendRejected`, `notifMessageFriendRemoved`, `notifMessageFriendUnenrolled`, etc.) quan hi ha `action` o context estructurat, reservant el `text` llegat en català només com a fallback quan no hi ha dades estructurades. Eliminat `TODO(DP-092)` de `notification_formatter.dart`.

### DP-093 · Historial d'experiència: accés des de Perfil i dia de concessió (#220)
- **Estat:** oberta · 2026-12-05 · Taiga #220, història #68 · només frontend.
- **Context:** hi ha mockup del Perfil (fig. 18), però no una pantalla pròpia d'historial. El contracte
  #219 de `api-aprop@2b2ccfa` retorna accions, punts i `earned-at`, sense ID ni activitat. La data
  prové de `xp_gains.date` (SQL DATE), serialitzada a mitjanit UTC.
- **Disseny provisional:** accés «Historial d'experiència» sota la barra d'XP; pantalla dins del
  navegador de Perfil amb retorn, barra inferior conservada, targetes informatives, reintent,
  refresc i «Carregar més registres». Mateixos tema i textos ca/es/en de l'app.
- **Dades:** es mostra el dia UTC desat, sense afegir hores ni canviar-lo segons el fus del mòbil.
  Les quatre accions conegudes es tradueixen; `other` i valors futurs mostren «Altres accions».
  No s'inventen noms d'activitats, navegació als esdeveniments, recompenses, totals d'XP o nivells.
- **Paginació:** es manté l'ordre del servidor i no es deduplica per acció/dia/punts: hi pot haver
  guanys legítims idèntics. Si canvia `total` entre pàgines, es torna a carregar la primera per no
  combinar offsets de snapshots diferents. El backend continua sent l'única font de l'historial.
- **Codi:** `TODO(DP-093)` a `xp_history_screen.dart`. Guia `docs/xp-history.md`.
- **Qui decideix:** frontend/PO per a la ubicació i presentació. El contracte existent no canvia.
- **Resolució:**

### DP-094 · Distintiu i identificació de Talaia al catàleg (#111)

- **Estat:** oberta
- **Obert per:** 2026-12-05 · frontend (#111, història #100)
- **Context:** [Esdeveniments externs de Talaia](talaia-events.md).
- **Dubte:** la tasca demana mostrar «Extern» a mapa, llista i Agenda, sense un mockup específic.
  L'API no té un discriminador de font; Talaia també retorna `is-official: true`.
- **Evidència:** l'importador de `api-aprop@2b2ccfa` assigna `talaia:ambits/astronomic` i
  `talaia:categories/<tipus>`. `setCategories` impedeix que les activitats comunitàries usin el prefix.
- **Provisionalment:** `ActivitySource.external` es deriva del namespace cru, abans de traduir-lo.
  Distintiu «Extern» amb estrella i «Font: Talaia», pin amb estrella i fila de llegenda; colors del
  tema i ARB ca/es/en. No es dedueix l'origen del títol, del creador o de l'etiqueta «Astronomia».
- **Qui decideix:** equip frontend (disseny) i backend (si introdueix un camp explícit de font).
- **Codi:** `TODO(DP-094)` a `activity_json_mapper.dart` i `activity_source_label.dart`.
- **Resolució:** pendent validar el distintiu amb l'equip; el contracte actual permet la integració.

### DP-095 · La tecla del teclat no canvia en viu al xat i a l'assistent (#326)
- **Estat:** oberta
- **Obert per:** 2026-12-07 · frontend (issue #326, revisió Opus 5.5)
- **Dubte:** Flutter no reenvia `textInputAction` mentre el camp té el focus, i
  `TextInput.updateConfig` no ho resol ni a Android (`MissingPluginException`) ni a iOS (l'ignora).
- **Provisionalment:** la tecla mostra l'acció que tocava en agafar el focus. En prémer-la, amb el
  camp buit amaga el teclat i amb text envia.
- **Opcions:** acceptar-ho; fixar sempre «enviar»; o reobrir la connexió (treure i tornar el focus,
  amb parpelleig del teclat).

### DP-097 · Base Flutter Web admin (#334): contracte publicat i validació conjunta pendent
- **Estat:** oberta · 2026-12-06 · Taiga #334 / US #332.
- **Acord de l’usuari:** Flutter Web dins `frontend-aprop`, amb una entrada independent, mateix MVVM, tema i traduccions. Backend en el seu repositori i sense modificar-lo.
- **Contracte:** `GET /admin/me` de `origin/feature/admin-access-333@0f7aad0`, amb `{id, username, name, email, profile-picture, account-state, is-admin}`. Només `Active` i `is-admin: true` obren el panell. La branca encara no és a develop; la resposta 404 es presenta com a servei no disponible, sense fallback de permisos.
- **Presentació provisional:** no hi ha mockup admin aprovat; menú lateral/calaix responsive amb Alertes, Backlog, Usuaris i Denúncies. Les destinacions indiquen funcionalitat pendent, reservada a les tasques corresponents. `TODO(DP-097)` al shell.
- **Sessió:** app Firebase amb nom `aprop-admin`, mateix projecte que l’app, persistència de sessió al navegador i cap rol local. Adaptador de Firebase separat per no executar sincronització de perfil/onboarding mòbil ni generar escriptures abans de verificar l’accés.
- **Pendent de l’equip:** fusionar/desplegar #333, compte moderador designat per backend, origen de hosting, domini autoritzat de Firebase i CORS. Provar al navegador amb un moderador, un usuari normal, revocació de rol i sortida. El frontend no concedeix permisos ni modifica Supabase/Firebase Admin.
- **Traçabilitat:** DP-093 i DP-094 ja estan integrades a `develop` amb #220 i #111. Es conserva la numeració de les decisions d'altres tasques sense reutilitzar-la.
- **Qui decideix:** equip frontend + backend (#333). Detalls a `docs/admin-web.md`.

### DP-099 · Mode fosc (#347): colors sense mockup
- **Estat:** oberta · 2026-12-06 · issue #347 · només frontend.
- **Context:** els mockups només són del mode clar. En fosc, els botons tonals i perfilats no semblaven clicables, les etiquetes de categoria eren les pastel del mode clar, els títols de «Plans fets» no es llegien i el mapa verd fosc amagava els marcadors (també verd fosc).
- **Provisionalment:**
  1. Etiquetes de categoria i d’amistat amb fons fosc i text clar del mateix to (`ActivityBadgeTheme`), amb contrast ≥ 4,5.
  2. Botons perfilats amb vora menta de 1,5 i un fons menta molt suau; botons tonals d’un verd més clar que les targetes.
  3. Mapa fosc en gris neutre (no verd) perquè els marcadors i els grups destaquin.
  4. Vores i separadors més clars (`outline`).
- **Codi:** `TODO(DP-099)` a `app_theme.dart`.
- **Qui decideix:** usuari i equip (disseny).
- **Resolució:**

### DP-098 · «El teu camí cultural» (#67): camí de nivells del disseny B
- **Estat:** oberta · 2026-12-06 · història #67 · només frontend.
- **Context:** la secció de nivells del perfil (#214/#218) era una fila de cercles, la barra d’XP i dues línies de recompensa; no seguia el disseny B triat per l’usuari. Ara és la targeta «El teu camí cultural» del disseny: arcs de nivell units per una línia, l’actual amb vora daurada i etiqueta, els bloquejats puntejats amb cadenat, i la targeta «Nivell N · … — ETS AQUÍ» amb el que falta i la recompensa. La insígnia de la foto també és un arc petit.
- **Provisionalment:**
  1. Cada arc té el color del marc que desbloqueja el nivell (DP-089). Al disseny, Curiós/a és terracota i Explorador/a verd; aquí s’ha prioritzat que el color sigui el mateix que el marc.
  2. El disseny no té barra d’XP: el progrés és el tram daurat de la línia cap al nivell següent (l’XP guanyada des del llindar del nivell actual, `current-level-experience`, fins al del següent), i l’XP surt a la capçalera («0 / 100 XP») i a la targeta («100 XP per a Explorador/a»).
  3. La targeta mostra la recompensa del nivell actual; la del següent ja no surt en text (el color de l’arc bloquejat l’anticipa).
  4. El text «fes plans de 2 categories diferents» del disseny no s’inclou: no hi ha reptes (decisió de l’equip: només nivells d’XP).
  5. El títol del disseny fa servir una lletra amb serifa; l’app no en té cap i no se n’afegeix cap.
- **Codi:** `TODO(DP-098)` a `profile_progress_section.dart`.
- **Qui decideix:** usuari i equip (disseny).
- **Resolució:** punt 2 decidit per l’usuari (2026-12-07): es queda sense barra d’XP, com al disseny B; el progrés el mostra el tram daurat. Les hores del redisseny s’imputen a la tasca #214. La resta de punts (1, 3, 4 i 5) continuen provisionals fins que l’equip els validi.

### DP-102 · Compte desactivat (#322): senyal explícit i validació conjunta

- **Estat:** oberta · 2026-12-08 · frontend / US #42.
- **Obert per:** frontend.
- **Contracte:** backend `feature/user-moderation-339-175@2da1f24`, HTTP 403 amb `error: account deactivated`; Firebase `user-disabled`. Es tipen com a desactivació; la resta d’errors no la impliquen.
- **Presentació:** avís genèric ca/es/en en una pantalla sense contingut privat; no hi ha motiu ni contacte estructurat a la resposta, així que no es fabriquen. El text orienta a contactar l’administració sense inventar un correu/enllaç.
- **Sessió:** scopes opacs per invalidar només la sessió origen. `ApiRequestContext` conserva bearer i scope durant operacions de múltiples peticions; s’aturen si la sessió canvia, sense atribuir un token antic al compte nou. Firebase es tanca primer; Google es neteja en segon pla amb errors capturats i comprovant que no hi hagi un compte nou. Si falla el tancament principal, l’app continua bloquejada amb reintent.
- **Límit:** no s’afegeix sondeig ni es dedueix desactivació d’un logout. L’avís depèn del senyal explícit del SDK o d’una petició protegida. `TODO(DP-102)` al reconeixement HTTP.
- **Pendent de l’equip:** desplegament i prova amb compte real; si s’afegeix un codi d’error estructurat o un canal d’apel·lació, substituir el missatge de contracte i adaptar l’avís. DP-026 (iOS) es manté.
- **Numeració:** DP-100 i DP-101 corresponen a les PR #120/#122, ja integrades a develop; la resolució de #322 conserva aquestes decisions juntament amb DP-102.
- **Qui decideix:** backend per als camps d’error/contacte; equip per a la validació conjunta.
- **Guia:** `docs/deactivated-account.md`.
- **Resolució:**

### DP-100 · Backlog admin (#337): filtre sense alertes i contracte publicat
- **Estat:** oberta · 2026-12-07 · Taiga #337 / US #335.
- **Obert per:** 2026-12-07 · frontend.
- **Context:** contractes reals de #336/#176 i #328/#330 publicats en branques de backend, encara pendents de desplegament conjunt. No hi ha mockup propi de Backlog; es reutilitzen tema, navegació responsive i components Material de #334.
- **Limitació:** `flagged=true` selecciona alertes, però `flagged=false` retorna totes les activitats. No existeix un filtre negatiu al servidor. Els camps `text-warning` i `image-warning` són necessaris; la seva absència no indica que l'activitat sigui segura.
- **Decisió provisional:** filtrar sense alertes al repositori frontend per pàgina del servidor; conservar cursor, no mostrar un total fals, consultar com a màxim cinc pàgines per interacció i permetre continuar. No es declara buit el conjunt mentre hi hagi pàgines pendents. `TODO(DP-100)` a `http_admin_events_repository.dart`.
- **Detall:** el backend retorna com a màxim 100 denúncies per activitat; es mostren els registres rebuts. Les operacions de revisió/retirada es confirmen amb la resposta real, sense accions administratives simulades ni modificacions al backend.
- **Pendent de l'equip:** validar presentació admin i desplegar el contracte conjunt. Si backend afegeix un filtre triestat d'alertes, substituir el recorregut local per aquesta consulta, conservant els tests de comportament.
- **Qui decideix:** frontend/PO per a presentació; backend per al filtre i el contracte definitiu.
- **Guia:** `docs/admin-backlog.md`.
- **Resolució:**

### DP-101 · Moderació d’usuaris (#340): detall relacionat limitat i desplegament

- **Estat:** oberta · 2026-12-08.
- **Obert per:** frontend (#340, US #338).
- **Contracte:** `feature/user-moderation-339-175@2da1f24`; GET llista/fitxa i POST deactivate/reactivate. Només s’ha consultat backend; no s’ha modificat.
- **Límit:** `GetUser` inclou una primera pàgina de com a màxim 50 esdeveniments i 50 denúncies sense cursor/total de denúncies relacionades. No es pot oferir navegació completa d’aquest historial amb el contracte actual.
- **Decisió provisional:** mostrar les files rebudes i un avís de límit quan correspon; no declarar un historial complet ni inventar endpoints. `TODO(DP-101)` a `admin_user_details_screen.dart`.
- **Resultat parcial real:** `firebase-synced: false` confirma el canvi a la BD però no la sincronització Firebase; es mostra l’avís i no es repeteix el POST.
- **Pendent de l’equip:** desplegament conjunt i prova amb moderador real; paginació relacionada si cal consultar tota la història. Presentació responsive coherent amb el shell provisional de DP-097, sense mockup admin nou aprovat.
- **Qui decideix:** backend per als cursors/contracte; equip frontend/PO per a presentació i validació.
- **Guia:** `docs/admin-users.md`.
- **Resolució:**

### DP-103 · Alertes d’imatges admin (#331): model local, límits i desplegament

- **Estat:** oberta · 2026-12-08 · Taiga #331 / US #307.
- **Obert per:** 2026-12-08 · frontend.
- **Contracte:** `origin/feature/content-moderation-328-330@d02d504`, `POST /admin/events/{id}/image-scan` i filtre `image-scanned=false`. Difereix del nom inicial `/moderation-flag`; s’usa el contracte publicat, sense modificar backend.
- **Decisió provisional:** NSFWJS 4.4.0 amb MobileNetV2 incorporat i TensorFlow.js 4.22.0; CPU en worker local, sense servei de classificació extern. Versions i llicències fixes; esbuild 0.28.2 i Playwright 1.65.2 per construir/provar; recursos només a l’host admin. `TODO(DP-103)` a `tool/admin_image_scan/src/scanner.js`.
- **Límits deduïts:** imatges ≤8 MiB i ≤30 s per operació. Un únic escaneig explícit alhora, cancel·lable; errors no es desen com a resultat segur. La probabilitat i el llindar de decisió els interpreta backend.
- **Presentació:** cua prioritària d’alertes i cua d’imatges pendents (necessària per descobrir imatges encara sense flag). Blur reversible per a imatges pendents/amb alerta, també al detall. Sense mockup admin aprovat; tema, ARB ca/es/en i Material existents.
- **Pendent de l’equip:** validar presentació/model/límits i desplegar el contracte amb permisos CORS anònims de les imatges i worker del mateix origen. Fer prova amb un moderador real; les proves locals no envien flags al servidor.
- **Qui decideix:** equip frontend/PO per a presentació i model; backend/infra per al contracte, CORS i desplegament.
- **Guia:** `docs/admin-image-alerts.md`.
- **Resolució:**

### DP-096 · Retirada de NoOficial (#323): contracte admin i avisos

- **Estat:** oberta · creada 2026-12-05, actualitzada 2026-12-07 · només frontend.
- **Obert per:** frontend (implementació inicial de #323).
- **Context:** #323, història #43; [Activitats retirades](withdrawn-activities.md). La limitació inicial era la falta de web admin i d'endpoint de retirada. Ara #337 implementa el diàleg/acció i el backend publica `POST /admin/events/{id}/withdraw` a `feature/unofficial-review-336-176@6bc93a4`.
- **Contracte:** motiu obligatori retallat d'1–1000 punts de codi Unicode, comprovació de rol/R14 al servidor, resposta `event` amb estat `Withdrawn` i resultat de denúncia/notificacions. El frontend espera confirmació i conserva els plans de l'Agenda sense esborrar inscripcions.
- **Avisos:** el backend usa `Cancelacio` per als inscrits i `Administracio` per al creador. Aquest últim no apareix a `/notificationtypes`, que enumera els tipus configurables. Es conserva com `other`, amb el text original i el motiu; no es dedueix un tipus a partir d'un ID o d'una frase. `TODO(DP-096)` a `notification_formatter.dart`.
- **Presentació:** distintiu «Retirat» i fitxa informativa coherent amb l'Agenda i els avisos; no es permet participar, editar, cancel·lar, valorar, contestar assistència ni obrir xat. Es diferencia de la cancel·lació del creador. Les còpies antigues respecten l'estat confirmat compartit.
- **Validació:** proves de transport admin → estat retornat → nova instància de l'app → Agenda/avisos → fitxa/reobertura per a inscrit i creador. No s'han fet escriptures al desplegament real.
- **Guard pendent al servidor:** `MessageService.checkSignUp` de la branca publicada només comprova existència i inscripció, no `state`. Cal rebutjar GET/POST `/events/{id}/messages` per a `Withdrawn`, conservant la inscripció. El frontend ja desmunta el xat i atura el sondeig quan coneix la retirada; no pot revocar una petició que el servidor ja estigui processant. `TODO(DP-096)` també a `MainShell`.
- **Pendent de l'equip:** desplegament conjunt del backend, configuració/compte moderador i validació amb comptes reals. El frontend implementa el contracte publicat; el text lliure del motiu conserva l'idioma del servidor (DP-092).
- **Qui decideix:** equip backend/admin per al contracte definitiu i frontend/PO per a la presentació.
- **Resolució:** contracte i part administrativa disponibles en branques publicades; pendent validació conjunta, sense tancar aquesta decisió automàticament.

### DP-104 · Filtre «Municipis» i cerca de categories al mapa: sense mockup ni filtre al backend
- **Estat:** oberta · 2026-12-08 · frontend · issue #325.
- **Context:** el mapa tenia els filtres «Dates» i «Categories». S’hi afegeix «Municipis», que no és als mockups. `GET /events/map` només filtra per la zona visible i `GET /events` no té paràmetre de municipi.
- **Provisionalment:**
  1. El xip «Municipis» va després de «Categories». En un mòbil estret, cal desplaçar la fila per veure’l. El botó per treure tots els filtres queda fix a la dreta, fora de la fila que es desplaça, perquè no quedi amagat.
  2. Les opcions són els municipis de les activitats ja carregades (la zona del mapa, o el catàleg si no hi ha mapa del backend) que passen els altres filtres. Primer, els que tenen més activitats (amb el nombre al costat); se’n mostren 8 i la resta amb «Mostra’n més» o amb la cerca. Els triats es conserven, i es veuen, encara que es mogui el mapa.
  3. El filtre s’aplica a l’app, sense majúscules ni accents (`activityMunicipalityKey`). Canviar només els municipis no torna a demanar res al servidor.
  4. Les activitats sense municipi no surten quan hi ha municipis triats.
  5. Els panells de «Categories» i «Municipis» tenen un camp de cerca, que tampoc no és al mockup. Les categories triades que no coincideixen amb la cerca continuen triades.
- **Opcions:** afegir `municipality` a `/events/map` i `/events`; posar el xip als mockups; o treure’l.
- **Codi:** `TODO(DP-104)` a `activity_filters.dart`, `activities_view_model.dart`, `activity_municipalities_filter_sheet.dart` i `activity_categories_filter_sheet.dart`.
- **Qui decideix:** usuari i equip (disseny i backend).
- **Resolució:**

### DP-105 · Alertes de text admin (#329): context i vigència de l’evidència

- **Estat:** oberta · 2026-12-08 · Taiga #329 / US #306.
- **Obert per:** frontend.
- **Contracte:** `api-aprop origin/develop@8e9ab36`, `text-warning`, `text-warning-reason`, `text-risk-score`, `text-checked-at`. El flag és autoritatiu; `ResetTextModeration` conserva l’alerta/motiu/risc anteriors i invalida la data en editar el text.
- **Presentació provisional:** component compartit a Alertes/Backlog/detall, sense mockup admin aprovat. A la llista només es desplega per a alertes de text; al detall diferencia alerta vigent, pendent, sense alerta i desconegut. Una alerta sense data no exposa motiu/risc antics com a vigents. `TODO(DP-105)` a `admin_text_moderation_notice.dart`.
- **Dades:** motiu com a text pla seleccionable, en l’idioma original (actualment català al filtre de backend); etiquetes ca/es/en. Puntuació 0–1 amb com a màxim dos decimals localitzats i data local del panell. No és una probabilitat de legalitat ni un llindar del frontend.
- **Cua comuna:** preserva el filtre de pendents amb text o imatge i l’ordre/paginació de backend, sense inventar un filtre només de text ni duplicar la llista prioritària de #331.
- **Pendent de l’equip:** validar presentació/precisió i prova amb el desplegament. Si cal traduir el motiu, acordar categories/fragments estructurats o localització amb backend; no s’envien textos a traducció externa. No hi ha endpoint per forçar reanàlisi de text.
- **Qui decideix:** equip frontend/PO per a presentació; backend per al contracte/localització de motius.
- **Guia:** `docs/admin-text-alerts.md`.

### DP-106 · Taula de municipis i comarques de Catalunya: verificació contra la llista oficial d’Idescat / Generalitat
- **Estat:** oberta · 2026-12-08 · frontend · Issue #356.
- **Obert per:** 2026-12-08 · frontend · Issue #356.
- **Context:** `lib/features/activities/data/catalan_municipality_labels.dart` (`_catalanLocations`). La taula restaura els accents, apòstrofs i guionets dels slugs ASCII de l’Agenda Cultural de la Generalitat.
- **Dubte:** la taula no s’ha contrastat automàticament entrada per entrada contra el nomenclàtor oficial vigent d’Idescat / Generalitat de Catalunya i pot contenir noms anteriors a canvis oficials recents (com ja passava amb «Sant Carles de la Ràpita», oficialment «La Ràpita» des del 2023) o discrepàncies puntuals de grafia.
- **Opcions:** A) verificar i regenerar la taula a partir del conjunt oficial d’Idescat / Generalitat (conservant àlies per als slugs antics) · B) obtenir els noms normalitzats directament del backend o d’un catàleg oficial versionat.
- **Provisionalment:** s’indica la font (Idescat / llista oficial de municipis de la Generalitat) a la capçalera de `catalan_municipality_labels.dart`, s’actualitza el cas conegut (`sant-carles-de-la-rapita` → `La Ràpita`) conservant l’slug antic i queda pendent la verificació completa contra la llista oficial. `TODO(DP-106)` a `catalan_municipality_labels.dart`.
- **Qui decideix:** equip (frontend / backend).
- **Resolució:**

### DP-107 · Formulari de denúncia (#174) sense mockup específic aprovat

- **Estat:** oberta.
- **Obert per:** 2026-12-08, implementació frontend de la tasca #174.
- **Dubte:** no hi ha un mockup aprovat del formulari de denúncia i dels seus punts d’entrada.
- **Presentació provisional:** accés al menú ⋮ del perfil aliè i de la fitxa no oficial aliena;
  pantalla dins la secció amb destinació, motiu, explicació i enviament. L’esborrany només viu
  en memòria; en confirmar es torna a l’origen amb avís. Els errors conserven el motiu.
- **Contracte confirmat:** els endpoints, les exclusions R7/R14, el límit d’1–1000 punts
  Unicode, el 201 i el 409 estan verificats al backend; no són supòsits de presentació.
- **Qui decideix:** equip frontend/PO, en revisar la interfície. Validació conjunta desplegada pendent.
- **Codi:** `TODO(DP-107)` a `reports/presentation/screens/report_screen.dart`.
- **Resolució:** pendent.
