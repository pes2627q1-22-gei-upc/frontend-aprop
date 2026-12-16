# Arquitectura del frontend

Client Flutter d'AProp! organitzat **per funcionalitats** i amb el patró **MVVM** (`ChangeNotifier` + `ListenableBuilder`), sense gestor d'estat extern. El repositori conté dues aplicacions amb punts d'entrada separats que comparteixen `core/`, tema i traduccions:

- **App mòbil (`lib/main.dart`):** Android i iOS (la web serveix només per desenvolupar).
- **Web d'administració (`lib/main_admin.dart`):** panell de moderació en Flutter Web ([admin-web.md](admin-web.md)).

## Estructura de capes

```text
lib/
├── main.dart                     # Composició mòbil (HTTP/Firebase si API_BASE_URL, o Demo)
├── main_admin.dart               # Composició de la web d'administració
├── app/
│   ├── aprop_app.dart            # MaterialApp, tema clar/fosc, LocaleScope, ThemeModeScope
│   ├── admin/                    # AdminBootstrap i AdminApp (independent de MainShell)
│   ├── navigation/               # AuthGate, MainShell, activity_details_route
│   └── theme/                    # AppTheme (únic origen de colors, tipografia i ThemeExtensions)
├── core/                         # Xarxa (ApiClient), config, l10n, tema, validació, exportació, widgets compartits
├── l10n/                         # Fitxers ARB (ca, es, en) i codi generat per flutter gen-l10n
└── features/<funcionalitat>/
    ├── models/                   # Models immutables en Dart pur (sense Flutter)
    ├── repositories/             # Contractes (`abstract interface class`) en Dart pur
    ├── data/                     # Adaptadors HTTP, Firebase, SharedPreferences, Demo* i mappers JSON
    └── presentation/
        ├── screens/              # Pantalles Stateful/Stateless que observen ViewModels
        ├── view_models/          # Estat i coordinació (`ChangeNotifier`, sense BuildContext)
        ├── widgets/              # Components visuals propis de la funcionalitat
        └── formatters/           # Formatadors de presentació (dates, preus, nivells…)
```

Funcionalitats actuals sota `lib/features/`: `activities`, `activity_chat`, `admin`, `agenda`, `assistant`, `attendance`, `auth`, `interest_test`, `notifications`, `profile`, `push`, `ratings` i `reports`.

## Flux de dades i composició

```text
Pantalla i widgets ──▶ ViewModel (ChangeNotifier) ──▶ Contracte (repositories/)
                                                             ▲
                                                   implementat a data/
                                                  (HTTP / Firebase / Demo)
```

