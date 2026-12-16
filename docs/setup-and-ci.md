# Configuració, compilació i CI

Guia d'entorn local, claus de mapes, compilació per plataforma i pipeline de CI de `frontend-aprop`. Per a Firebase Auth, vegeu [auth.md](auth.md); per a la web d'administració, [admin-web.md](admin-web.md).

## Prerequisits i posada en marxa

- **Flutter `3.47.x`** (canal estable) i **Dart `^3.13.0`** (`flutter doctor`).
- **Android:** Android Studio / SDK d'Android i **Java 17**.
- **iOS (només macOS):** Xcode, SDK d'iOS i **CocoaPods**.
- **Firebase:** fitxers locals generats amb `flutterfire configure` ([auth.md](auth.md#configuració-local-de-firebase)).
- *(Opcional)* **Node.js `22.13.0`** només si cal reconstruir el classificador d'imatges de la web admin (`tool/admin_image_scan/`).

```bash
flutter pub get
flutter run -d <id>                                            # Android o iOS
flutter run -d <id> --dart-define=API_BASE_URL=http://10.0.2.2:8080  # backend local (emulador Android)
flutter run -d chrome --web-port 5000                          # revisió ràpida de UI
```

Per defecte `API_BASE_URL` apunta a `https://api-aprop.onrender.com` (timeout de 60 s). Passar `--dart-define=API_BASE_URL=` activa els repositoris `Demo*`.

## Claus de Google Maps

Atenció: Firebase/Auth és al projecte Google Cloud `aprop-919ec`, mentre que **Google Maps** és al projecte `aprop-fiveguys` (`natural-client-512213-k8`). Sense clau l'app funciona igual, però el mapa no es pot renderitzar (mostra fons gris o la llista alternativa). **Mai versionis cap clau.**

| Plataforma | On es configura (ignorat per Git) | Restriccions i notes |
|---|---|---|
| **Android** | `android/local.properties` → `MAPS_API_KEY=<clau>` | Maps SDK for Android, restringida a `cat.fiveguys.aprop` + SHA-1 (`cd android && ./gradlew signingReport`). Cal reiniciar `flutter run` (no n'hi ha prou amb *hot reload*). |
| **Web (Chrome)** | Copia `web/maps_key.example.js` a `web/maps_key.js` → `window.APROP_MAPS_WEB_KEY = '<clau>';` | Maps JavaScript API, restringida a `http://localhost:5000/*`. Executa sempre amb `--web-port 5000`. `web/index.html` carrega `@googlemaps/markerclusterer` `2.5.3`. |
| **iOS** | Copia `ios/Flutter/Maps.example.xcconfig` a `ios/Flutter/Maps.xcconfig` → `GOOGLE_MAPS_API_KEY=<clau>` | Maps SDK for iOS, restringida al bundle `cat.fiveguys.aprop`. `Info.plist` la passa a `AppDelegate` (`GMSServices`). |

## Compilació per plataforma

### Android i Web

```bash
flutter build apk --debug          # mateixa comprovació que la CI
flutter build apk --release
flutter build web
sh tool/build_admin_web.sh         # genera build/admin/ (vegeu admin-web.md)
```

### iOS (`ios/`, `tool/build_ios.sh`)

- Identificador `cat.fiveguys.aprop`, nom `AProp!`, deployment target **iOS 15**.
- Utilitza **CocoaPods** (`pubspec.yaml` fixa `enable-swift-package-manager: false` per compatibilitat amb Google Maps, Firebase i Google Sign-In).
- Després de generar `ios/Runner/GoogleService-Info.plist` amb `flutterfire configure`, executa:

  ```bash
  python3 tool/configure_ios_firebase.py
  ```

  Això valida el bundle i deriva `ios/Flutter/Firebase.xcconfig` (ignorat per Git).
- Per a la signatura local, copia `ios/Flutter/Signing.example.xcconfig` a `ios/Flutter/Signing.xcconfig` (ignorat per Git) i configura l'equip a Xcode (`open ios/Runner.xcworkspace`).
- Ordres d'empaquetat (només exportació local; mai puja a Apple):

  ```bash
  sh tool/build_ios.sh check
  sh tool/build_ios.sh archive                                  # diagnòstic sense signar
  sh tool/build_ios.sh ipa /camí/absolut/ExportOptions.plist    # genera build/ios/ipa/aprop.ipa
  ```

- L'estat de validació en dispositiu físic i la distribució iOS es segueixen a `DP-109` (`TODO(confirmar)` si s'habilita compte Apple Developer de distribució).

## Traduccions (`lib/l10n/`)

Els textos de la UI viuen a `lib/l10n/app_ca.arb` (plantilla), `app_es.arb` i `app_en.arb` (`l10n.yaml`). Després d'editar-los:

```bash
flutter gen-l10n
```

La CI comprova que els tres fitxers ARB tinguin exactament les mateixes claus i que `lib/l10n/` estigui regenerat i al dia.

## Verificació local

```bash
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
flutter test --coverage
python3 -m unittest discover -s tool -p 'test_build_ios.py' -v
```

Per a la prova de fum en emulador Android:

```bash
flutter test integration_test/app_smoke_test.dart
```

## Pipeline de CI (`.github/workflows/ci.yml`)

S'executa en `pull_request` i `push` cap a `develop` i `master`, i manualment (`workflow_dispatch`). Els treballs escriuen fitxers placeholder de Firebase (sense claus reals) per analitzar, provar i compilar sense connectar-se a Firebase.

| Treball | Què comprova |
|---|---|
| **Format, l10n & Analyze** (`lint`) | `flutter pub get --enforce-lockfile`, `dart format` (`lib`, `test`, `integration_test`), `tool/test_build_ios.py`, `flutter gen-l10n` + sincronització de claus ARB i `flutter analyze`. |
| **Tests & Coverage** (`test`) | `flutter test --coverage`, resum de cobertura (excloent `lib/l10n/app_localizations*.dart` i `lib/firebase_options.dart`) i pujada de `lcov.info`. |
| **SonarQube Cloud** (`sonarcloud`) | Anàlisi estàtica amb `lcov.info` i cobertura Python de `tool/test_build_ios.py` (`tool/coverage.ini`). No s'executa en PR de forks externs. |
| **Build Android APK** (`build-android`) | `flutter build apk --debug` (i `--release` en `push` o `workflow_dispatch`). |
| **Build Web** (`build-web`) | `flutter build web --no-pub` i `sh tool/build_admin_web.sh --no-pub`. |
| **Admin local image classifier** (`admin-image-classifier`) | Compila l'adaptador Dart a JS, executa `npm ci --ignore-scripts`, `npm test`, `npm run build`, verifica que `tool/admin_image_scan/dist` és reproduïble i passa la prova *smoke* amb Playwright/Chromium. |
| **Android Integration Smoke Test** (`integration-android`) | Executa `integration_test/app_smoke_test.dart` en emulador Android API 34; en PR només si porta l'etiqueta `run-e2e` (sempre en `push` a `develop`/`master` o manual). |
