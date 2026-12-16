# Avisos i notificacions push

Aquest document cobreix la bústia d'Avisos (`lib/features/notifications/`), les preferències d'enviament (`lib/features/profile/`) i les notificacions push (`lib/features/push/`).

## Bústia d'Avisos

- **Pantalla i ViewModel:** `NotificationsScreen` (pestanya 3 de `MainShell`) crea i allibera `NotificationsViewModel`. L'estat es recarrega en visitar la pestanya, en tornar de segon pla o en rebre un push. Un error de recàrrega conserva els avisos ja carregats.
- **Adaptador HTTP (`HttpNotificationRepository`):**
  - Resol l'UUID real via `GET /users/me` (`ApiRequestContext`) i consulta `GET /notifications/user/{id}` i `GET /notificationtypes`.
  - Llegeix els detalls d'activitats i perfils referenciats amb com a màxim 4 peticions simultànies per refresc; si un recurs ja no existeix o falla, l'avís es conserva igualment.
  - Marca un avís com a llegit (`POST /notifications/{id}/read`) o tots alhora (`POST /notifications/user/{id}/read`) i només actualitza la UI quan el servidor ho confirma.
- **Tipus i filtres (`AppNotification`):**
  - El camp estructurat `action` (`NotificationAction`) identifica: `reminder`, `rating-reminder`, `recommendation`, `event-cancelled`, `friend-request`, `friend-accepted`, `friend-rejected`, `friend-removed`, `friend-signup`, `friend-unenroll` i `event-published`.
  - **Filtres de la bústia:** «Tots», «Social», «Recordatoris» (inclou recordatoris d'esdeveniment, recordatoris de valoració i cancel·lacions, DP-071) i «Recomanacions». Els avisos de pujada de nivell (`levelUp`, DP-091) i tipus desconeguts apareixen a «Tots».
- **Sol·licituds d'amistat:** les targetes de sol·licitud permeten acceptar o rebutjar delegant al `FriendshipRepository` compartit amb Perfil (`POST /users/{sender}/friend-requests/{date}/accept|deny`). La reconciliació entre avisos i sol·licituds pendents utilitza participants i data exacta; marcar com a llegit i respondre la sol·licitud són operacions independents.

## Preferències d'avisos

Gestionades a **Perfil → Configuració** (`ProfileSettingsScreen` / `ProfileSettingsViewModel` / `HttpProfileSettingsRepository`):

- **Tipus configurables (`NotificationPreferences.types`):** recordatoris (`reminders`), recordatoris de valoració (`ratingReminders`), social (`social`), recomanacions (`recommendations`) i cancel·lacions (`cancellations`). Es mapegen als IDs retornats per `GET /notificationtypes` preservant qualsevol ID desconegut.
- **Dies d'antelació (`advanceDays`):** selector entre `1` i `30` dies (`TODO(DP-113)` per confirmar el rang editable). Si el servidor retorna un valor fora del rang o nul, es mostra tal qual o s'omet el control sense rebutjar el perfil.
- **Consistència:** les escriptures de `PATCH /users/me` (idioma, privacitat, `allowed-notif-types` i antelació) se serialitzen a l'adaptador HTTP i es confirmen tornant a llegir `GET /users/me/settings`.

## Notificacions push (FCM)

- **Plataformes suportades:** actualment **només Android** (`!kIsWeb && defaultTargetPlatform == TargetPlatform.android`, `TODO(DP-072)`). iOS (APNs) i web no estan activats.
- **Components:** `FirebasePushMessaging` (`firebase_messaging`), `HttpPushDeviceRepository` (`PUT /users/me/devices`, `DELETE /users/me/devices/{token}`) i `PushViewModel`.
- **Cicle de vida a `MainShell`:**
  1. Després del primer frame, `PushViewModel.start()` demana permís de notificacions, registra el token FCM al backend i escolta renovacions de token. Si el permís es denega o el registre falla, l'app continua funcionant amb normalitat.
  2. **App oberta (primer pla):** mostra una `SnackBar` amb el text del push i l'acció «Veure», i recarrega la bústia d'Avisos.
  3. **App en segon pla o tancada:** en tocar la notificació del sistema, obre la pestanya Avisos i, si el missatge conté `activityId`, obre la fitxa de l'activitat.
  4. **Tancament de sessió:** dona de baixa el dispositiu (`DELETE /users/me/devices/{token}`, màxim 5 s) abans de tancar Firebase; si el tancament de sessió falla, el torna a registrar.
- **Configuració nativa Android:**
  - `android/app/src/main/AndroidManifest.xml` habilita `firebase_messaging_installation_id_enabled` i declara la icona `ic_notification` i el seu color (`notification_colors.xml`).
  - `MainActivity.kt` crea el canal de notificacions `avisos` amb importància alta perquè les notificacions apareguin també com a avís emergent a la part superior de la pantalla.
