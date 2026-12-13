<div align="center">

# AProp! — Frontend (`frontend-aprop`)

**App mòbil Flutter per descobrir, planificar i compartir activitats culturals a Catalunya.**

Client d'AProp! sobre l'API REST [`api-aprop`](https://github.com/pes2627q1-22-gei-upc/api-aprop): agenda cultural oficial de la Generalitat (Dades Obertes), activitats d'usuaris, inscripcions, xat, amistats, XP i un assistent cultural amb IA. Inclou també la web d'administració i moderació.

<p>
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter 3.47" />
  <img src="https://img.shields.io/badge/Dart-3.13-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart 3.13" />
  <img src="https://img.shields.io/badge/Plataformes-Android%20%C2%B7%20iOS%20%C2%B7%20Web%20(dev%20%26%20admin)-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android, iOS i Web" />
  <img src="https://img.shields.io/badge/Firebase-Auth%20%26%20FCM-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase Auth & FCM" />
  <img src="https://img.shields.io/badge/Google%20Maps-SDK-4285F4?style=for-the-badge&logo=googlemaps&logoColor=white" alt="Google Maps" />
  <img src="https://img.shields.io/badge/i18n-ca%20%C2%B7%20es%20%C2%B7%20en-111827?style=for-the-badge" alt="Idiomes ca, es, en" />
  <img src="https://img.shields.io/badge/Arquitectura-MVVM-6BA539?style=for-the-badge" alt="MVVM" />
</p>

[Descripció](#-descripció) ·
[Funcionalitats](#-funcionalitats-principals) ·
[Stack](#-stack-tecnològic) ·
[Arquitectura](#-arquitectura) ·
[Instal·lació](#-instal·lació-i-posada-en-marxa) ·
[Configuració](#-configuració) ·
[Web admin](#-web-dadministració) ·
[Qualitat i CI](#-desenvolupament-i-qualitat) ·
[Documentació](#-documentació)

</div>

---

## 📖 Descripció

**AProp!** és la plataforma cultural de l'equip **FiveGuys** (PES, FIB–UPC). Aquest repositori conté el **client Flutter**: l'app mòbil (Android i iOS) i la web d'administració. El backend Go és un repositori a part ([`api-aprop`](https://github.com/pes2627q1-22-gei-upc/api-aprop)).

### Què resol

- 🔄 **Unifica fonts:** activitats oficials de la Generalitat, esdeveniments importats de Talaia (marcats com a «Extern») i activitats creades per les persones usuàries, en una sola llista, mapa i agenda.
- 🎯 **Descobriment personalitzat:** «Per a tu» i «Destacats», cerca paginada d'activitats i de persones, filtres per dates i categories, i test d'interessos.
- 💬 **Cicle social complet:** inscripcions («M'hi apunto»), agenda mensual, xat per a inscrits, valoracions, amistats, bloquejos, XP i insígnies.
- 🛡️ **Protecció:** accés amb Firebase, denúncies d'usuaris i activitats, gestió de comptes desactivats i panell de moderació.

> **Idioma de la UI:** català per defecte, amb castellà i anglès des dels fitxers ARB (`lib/l10n/`). El tema clar/fosc i els colors surten només de `lib/app/theme/app_theme.dart`.

---

## ✨ Funcionalitats principals

| Àmbit | Capacitats |
|---|---|
| 🏠 **Inici i descobriment** | Llista paginada amb «Carregar més», refresc arrossegant, filtres de dates i categories al servidor, cerca d'activitats i de persones, «Per a tu» / «Destacats». |
| 🗺️ **Mapa** | Pestanya a pantalla completa amb Google Maps, marcadors per a activitats oficials, d'usuaris, d'amistats i externes, agrupats quan són a prop, i targeta amb «Veure activitat». |
| 📅 **Agenda i inscripcions** | Calendari mensual dels teus plans, inscripció/baixa compartida entre llista, fitxa i agenda, «Com va anar?» i exportació a Google Calendar. |
| ➕ **Crear activitat** | Formulari amb categoria, data i hora, municipi, preu opcional i imatge de portada; la persona creadora hi queda apuntada. |
| 🤖 **Assistent cultural** | Xat a pantalla completa que recomana activitats reals del catàleg i obre la fitxa compartida. |
| 💬 **Xat d'activitat** | Missatges entre les persones apuntades, amb refresc periòdic i paginació. |
| 👥 **Perfil i social** | Perfil propi i públic, edició amb avatar, amistats (sol·licituds, acceptar/rebutjar/eliminar), bloquejos, plans fets, historial d'XP, nivells i insígnies. |
| 🔔 **Avisos i push** | Bústia amb filtres, preferències per tipus d'avís i notificacions push (FCM, només Android). |
| 🛡️ **Moderació** | Denunciar usuaris i activitats a l'app; web admin amb denúncies, activitats no oficials, usuaris i alertes de text i d'imatge. |

> Les funcionalitats que encara depenen del backend o treballen amb dades de demostració estan marcades a la documentació de cada funcionalitat i al registre de decisions pendents ([`docs/decisions-pendents.md`](docs/decisions-pendents.md)).

---

## 🧰 Stack tecnològic

| Capa | Tecnologia | Ús al projecte |
|---|---|---|
| **Framework** | Flutter `3.47` · Dart `^3.13` | Una sola base de codi per a Android, iOS i la web (desenvolupament i admin). |
| **Estat i arquitectura** | MVVM amb `ChangeNotifier` | Sense gestor d'estat extern; ViewModels desacoblats de `BuildContext`. |
| **Xarxa** | `http` | Adaptadors HTTP per funcionalitat contra l'API REST. |
| **Autenticació i push** | `firebase_core`, `firebase_auth`, `firebase_messaging`, `google_sign_in` | Correu i Google a Android i web; push FCM a Android. |
| **Mapes i ubicació** | `google_maps_flutter`, `geolocator` | Mapa d'activitats i selector de lloc en crear una activitat. |
| **Altres** | `image_picker`, `url_launcher`, `shared_preferences`, `intl` | Avatar i cartells, enllaços externs, preferències locals i traduccions. |
| **Proves i qualitat** | `flutter_test`, `integration_test`, `flutter_lints` | Proves unitàries, de widget i de fum a Android. |
| **CI/CD** | GitHub Actions · SonarQube Cloud | Format, l10n, anàlisi, proves amb cobertura, builds Android i web. |

---

## 🏗️ Arquitectura

El client s'organitza **per funcionalitats** i amb **MVVM**. Cada funcionalitat separa models, contractes de repositori, implementacions i presentació; els contractes s'injecten per constructor i mai hi ha dades de demostració ni peticions HTTP als widgets. El detall és a [`docs/architecture.md`](docs/architecture.md).

```mermaid
flowchart LR
  subgraph Presentation["presentation/ (per funcionalitat)"]
    SCR["Screens i widgets"]
    VM["ViewModels (ChangeNotifier)"]
  end

  subgraph Domain["Domini (sense Flutter)"]
    MOD["models/"]
    REPO["repositories/ (contractes)"]
  end

  subgraph Data["data/"]
    HTTP["Repositoris HTTP"]
    DEMO["Repositoris Demo"]
  end

  subgraph Ext["Serveis externs"]
    API["api-aprop (REST)"]
    FB["Firebase Auth & FCM"]
    GM["Google Maps"]
  end

  SCR --> VM --> REPO
  REPO -.implementat per.-> HTTP
  REPO -.implementat per.-> DEMO
  VM --> MOD
  HTTP -->|HTTPS / JSON| API
  HTTP --> FB
  SCR --> GM
```

Regles principals:

- `core/` només conté elements compartits i no depèn de `features/` ni d'`app/`; les funcionalitats no importen `app/`.
- `lib/main.dart` tria els adaptadors (HTTP, Firebase o Demo) i `lib/app/aprop_app.dart` els passa a la navegació.
- Una única font d'inscripcions compartida per llista, fitxa i agenda; no es duplica estat de negoci entre pantalles.
- Codi i identificadors en anglès; el vocabulari del domini segueix [`docs/ai/70-glossari.md`](docs/ai/70-glossari.md).

### Flux d'accés

`AuthGate` decideix què es mostra: `LoginScreen` sense sessió, `VerifyEmailScreen` si el correu no està verificat i `MainShell` (barra inferior: Inici, Agenda, Mapa, Avisos i Perfil, cadascuna amb el seu navegador) quan tot és correcte.

---

## 📁 Estructura del projecte

```text
frontend-aprop/
├── lib/
│   ├── main.dart                  # Arrencada de l'app i triatge d'adaptadors (HTTP / Firebase / Demo)
│   ├── main_admin.dart            # Arrencada de la web d'administració
│   ├── firebase_options.dart      # Generat per flutterfire (no es versiona)
│   ├── app/                       # AProp! app, navegació (AuthGate, MainShell) i tema
│   ├── core/                      # Config, xarxa, auth, formatadors, validació, l10n, widgets compartits
│   ├── l10n/                      # ARB ca/es/en i codi generat per gen-l10n
│   └── features/
│       ├── activities/            # Llista, fitxa, mapa, filtres, descobriment, crear activitat
│       ├── activity_chat/         # Xat de l'activitat
│       ├── agenda/                # Calendari i exportació a Google Calendar
│       ├── assistant/             # Assistent cultural
│       ├── attendance/            # «Com va anar?»
│       ├── auth/                  # Accés, registre i sessió
│       ├── interest_test/         # Test d'interessos
│       ├── notifications/         # Bústia d'Avisos
│       ├── profile/               # Perfil, amistats, bloquejos, XP i Configuració
│       ├── push/                  # Registre de dispositius i notificacions push
│       ├── ratings/               # Valoracions
│       ├── reports/               # Denúncies d'usuaris i activitats
│       └── admin/                 # Web d'administració i moderació
│           (cada funcionalitat: models/ · repositories/ · data/ · presentation/{screens,view_models,widgets})
├── test/                          # Proves per capa: app/, core/ i features/
├── integration_test/              # Prova de fum a Android (app_smoke_test.dart)
├── assets/                        # images/, branding/ i icons/
├── android/ · ios/ · web/         # Projectes de plataforma
├── docs/                          # Arquitectura, guies per funcionalitat, DP-NNN i docs/ai/
├── .github/workflows/ci.yml       # Pipeline de CI
├── sonar-project.properties       # Configuració de SonarQube Cloud
├── l10n.yaml                      # Configuració de gen-l10n
└── AGENTS.md                      # Convencions per als assistents de codi
```

Fitxers `.gitkeep` conserven carpetes inicials buides fins que tenen codi real.

---

## 🚀 Instal·lació i posada en marxa

### Prerequisits

- **Flutter `3.47`** (canal estable) amb **Dart `^3.13`** · executa `flutter doctor` per validar l'entorn.
- **Android Studio / SDK d'Android** (i **Xcode** per a iOS) per executar en un dispositiu o emulador.
- **Accés al projecte de Firebase** per generar els fitxers de configuració locals.
- *(Opcional)* **Node.js** i `firebase-tools` per instal·lar `flutterfire_cli`.

### 1. Clona el repositori i instal·la les dependències

```bash
git clone git@github.com:pes2627q1-22-gei-upc/frontend-aprop.git
cd frontend-aprop
flutter pub get
```

### 2. Genera la configuració local de Firebase

Sense `lib/firebase_options.dart` i `android/app/google-services.json` l'app **no compila**. Contenen la clau d'API, per això no es versionen (DP-004):

```bash
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure --project=aprop-919ec --platforms=android,web --android-package-name=cat.fiveguys.aprop
```

Els passos complets (accés, `firebase login` i empremta SHA-1 per a l'accés amb Google) són a [`docs/firebase-auth.md`](docs/firebase-auth.md).

### 3. Executa l'app

```bash
flutter devices
flutter run -d ID_DEL_DISPOSITIU        # Android o iOS
flutter run -d chrome                   # només per revisar la UI ràpidament
```

Android i iOS són els objectius mòbils; la web és una eina de desenvolupament i no substitueix la comprovació en mòbil. A iOS també s'utilitza Firebase, amb la configuració local de la [guia iOS](docs/ios-build.md). A les proves injectades amb `DemoAuthRepository`, l'accés és de demostració en memòria (`laiasoler` o `laia@aprop.cat`, contrasenya `Aprop2026!`; compte fictici, no és una credencial de Firebase).

### 4. Compila

```bash
flutter build apk --debug               # mateixa comprovació que la CI
flutter build apk --release
flutter build web
```

---

## ⚙️ Configuració

| Element | Per defecte / on es configura | Descripció |
|---|---|---|
| `API_BASE_URL` | `https://api-aprop.onrender.com` | URL del backend. Es sobreescriu amb `--dart-define`; el timeout de connexió és de 60 s per absorbir l'arrencada en fred de Render. |
| `lib/firebase_options.dart` · `android/app/google-services.json` | Generats amb `flutterfire configure` | Configuració de Firebase (no es versionen). |
| `MAPS_API_KEY` | `android/local.properties` | Clau de Google Maps per a Android. Sense clau el mapa surt en gris. |
| `APROP_MAPS_WEB_KEY` | `web/maps_key.js` (copia de `web/maps_key.example.js`) | Clau de Google Maps per a la web; executa amb `--web-port 5000`. |

Exemple per apuntar l'app a un backend local des d'un emulador Android:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

> 🔒 Mai no s'han de versionar claus, `.env` ni fitxers de configuració de Firebase. Vegeu [`docs/google-maps.md`](docs/google-maps.md) per crear i restringir les claus de Maps.

---

## 🖥️ Web d'administració

El panell de moderació viu en aquest mateix repositori (Flutter Web, MVVM) amb el seu propi punt d'entrada, `lib/main_admin.dart`, i no comparteix la navegació de l'app mòbil. Cobreix denúncies, activitats no oficials i retirades, usuaris i alertes de text i d'imatge. L'ordre exacta d'execució i la configuració són a [`docs/admin-web.md`](docs/admin-web.md); els fluxos, a [`docs/admin-reports.md`](docs/admin-reports.md), [`docs/admin-users.md`](docs/admin-users.md), [`docs/admin-text-alerts.md`](docs/admin-text-alerts.md) i [`docs/admin-image-alerts.md`](docs/admin-image-alerts.md).

---

## 🧪 Desenvolupament i qualitat

### Format, anàlisi i proves

```bash
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test                                              # tota la suite
flutter test test/features/<funcionalitat>/<fitxer>_test.dart   # una sola prova
flutter test --coverage                                   # genera coverage/lcov.info
```

Les proves verifiquen comportaments (estats de càrrega, buit i error, i interaccions), no detalls interns. La prova de fum d'Android és a `integration_test/app_smoke_test.dart`.

### Traduccions (l10n)

Els textos viuen a `lib/l10n/app_ca.arb`, `app_es.arb` i `app_en.arb`. Després de canviar-los, regenera el codi i comprova que els tres fitxers tenen les mateixes claus:

```bash
flutter gen-l10n
```

### Pipeline de CI

El flux [`.github/workflows/ci.yml`](.github/workflows/ci.yml) s'executa en PR i en push cap a `develop` i `master`:

| Treball | Què fa |
|---|---|
| **Format, l10n & Analyze** | `dart format`, `flutter gen-l10n` sense diferències, claus ARB sincronitzades i `flutter analyze`. |
| **Tests & Coverage** | `flutter test --coverage` i resum de cobertura (sense l10n generat ni `firebase_options.dart`). |
| **SonarQube Cloud** | Anàlisi estàtica amb la cobertura del treball anterior (no s'executa en PR de forks). |
| **Build Android APK** | `flutter build apk --debug` (i `--release` en push i execució manual). |
| **Build Web** | `flutter build web`. |
| **Android Integration Smoke Test** | `integration_test` en emulador; en PR només amb l'etiqueta `run-e2e`. |

La CI escriu fitxers de Firebase de mostra, sense claus reals, perquè les proves i els builds no es connectin a Firebase.

---

## 🤝 Contribució

- **Flux Git (Gitflow):** `master` i `develop` estan protegides. Treballa en `feature/<nom>` des de `develop` (o `hotfix/<nom>` des de `master`) i obre la PR cap a `develop`, amb **almenys una revisió** d'algú que no l'ha implementada i CI en verd.
- **Commits:** `Tasca #<ID> <Títol de la tasca>: <descripció concisa>` (o `Issue #<ID> ...`), amb el número real de Taiga.
- **PR:** segueix [la plantilla](.github/pull_request_template.md): explica què funciona amb dades de demostració i quina integració continua pendent.
- **Prohibit:** `push --force`, commits directes a `master`/`develop` i versionar `.env` o claus.
- **Decisions pendents:** si fas un canvi sense estar-ne segur, registra'l a [`docs/decisions-pendents.md`](docs/decisions-pendents.md) (DP-NNN) i marca el codi amb `TODO(DP-NNN)`.

---

## 📚 Documentació

| Document | Contingut |
|---|---|
| [`docs/architecture.md`](docs/architecture.md) | Arquitectura detallada, responsabilitats per carpeta i fluxos de dades. |
| [`docs/decisions-pendents.md`](docs/decisions-pendents.md) | Registre de decisions pendents (`DP-NNN`). |
| [`docs/firebase-auth.md`](docs/firebase-auth.md) · [`docs/google-maps.md`](docs/google-maps.md) | Configuració local de Firebase i de les claus de Google Maps. |
| [`docs/push-notifications.md`](docs/push-notifications.md) | Notificacions push (només Android). |
| [`docs/admin-web.md`](docs/admin-web.md) | Web d'administració. |
| [`docs/ai/`](docs/ai/README.md) | Resum del projecte, requisits, model de domini, API, mockups, glossari i metodologia. |
| [`AGENTS.md`](AGENTS.md) | Convencions de desenvolupament i límits per als assistents de codi. |

**Guies per funcionalitat:** [llista](docs/inici-list-backend.md) · [filtres](docs/activity-filters.md) · [filtres al servidor](docs/inici-server-filters.md) · [mapa](docs/inici-map.md) · [fitxa](docs/activity-details.md) · [inscripcions](docs/event-enrollment.md) · [agenda](docs/calendar.md) · [crear activitat](docs/create-activity.md) · [descobriment](docs/discovery.md) · [descobriment al backend](docs/discovery-backend.md) · [Talaia](docs/talaia-events.md) · [xat d'activitat](docs/activity-chat.md) · [Avisos](docs/notifications.md) · [Avisos al backend](docs/notifications-backend.md) · [preferències d'avisos](docs/notification-settings.md) · [recomanacions](docs/recommendation-notifications.md) · [perfil](docs/profile.md) · [perfil al backend](docs/profile-backend.md) · [historial d'XP](docs/xp-history.md) · [visibilitat dels plans](docs/plan-visibility.md) · [cerca de persones](docs/user-search.md) · [sol·licituds d'amistat](docs/friend-requests.md) · [eliminar amistat](docs/remove-friend.md) · [bloqueig](docs/user-blocking.md) · [denúncies](docs/report-content.md) · [activitats retirades](docs/withdrawn-activities.md) · [compte desactivat](docs/deactivated-account.md) · [guia de marca](docs/branding.md).

---

## 📄 Context del projecte

Projecte acadèmic desenvolupat per l'equip **FiveGuys** dins l'assignatura **Projecte d'Enginyeria del Software (PES)** de la **Facultat d'Informàtica de Barcelona (FIB–UPC)**. El repositori no inclou un fitxer `LICENSE` separat.
