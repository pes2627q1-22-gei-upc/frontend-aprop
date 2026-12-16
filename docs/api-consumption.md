# Consum de l'API (`api-aprop`)

El client Flutter es comunica exclusivament per HTTP/JSON amb l'API REST [`api-aprop`](https://github.com/pes2627q1-22-gei-upc/api-aprop). El contracte autoritatiu és `api/openapi.yaml` al repositori del backend.

## Configuració i transport

- **`ApiConfig` (`lib/core/config/api_config.dart`):**
  - `API_BASE_URL` (passat amb `--dart-define`): per defecte `https://api-aprop.onrender.com`.
  - `connectTimeout`: **60 segons** per absorbir l'arrencada en fred de Render Free.
  - Si `API_BASE_URL` es passa buit (`--dart-define=API_BASE_URL=`), `main.dart` no crea `ApiClient` i `AuthGate` arrenca amb els repositoris `Demo*` en memòria (l'autenticació continua usant Firebase a Android/iOS/web amb `DemoUserSyncRepository`).
- **`ApiClient` (`lib/core/network/api_client.dart`):**
  - Injecta `Accept: application/json`, `Content-Type: application/json` (quan hi ha cos) i `Authorization: Bearer <Firebase ID token>`.
  - Afegeix automàticament `?lang=<ca|es|en>` a les lectures `GET` de camins traduïbles (`events`, `events/*`, `users/{id}/(events|created-events|attended)`, `preferences/test`, `notifications`, `notifications/*`).
  - **Àmbit de sessió (`ApiRequestContext`):** captura bearer + *scope* opac abans de peticions encadenades; si canvia el compte en vol, llança `ApiException(401)` abans d'aplicar la resposta.
  - **Memòria cau de `GET /users/me` (`getOwnProfile`):** reutilitza la resposta durant **30 segons** dins del mateix *scope* i bearer, coalesceix peticions concurrents i s'invalida en escriure a `users/me` o `users/me/avatar`.
  - **Detecció de compte desactivat:** observa respostes `403` autenticades amb `{"error": "account deactivated"}` (`TODO(DP-102)`) i notifica el callback injectat per `main.dart` per tancar la sessió.
  - **Pujades multipart (`postMultipart`):** usada per a portades d'activitats i avatars, amb comprovació opcional de mida màxima del cos.
  - **Errors:** descodifica `{"error": "..."}` en `ApiException` (amb `statusCode`, `isTimeout` i `isNetworkError`).
- **Convenció JSON:** totes les claus del protocol van en **kebab-case** (`start-date`, `is-admin`, `plans-visible`, `allowed-notif-types`, `by-voice`, etc.).

## Endpoints consumits per domini

Verificat contra `lib/features/*/data/http_*.dart`:

| Domini | Endpoints | Adaptador |
|---|---|---|
| **Autenticació i sincronització** | `POST /auth/sync`, `PATCH /users/me`, `DELETE /users/me` | `HttpUserSyncRepository` |
| **Activitats i catàleg** | `GET /events`, `GET /events/{id}`, `POST /events`, `PUT /events/{id}`, `POST /events/{id}/cancel`, `POST /events/{id}/image`, `GET /categories` | `HttpActivityRepository` |
| **Mapa** | `GET /events/map`, `GET /events/{id}` | `HttpActivityMapRepository` |
| **Descobriment i cerca** | `GET /preferences`, `GET /events/recommended`, `GET /events/popular`, `GET /events/search` | `HttpDiscoveryRepository` |
| **Inscripcions i agenda** | `POST /events/{id}/signup`, `DELETE /events/{id}/signup`, `GET /events/{id}/signup`, `GET /users/{id}/events` | `HttpEnrollmentRepository` |
| **Google Calendar** | `POST /users/me/agenda/export-google` (més crides directes a Google Calendar API v3 per auto-sync, `TODO(DP-113)`) | `HttpGoogleCalendarExportRepository` |
| **Assistència** | `GET /events/{id}/enrollment`, `PATCH /events/{id}/enrollment/attendance` | `HttpAttendanceRepository` |
| **Valoracions** | `POST /events/{id}/ratings`, `PUT/DELETE /events/{id}/ratings/me`, `POST /events/{id}/creator/ratings`, `PUT/DELETE /events/{id}/creator/ratings/me` | `HttpRatingRepository` |
| **Xat d'activitat** | `GET /events/{id}/messages`, `POST /events/{id}/messages` | `HttpActivityChatRepository` |
| **Assistent** | `POST /assistant/messages`, `GET /assistant/suggestions`, `POST /assistant/feedback`, `GET /assistant/conversation` | `HttpAssistantRepository` |
| **Test d'interessos** | `GET /preferences/test/status`, `POST /preferences/test/prompted`, `GET /preferences/test`, `POST /preferences/test` | `HttpInterestTestRepository` |
| **Notificacions** | `GET /notifications/user/{id}`, `GET /notifications/{id}`, `GET /notificationtypes`, `POST /notifications/{id}/read`, `POST /notifications/user/{id}/read` | `HttpNotificationRepository` |
| **Dispositius push** | `PUT /users/me/devices`, `DELETE /users/me/devices/{token}` | `HttpPushDeviceRepository` |
| **Perfil propi i configuració** | `GET /users/me`, `PATCH /users/me`, `POST /users/me/avatar`, `GET /users/{id}/attended`, `GET /users/me/created-events`, `GET /users/me/settings`, `GET /users/me/xp-history` | `HttpProfileRepository`, `HttpProfileSettingsRepository`, `HttpXpHistoryRepository` |
| **Perfil públic, cerca i amistats** | `GET /users`, `GET /users/{id}`, `GET /users/{id}/created-events`, `GET /users/{id}/attended`, `GET /users/{id}/friends`, `POST /users/{id}/friend-requests`, `GET /users/me/friend-requests`, `POST /users/{sender}/friend-requests/{date}/(accept\|deny)`, `POST /users/{id}/unfriend` | `HttpUserSearchRepository`, `HttpPublicProfileRepository`, `HttpFriendsRepository`, `HttpFriendshipRepository` |
| **Bloquejos** | `GET /users/me/blocked`, `POST /users/{id}/block`, `DELETE /users/{id}/block` | `HttpFriendshipRepository` |
| **Denúncies** | `POST /reports/users`, `POST /reports/events` | `HttpReportRepository` |
| **Administració** | `GET /admin/me`, `GET /admin/events/unofficial`, `GET /admin/events/{id}`, `POST /admin/events/{id}/(approve\|withdraw\|image-scan)`, `GET /admin/users`, `GET /admin/users/{id}`, `POST /admin/users/{id}/(deactivate\|reactivate)`, `GET /admin/reports`, `GET /admin/reports/{id}`, `POST /admin/reports/{id}/resolve` | `HttpAdmin*Repository` |

## Mode de demostració (`Demo*`)

Cada contracte de l'app mòbil té una implementació `Demo*` en memòria (usada en proves o quan `API_BASE_URL` és buit). A les proves amb `DemoAuthRepository`, existeix un compte fictici de demostració (`laiasoler` / `laia@aprop.cat`, contrasenya `Aprop2026!`). La web d'administració no té mode de demostració: exigeix sempre un backend i Firebase configurats.
