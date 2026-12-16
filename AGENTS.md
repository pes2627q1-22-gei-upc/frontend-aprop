# Instruccions per als assistents de codi — AProp! (frontend)

AProp! és l'app de FiveGuys (PES, FIB–UPC) per descobrir i planificar activitats culturals a Catalunya
a partir de les Dades Obertes de la Generalitat. Aquest repositori conté el **client Flutter** (app mòbil
i web d'administració). El backend Go és a `../api-aprop` (amb el seu `AGENTS.md`).

## Abans de començar

1. Llegeix `docs/README.md` (índex) i només els documents que la tasca necessiti. Per a codi i disseny,
   comença per `docs/architecture.md`.
2. Consulta `docs/decisions-pendents.md` abans de tocar el que hi estigui relacionat.
3. Si la documentació i el codi discrepen, **mana el codi**; corregeix la documentació en el mateix canvi.

## Límit d'acció (regla de l'equip)

- Si l'usuari demana explicacions o codi per copiar, **no modifiquis fitxers**. Si autoritza canvis,
  aplica només l'abast autoritzat.
- **Revisió humana obligatòria:** cap assistent no fa `git commit`, `git push`, merge ni tag sense una
  confirmació explícita en aquell mateix torn. Proposa el missatge (`Tasca #<ID> <Títol>: <descripció>`)
  i deixa els canvis per revisar.
- Indica sempre què has modificat i què has pogut verificar. No presentis com a acabada una integració
  pendent ni dades de demostració com si fossin reals.
- **Decisions pendents:** si fas un canvi sense estar-ne segur (requisit ambigu, contracte inexistent,
  paquet nou, desviació visual, valor deduït), registra'l a `docs/decisions-pendents.md` (DP-NNN), marca
  el codi amb `TODO(DP-NNN)` i digues-ho a la resposta.
- Mai `git add -A` ni `git add .`: afegeix els fitxers un per un i revisa `git diff --cached --stat`
  (cap `.env`, clau ni fitxer generat). No treballis a `master` ni a `develop`: usa `feature/<nom>`.

## Stack

- **Flutter 3.47 / Dart ^3.13:** Android i iOS (`lib/main.dart`), més web d'administració (`lib/main_admin.dart`;
  la web mòbil és només per desenvolupar).
- **Arquitectura:** MVVM per funcionalitats amb `ChangeNotifier` i `ListenableBuilder`, sense gestor d'estat extern.
- **Xarxa i dades:** `http` a través d'`ApiClient` (`API_BASE_URL`, JSON en kebab-case), adaptadors `Http*` i `Demo*`.
- **Serveis:** Firebase Auth & FCM (`firebase_core`, `firebase_auth`, `firebase_messaging`, `google_sign_in`),
  Google Maps (`google_maps_flutter`, `geolocator`), dictat (`speech_to_text`), `image_picker`, `shared_preferences`.
- **i18n i tema:** `flutter_localizations` + `intl` amb ARB `ca`/`es`/`en` (`lib/l10n/`); tema clar/fosc a `AppTheme`.

## Ordres habituals

```bash
flutter pub get
flutter run -d <id>                                           # Android/iOS; `-d chrome --web-port 5000` per UI
flutter run -d chrome -t lib/main_admin.dart --web-port 7357  # web admin (vegeu docs/admin-web.md)
flutter gen-l10n                                              # OBLIGATORI en editar lib/l10n/*.arb
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test                                                  # o: flutter test test/features/<x>/<fitxer>_test.dart
flutter build apk --debug
```

## Arquitectura i codi

Detall a `docs/architecture.md`. Regles clau:

- Funcionalitats a `lib/features/<f>/`: `models/`, `repositories/` (contractes), `data/` (implementacions),
  `presentation/{screens,view_models,widgets,formatters}`.
- Injecta contractes de repositori per constructor. Cap dada de demostració ni petició HTTP als widgets.
- Models i contractes en Dart pur (sense Flutter ni JSON). ViewModels sense `BuildContext` ni widgets.
- `core/` no depèn de `features/` ni d'`app/`. Les funcionalitats no importen `app/`.
- No dupliquis estat de negoci entre pantalles: inscripcions (`EnrollmentViewModel`) i amistats
  (`FriendshipRepository`) comparteixen font única.
- **UI:** català per defecte amb ca/es/en des de `lib/l10n/` (`context.l10n` / `currentL10n`). Colors i
  estils només des de `lib/app/theme/app_theme.dart`. Sense vocabulari transaccional («comprar», «reservar»)
  ni publicitat: apuntar-se és una intenció d'assistir.
- Codi i identificadors en anglès; termes de domini segons `docs/glossary.md`. No incorporis paquets ni
  inventis contractes del backend sense necessitat confirmada.

## Verificació i documentació

- Canvis de Dart: `dart format`, `flutter gen-l10n` (si toques ARB), `flutter analyze` i proves de
  comportament (estats de càrrega, buit, error i interaccions; *fakes* sense xarxa).
- Documentació en català, una sola font (enllaça abans que copiar) i indexada a `docs/README.md`.
- Mai: accedir a la BD des de Flutter, posar claus/secrets al repo, `push --force`, commits a `master`/`develop`
  o llegir/mostrar fitxers `.env` o credencials locals.

Els fluxos repetibles són skills a `.agents/skills/`.