1. **`lib/main.dart`** inicialitza `LocaleController`, `ThemeModeController`, `GeolocatorUserLocationRepository` i `AuthRepository` (`FirebaseAuthRepository` a Android, iOS i web; `DemoAuthRepository` a altres plataformes). Si `ApiConfig.isConfigured` és cert (per defecte apunta a `https://api-aprop.onrender.com`), crea un únic `ApiClient` i injecta els adaptadors `Http*` a `APropApp`. Si `API_BASE_URL` és buit, `AuthGate` crea els adaptadors `Demo*`.
2. **`APropApp`** configura `MaterialApp` amb `AppTheme.light`/`AppTheme.dark`, `LocaleScope`, `ThemeModeScope` i mostra `LanguageSelectionScreen` en instal·lacions noves sense idioma desat abans de passar a `AuthGate`.
3. **`AuthGate`** observa `AuthSessionViewModel` i resol l'estat d'accés (compte desactivat, login, verificació de correu, tria de nom d'usuari, sincronització d'idioma i onboarding del test d'interessos; detall a [auth.md](auth.md)). Quan la sessió és vàlida, munta `MainShell` amb clau `(user.id, user.serverId)`.
4. **`MainShell`** gestiona les 5 pestanyes dins un `IndexedStack`, cadascuna amb un `Navigator` propi per conservar piles i desplaçament:
   - `0` **Inici:** `DiscoverScreen` (capçalera «AProp!», «+» per crear activitat i lupa de cerca).
   - `1` **Agenda:** `AgendaScreen`.
   - `2` **Mapa:** `ActivitiesScreen` (mapa a pantalla completa amb barra de filtres flotant o llista si Maps no està disponible).
   - `3` **Avisos:** `NotificationsScreen`.
   - `4` **Perfil:** `ProfileScreen`.
5. **Rutes a pantalla completa i refresc:** el botó flotant de l'Assistent apareix a Inici i Mapa i amaga la barra inferior mentre el xat és obert; el xat d'una activitat s'obre al navegador arrel per sobre de la barra inferior. Un `AppLifecycleListener` recarrega la pestanya activa en tornar de segon pla, i canviar d'idioma recarrega les vistes amb textos traduïts pel servidor.

## Estat compartit i cicle de vida

- **Inscripcions (`EnrollmentViewModel`):** propietat de `MainShell`, creat per compte sobre un únic `EnrollmentRepository`. Inici, Mapa, Fitxa, Agenda i Assistent comparteixen la mateixa font d'inscripcions i d'estats terminals (`cancelled`, `withdrawn`).
- **Amistats i bloquejos (`FriendshipRepository` / `CachedFriendshipRepository`):** instància única compartida entre Perfil i Avisos; les accions confirmades actualitzen les dues vistes per *stream* sense duplicar comptadors.
- **Google Calendar (`GoogleCalendarExportViewModel`):** instància única a `MainShell` compartida per Agenda i Configuració per evitar exportacions concurrents i gestionar la sincronització automàtica en apuntar-se/desapuntar-se.
- **Sessions i memòria cau (`ApiClient`):** cada petició autentica amb `ApiRequestContext` (token + *scope* opac de sessió) perquè una resposta tardana no contamini un altre compte. Les lectures de `GET /users/me` es reutilitzen 30 s per sessió i s'invaliden en escriure el perfil o l'avatar.

## Regles de dependència

1. **Cap lògica de negoci ni HTTP als widgets:** les dades de demostració i els adaptadors viuen a `data/`.
2. **Injecció per constructor:** els ViewModels reben contractes de repositori; no reben `BuildContext`, no creen widgets i no instancien adaptadors concrets.
3. **Domini pur:** `models/` i `repositories/` no depenen de Flutter, de la navegació ni del format JSON; els mappers viuen a `data/`.
4. **Cap import ascendent:** `data/` no importa `presentation/`; `core/` no importa `features/` ni `app/`; les funcionalitats no importen `app/`.
5. **Col·laboració entre funcionalitats:** una funcionalitat pot importar models i contractes d'una altra, però mai les seves pantalles, ViewModels o adaptadors concrets. La navegació surt per callbacks que cableja `app/`.
6. **Cicle de vida:** qui crea un `ChangeNotifier`, `TextEditingController`, `StreamSubscription` o repositori l'allibera a `dispose()`, i ignora les respostes que arriben després de `dispose()`.
7. **Estats explícits:** les pantalles amb dades remotes contemplen càrrega, buit, error amb reintent i contingut, sense esborrar dades ja confirmades quan falla una recàrrega.
8. **Accions destructives o remotes confirmades:** la UI només confirma escriptures (inscripcions, amistats, moderació, configuració) quan el repositori confirma l'operació.

## Tema, marca i internacionalització

- **Tema (`lib/app/theme/app_theme.dart`):** tema clar (`AppTheme.light`) i fosc (`AppTheme.dark`) amb paleta base (`forest #143C32`, `coral #EF674F`, `cream #F6EFE2`, `muted #59626A` per complir contrast WCAG AA ≥ 4,5:1). Els colors específics de funcionalitat s'injecten com a `ThemeExtension` (`ProfilePalette`, `NotificationBadgeTheme`, `UserLocationTheme`, `ActivityBadgeTheme`, `MapStyleTheme`). Cap `Color(0x…)` fora de `lib/app/theme/`.
- **Marca (`assets/branding/`, `assets/icons/`):** `APropLogo` (`lib/core/widgets/aprop_logo.dart`) usa `assets/branding/aprop_logo_transparent.png` (Inici i Login); l'original es conserva a `assets/branding/aprop_logo.png`. Les icones de llançador i pantalles de càrrega d'Android, iOS i Web surten del mateix mapa amb marcadors; `assets/icons/` conté el logotip de Google i els marcadors del mapa.
- **Internacionalització (`lib/l10n/`):** `flutter_localizations` + `intl` amb ARB en **català** (plantilla `app_ca.arb`, per defecte), **castellà** (`app_es.arb`) i **anglès** (`app_en.arb`), configurats a `l10n.yaml`. Els widgets usen `context.l10n`; ViewModels i formatadors usen `currentL10n` (`LocaleController`).

## Proves

Estructura mirall de `lib/` sota `test/` (`test/app/`, `test/core/`, `test/features/<f>/`):

- *Fakes* escrits a mà (`fake_*_repository.dart`) sense xarxa ni temps real.
- Proves de comportament: estats de càrrega/buit/error/reintent, interaccions, concurrència/invalidació de sessió, restriccions UML (`R1`–`R15`) i accessibilitat (text escalat ×2).
- Prova de fum d'integració a `integration_test/app_smoke_test.dart` (executada a la CI en emulador Android).
- Proves de tooling: `tool/test_build_ios.py` (Python `unittest`) i `tool/admin_image_scan/test/` (tests unitaris JS i prova de navegador amb Playwright).
