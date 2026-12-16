<div align="center">

# AProp! — Frontend (`frontend-aprop`)

**App mòbil Flutter per descobrir, planificar i compartir activitats culturals a Catalunya.**

Client d'AProp! sobre l'API REST [`api-aprop`](https://github.com/pes2627q1-22-gei-upc/api-aprop): agenda cultural oficial de la Generalitat (Dades Obertes), esdeveniments de Talaia, activitats d'usuaris, inscripcions, xat, amistats, XP i assistent cultural amb IA (text i veu). Inclou també la web d'administració i moderació.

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
[Web admin](#-web-dadministració) ·
[Qualitat i CI](#-desenvolupament-i-qualitat) ·
[Documentació](#-documentació)

</div>

---

## 📖 Descripció

**AProp!** és la plataforma cultural de l'equip **FiveGuys** (PES, FIB–UPC). Aquest repositori conté el **client Flutter**: l'app mòbil (Android i iOS) i la web d'administració. El backend Go és a [`api-aprop`](https://github.com/pes2627q1-22-gei-upc/api-aprop).

- **Fonts unificades:** activitats oficials de la Generalitat, esdeveniments astronòmics importats de Talaia («Extern») i activitats creades per usuaris.
- **Descobriment i cerca:** «Per a tu», «Destacats», mapa interactiu amb filtres (dates, categories i municipis), cerca d'activitats i de persones, i test d'interessos.
- **Cicle social i gamificació:** inscripcions («M'hi apunto»), agenda mensual, exportació i sincronització amb Google Calendar, xat per activitat, assistència, valoracions, amistats, bloquejos, XP i insígnies.
- **Protecció i moderació:** accés amb Firebase, denúncies, comptes desactivats i panell web de moderació amb alertes de text i classificador local d'imatges.

> **Idioma i tema:** UI en català per defecte (`ca`, `es`, `en` a `lib/l10n/`). Tema clar i fosc centralitzats a `lib/app/theme/app_theme.dart`.

---

## ✨ Funcionalitats principals

| Àmbit | Capacitats |
|---|---|
| 🏠 **Inici i descobriment** | «Per a tu» i «Destacats», cerca paginada d'activitats i de persones, test d'interessos. |
| 🗺️ **Mapa i filtres** | Mapa a pantalla completa amb Google Maps, 4 tipus de marcadors agrupats, ubicació i filtres per dates, categories i municipis (amb llista paginada alternativa). |
| 📅 **Agenda i inscripcions** | Calendari mensual compartit, inscripció/baixa, confirmació d'assistència («Com va anar?»), valoracions i exportació/sincronització amb Google Calendar. |
| ➕ **Crear i editar activitat** | Formulari amb categoria, data/hora, ubicació al mapa, preu opcional i portada; edició i cancel·lació d'activitats pròpies. |
| 🤖 **Assistent cultural** | Xat a pantalla completa (text i dictat per veu), suggeriments, targetes d'activitats amb inscripció directa i valoració de respostes. |
| 💬 **Xat d'activitat** | Missatges paginats entre les persones apuntades amb refresc periòdic. |
| 👥 **Perfil i social** | Perfil propi i públic, edició amb avatar, amistats, bloquejos, historial d'XP, nivells/insígnies i Configuració (idioma, tema, privacitat i avisos). |
| 🔔 **Avisos i push** | Bústia amb filtres, accions d'amistat, preferències per tipus i dies d'antelació, i notificacions push FCM (Android). |
| 🛡️ **Moderació** | Denúncies a l'app; web admin (`lib/main_admin.dart`) amb Alertes, Backlog, Usuaris i Denúncies. |

Detall a [`docs/features.md`](docs/features.md) i [`docs/admin-web.md`](docs/admin-web.md).

---

## 🧰 Stack tecnològic

| Capa | Tecnologia | Ús al projecte |
|---|---|---|
| **Framework** | Flutter `3.47` · Dart `^3.13` | App mòbil (Android/iOS) i web (desenvolupament i admin). |
| **Arquitectura** | MVVM amb `ChangeNotifier` | Sense gestor d'estat extern; ViewModels desacoblats de `BuildContext`. |
| **Xarxa** | `http` | `ApiClient` centralitzat (Bearer, `lang`, timeout 60 s, multipart) i adaptadors `Http*` / `Demo*`. |
| **Autenticació i push** | `firebase_core`, `firebase_auth`, `firebase_messaging`, `google_sign_in` | Correu i Google (Android/iOS/web); push FCM a Android. |
| **Mapes i ubicació** | `google_maps_flutter`, `geolocator` | Mapa d'activitats, agrupació de marcadors i selector d'ubicació. |
| **Veu i mitjans** | `speech_to_text`, `image_picker`, `url_launcher`, `shared_preferences`, `intl`, `crypto` | Dictat de l'assistent, avatars/portades, enllaços, preferències locals i l10n. |
| **Classificador admin** | NSFWJS + TensorFlow.js (`tool/admin_image_scan/`) | Inferència local d'imatges en Web Worker per al panell admin. |
| **Qualitat i CI** | `flutter_test`, `integration_test`, `flutter_lints`, GitHub Actions, SonarQube Cloud | Format, l10n, anàlisi, proves amb cobertura, builds Android/Web i prova de fum. |

---

## 🏗️ Arquitectura

El client s'organitza **per funcionalitats** (`lib/features/<f>/`) amb **MVVM**. Cada funcionalitat separa `models/`, `repositories/` (contractes en Dart pur), `data/` (adaptadors HTTP/Firebase/Demo) i `presentation/` (`screens/`, `view_models/`, `widgets/`, `formatters/`).

```text
lib/
├── main.dart                  # Arrencada mòbil (HTTP/Firebase o Demo)
├── main_admin.dart            # Arrencada de la web d'administració
├── app/                       # APropApp, navegació (AuthGate, MainShell), admin/ i AppTheme
├── core/                      # ApiConfig, ApiClient, l10n, tema, validació, exportació, widgets
├── l10n/                      # ARB ca/es/en i codi generat per flutter gen-l10n
└── features/                  # activities, activity_chat, admin, agenda, assistant, attendance,
                               # auth, interest_test, notifications, profile, push, ratings, reports
```

El detall complet de capes, fluxos i regles de dependència és a [`docs/architecture.md`](docs/architecture.md).

---

## 🚀 Instal·lació i posada en marxa

```bash
git clone git@github.com:pes2627q1-22-gei-upc/frontend-aprop.git
cd frontend-aprop
flutter pub get
```

1. **Firebase local (obligatori per compilar):** genera `lib/firebase_options.dart`, `android/app/google-services.json` i (per a iOS) `ios/Runner/GoogleService-Info.plist` amb `flutterfire configure` (passos i SHA-1 a [`docs/auth.md`](docs/auth.md)).
2. **Claus de Google Maps (opcionals per arrencar, necessàries per veure el mapa):** configura `MAPS_API_KEY` a `android/local.properties`, `web/maps_key.js` o `ios/Flutter/Maps.xcconfig` ([`docs/setup-and-ci.md`](docs/setup-and-ci.md)).
3. **Executa o compila:**

```bash
flutter run -d <ID_DISPOSITIU>                                        # Android o iOS
flutter run -d <ID_DISPOSITIU> --dart-define=API_BASE_URL=http://10.0.2.2:8080
flutter run -d chrome --web-port 5000                                 # revisió ràpida de UI
flutter build apk --debug
```

Per defecte `API_BASE_URL` apunta a `https://api-aprop.onrender.com` (vegeu [`docs/api-consumption.md`](docs/api-consumption.md)). Mai versionis claus, `.env` ni fitxers de Firebase.

---

## 🖥️ Web d'administració

El panell de moderació s'arrenca amb `lib/main_admin.dart` i es compila de forma independent a `build/admin/` amb `sh tool/build_admin_web.sh`. Cobreix Alertes (text i classificador local d'imatges), Backlog, Usuaris i Denúncies, amb autorització verificada contra `GET /admin/me`. Vegeu [`docs/admin-web.md`](docs/admin-web.md).

---

## 🧪 Desenvolupament i qualitat

```bash
flutter gen-l10n                                                      # en canviar lib/l10n/*.arb
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test                                                          # o: flutter test --coverage
python3 -m unittest discover -s tool -p 'test_build_ios.py' -v
```

El pipeline [`.github/workflows/ci.yml`](.github/workflows/ci.yml) executa 7 treballs: **Format, l10n & Analyze**, **Tests & Coverage**, **SonarQube Cloud**, **Build Android APK**, **Build Web** (app + admin), **Admin local image classifier** (unit + Playwright) i **Android Integration Smoke Test** (`integration_test/app_smoke_test.dart`). Detall a [`docs/setup-and-ci.md`](docs/setup-and-ci.md).

---

## 🤝 Contribució

- **Gitflow:** `master` i `develop` estan protegides. Treballa en `feature/<nom>` des de `develop` (o `hotfix/<nom>` des de `master`) i obre PR cap a `develop` amb ≥ 1 revisió i CI verda.
- **Commits:** `Tasca #<ID> <Títol>: <descripció concisa>`. Segueix [la plantilla de PR](.github/pull_request_template.md).
- **Decisions pendents:** registra qualsevol supòsit sense confirmar a [`docs/decisions-pendents.md`](docs/decisions-pendents.md) (`DP-NNN`) i marca el codi amb `TODO(DP-NNN)`.

---

## 📚 Documentació

L'índex complet és a [`docs/README.md`](docs/README.md):

- [`docs/architecture.md`](docs/architecture.md) — Arquitectura MVVM, composició, regles, tema i proves.
- [`docs/features.md`](docs/features.md) — Funcionalitats de l'app mòbil.
- [`docs/admin-web.md`](docs/admin-web.md) — Panell web d'administració i classificador d'imatges.
- [`docs/api-consumption.md`](docs/api-consumption.md) — `ApiClient` i endpoints consumits.
- [`docs/auth.md`](docs/auth.md) — Firebase Auth, `AuthGate` i compte desactivat.
- [`docs/notifications-and-push.md`](docs/notifications-and-push.md) — Bústia d'Avisos, preferències i push FCM.
- [`docs/setup-and-ci.md`](docs/setup-and-ci.md) — Configuració, Google Maps, iOS, l10n i CI.
- [`docs/requirements.md`](docs/requirements.md) · [`docs/glossary.md`](docs/glossary.md) · [`docs/decisions/`](docs/decisions/) · [`docs/decisions-pendents.md`](docs/decisions-pendents.md).
- [`AGENTS.md`](AGENTS.md) — Convencions i límits per als assistents de codi.

---

## 📄 Context del projecte

Projecte acadèmic desenvolupat per l'equip **FiveGuys** dins l'assignatura **Projecte d'Enginyeria del Software (PES)** de la **Facultat d'Informàtica de Barcelona (FIB–UPC)**. El repositori no inclou un fitxer `LICENSE` separat.
