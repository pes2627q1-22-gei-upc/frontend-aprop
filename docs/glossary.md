# Glossari català ↔ codi

> La UI és en català (amb `es` i `en` a `lib/l10n/`); el codi i els identificadors, en anglès. Si un terme ja existeix al codi, mana el codi.
> Els noms interns de Go i BD es mantenen al repositori `api-aprop` (`docs/glossary.md`).

| Domini (ca) | Frontend (Dart) | Backend / JSON (`api-aprop`) | Notes |
|---|---|---|---|
| Activitat / Esdeveniment | `Activity` | `Event`, `/events` | La UI diu «activitat». |
| Oficial (Agenda Cultural) | `ActivitySource.culturalAgenda` | `OfficialEvents` | Dades Obertes de la Generalitat. |
| No oficial (d'usuari) | `ActivitySource.community` | `UnofficialEvents` | Creat per un usuari; editable, cancel·lable i denunciable. |
| Extern (Talaia) | `ActivitySource.external` | `AstronomicalEvents` (`talaia:`) | Importat de Talaia. |
| Estat d'activitat | `ActivityState` (`active`, `cancelled`, `withdrawn`) | `state` | Independent de la inscripció. |
| Modalitat | `ActivityModality` (`inPerson`, `online`, `mixed`) | `modality` | |
| Persona creadora | `ActivityCreator` | `creator-*` | `userId` per autoria; `isFriend` → distintiu «Amiga/Amic». |
| Filtres d'activitats | `ActivityFilters`, `ActivityDateRange` | paràmetres de `GET /events` | Dates, categories (OR) i municipis. |
| Inscripció («M'hi apunto») | `EnrollmentRepository`, `EnrollmentViewModel`, `EnrollmentAction` | `/events/{id}/signup` | Intenció d'assistir; no és una compra ni una reserva. |
| Assistència («Com va anar?») | `AttendanceRepository`, `AttendanceViewModel` | `/events/{id}/enrollment/attendance` | `null` = desconeguda; necessària per valorar (R10). |
| Agenda / Calendari | `AgendaScreen`, `AgendaViewModel`, `GoogleCalendarExportViewModel` | `/users/{id}/events`, `/users/me/agenda/export-google` | Pestanya 1 de `MainShell`. |
| Valoració | `RatingRepository`, `RatingViewModel`, `ActivityRating` | `/events/{id}/ratings` | 1–5; exigeix assistència. |
| Fiabilitat (organitzador) | `ActivityCreator.reliability`, `UserProfile.organizerRating` | `/events/{id}/creator/ratings`, `creator-reliability` | Mitjana 0–5 de valoracions rebudes. |
| Xat de l'activitat | `ActivityChatRepository`, `ActivityChatViewModel`, `ActivityMessage` | `/events/{id}/messages` | Exigeix inscripció (R11). |
| Assistent | `AssistantRepository`, `AssistantViewModel`, `AssistantMessage` | `/assistant/*` | Text i dictat per veu (`SpeechRecognizer`, `by-voice`). |
| Test d'interessos | `InterestTestRepository`, `InterestTestViewModel`, `InterestQuestion` | `/preferences/test*` | Onboarding i repetible des de Configuració. |
| Descobreix / Inici | `DiscoverScreen`, `DiscoveryRepository`, `DiscoveryFeed` | `/events/recommended`, `/events/popular` | Pestanya 0 de `MainShell`. |
| Mapa | `ActivitiesScreen`, `ActivitiesMap`, `ActivitiesMapViewModel` | `/events/map` | Pestanya 2 de `MainShell`. |
| Usuari | `AppUser`, `UserProfile`, `PublicProfile`, `UserSummary` | `/users/me`, `/users/{id}`, `/users` | `username` pot ser nul fins a completar el registre. |
| Sol·licitud d'amistat | `ReceivedFriendRequest`, `FriendRequestStatus`, `FriendshipRepository` | `/users/*/friend-requests*` | `pending`, `accepted`, `rejected`. |
| Amistat | `FriendsRepository`, `FriendsListViewModel` | `/users/{id}/friends`, `/users/{id}/unfriend` | |
| Bloquejar | `BlockedUser`, `UserBlockingRepository`, `BlockedUsersViewModel` | `/users/me/blocked`, `/users/{id}/block` | |
| Avís / Notificació | `AppNotification`, `NotificationType`, `NotificationAction`, `NotificationCategory` | `/notifications/*`, `/notificationtypes` | Pestanya 3 de `MainShell`. |
| Preferències d'avisos | `NotificationPreferences` (`advanceDays`) | `allowed-notif-types` | Configurables a Configuració. |
| Dispositiu (push) | `PushMessaging`, `PushDeviceRepository`, `PushViewModel`, `PushMessage` | `/users/me/devices` | FCM (només Android). |
| Configuració | `ProfileSettings`, `ProfilePreference`, `ProfileSettingsViewModel` | `/users/me/settings`, `show-plans` / `plans-visible` | Idioma, tema, privacitat i avisos. |
| Experiència (XP) i nivell | `ProfileProgress`, `ProfileLevel`, `XpHistoryRepository` | `/users/me/xp-history`, `experience`, `level` | Curiós/a, Explorador/a, Aventurer/a cultural, Descobridor/a cultural, Ambaixador/a cultural. |
| Denúncia | `ReportTarget`, `ReportRepository`, `ReportViewModel` | `/reports/users`, `/reports/events` | |
| Administració / Moderació | `AdminApp`, `AdminSessionViewModel`, `AdminEvent`, `AdminUser`, `AdminReport` | `/admin/*` | Web independent (`lib/main_admin.dart`). |
| Retirar / Cancel·lar | `ActivityState.withdrawn` / `ActivityState.cancelled` | `/admin/events/{id}/withdraw`, `/events/{id}/cancel` | Retirar: moderador; cancel·lar: creador. |
| Desactivar compte | `DeactivatedAccountScreen`, `AuthSessionViewModel` | `/admin/users/{id}/deactivate`, `account-state` | |

Quan creïs un nom nou al codi, afegeix-lo aquí en el mateix canvi.
