# Web d'administració i moderació

El panell de moderació viu en aquest mateix repositori com una segona aplicació Flutter Web independent (`lib/main_admin.dart` → `lib/app/admin/` + `lib/features/admin/`). Comparteix `core/` (`ApiClient`, `LocaleController`, `ThemeModeController`), `AppTheme`, ARB i recursos de marca, però **no** importa `APropApp`, `AuthGate` ni `MainShell`.

## Accés i sessió

```text
main_admin → AdminBootstrap → AdminApp → AdminSessionScreen
                                                ↓
                                      AdminSessionViewModel
                                       ↙                 ↘
                           AdminAuthRepository     AdminAccessRepository
                           Firebase (`aprop-admin`)  GET /admin/me + Bearer
```

- **Aïllament:** inicialitza una app Firebase pròpia (`aprop-admin`) amb persistència `SESSION`, separada de la sessió web mòbil. Accepta correu/contrasenya i Google popup; no hi ha registre ni sincronització d'usuari mòbil.
- **Autorització al servidor:** l'accés només s'obre si `GET /admin/me` retorna un perfil complet amb `is-admin: true` i `account-state: Active`. El rol no es desa mai al navegador. En passar la pestanya a segon pla s'oculta el contingut i en tornar es revalida amb el servidor.
- **Gestió d'errors:** `401` (sessió invàlida o compte no registrat), `403` (sense permisos o compte no actiu, excepte el 403 propi d'auto-moderació R14/R15), `404/405/501/503` (servei no disponible) i errors de xarxa/JSON es tracten de manera diferenciada sense obrir el panell.

## Seccions del panell (`AdminShellScreen`)

Menú lateral en escriptori i calaix en amplades petites, amb `IndexedStack` i navegador independent per secció:

| Secció | Pantalla / ViewModel | Funcionalitat |
|---|---|---|
| **Alertes** | `AdminAlertsScreen`, `AdminImageScanViewModel` | Cua prioritària d'activitats no oficials pendents amb alertes de text o imatge (`flagged=true`) i segona cua d'«Imatges pendents» (`image-scanned=false`). |
| **Backlog** | `AdminBacklogScreen`, `AdminEventDetailsScreen` | Llistat paginat i filtrable d'activitats no oficials (`GET /admin/events/unofficial`), fitxa completa (`GET /admin/events/{id}`), aprovació (`POST …/approve`) i retirada amb motiu (`POST …/withdraw`), respectant R14 (no moderar activitats pròpies). |
| **Usuaris** | `AdminUsersScreen`, `AdminUserDetailsScreen` | Llistat/filtre d'usuaris (`GET /admin/users`), detall (`GET /admin/users/{id}`), desactivació (`POST …/deactivate`) i reactivació (`POST …/reactivate`), gestionant l'indicador `firebase-synced` i invalidant fitxes afectades del Backlog. |
| **Denúncies** | `AdminReportsScreen`, `AdminReportDetailsScreen` | Llistat paginat i filtrable (`GET /admin/reports`), detall (`GET /admin/reports/{id}`) i resolució (`POST …/resolve`) amb regles R14/R15 i reconciliació d'invalidacions amb Usuaris, Backlog i Alertes. |

Tots els adaptadors HTTP comparteixen `AdminModerationApi` (injecció de bearer, comprovació de vigència de sessió i errors tipats `AdminModerationFailure`).

## Alertes de text i classificador local d'imatges

- **Alertes de text:** el servidor envia el motiu, la puntuació i la data d'anàlisi a cada `AdminEvent`. `AdminTextModerationNotice` presenta aquesta informació a Alertes, Backlog i detall; el frontend no fa anàlisi de text.
- **Classificador local d'imatges (`tool/admin_image_scan/`):**
  - El panell incorpora un Web Worker amb **NSFWJS 4.4.0** i **TensorFlow.js 4.22.0** (model MobileNetV2 inclòs als fitxers compilats a `tool/admin_image_scan/dist/`, servits des del mateix origen).
  - La inferència s'executa localment en CPU al navegador (una imatge alhora, cancel·lable, sense enviar imatges a cap servei extern) mitjançant `dart:js_interop` (`admin_image_analyzer_web.dart`; a natiu usa un stub no disponible).
  - El pont descarrega la portada de manera anònima (sense cookies ni token de Firebase; el servidor d'imatges ha de permetre CORS anònim), la redueix a 224×224 i envia les cinc probabilitats (`Drawing`, `Hentai`, `Neutral`, `Porn`, `Sexy`) a `POST /admin/events/{id}/image-scan`. El llindar i el veredicte els decideix el servidor; cap probabilitat retira automàticament una activitat.
  - Les portades sense analitzar o amb alerta es mostren desenfocades per defecte amb un botó local «Mostrar/Ocultar».

## Execució i compilació

Execució en desenvolupament (cal `lib/firebase_options.dart` i que el backend permeti `http://localhost:7357` a CORS):

```bash
flutter run -d chrome -t lib/main_admin.dart --web-port 7357 \
  --dart-define=API_BASE_URL=http://localhost:8080
```

Nota: `flutter run` usa l'host HTML mòbil (`web/index.html`) i no inclou els scripts del classificador d'imatges. Per provar el panell complet amb el classificador, compila l'entrada independent:

```bash
sh tool/build_admin_web.sh --base-href=/admin/ --dart-define=API_BASE_URL=https://api-aprop.onrender.com
python3 -m http.server 8080 --directory build
```

`tool/build_admin_web.sh` genera `build/admin/`, aplica `web/admin_index.html` (sense scripts de Maps ni manifest mòbil) i hi copia `tool/admin_image_scan/dist/`.

Per reconstruir o provar el classificador local (Node `22.13.0`):

```bash
cd tool/admin_image_scan
npm ci --ignore-scripts
npm test && npm run build
npm run smoke
```

El desplegament de producció i el domini del panell estan pendents de decisió (`DP-097`, `TODO(confirmar)`).
