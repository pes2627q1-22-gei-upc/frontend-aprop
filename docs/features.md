# Funcionalitats de l'app mòbil

Resum de les funcionalitats implementades al client mòbil (`lib/features/`). La web d'administració es documenta a [admin-web.md](admin-web.md), l'accés a [auth.md](auth.md) i els avisos/push a [notifications-and-push.md](notifications-and-push.md).

## Inici (Descobreix) i cerca

- **Pantalla (`DiscoverScreen`, pestanya 0):** mostra les seccions **«Per a tu»** (recomanacions segons les preferències de l'usuari) i **«Destacats»** (activitats populars), carregades en paral·lel per `HttpDiscoveryRepository`. Les dues seccions fallen de manera independent; si no hi ha preferències definides, es mostra un estat propi amb accés al test d'interessos.
- **Cerca (`ActivitySearchScreen`):** accessible des de la lupa d'Inici, la barra del Mapa o Perfil (mode persones). Combina dues pestanyes amb consulta compartida i *debounce* de 350 ms:
  - **Activitats:** cerca paginada al servidor (`GET /events/search`) amb total i «Carregar més».
  - **Persones:** cerca paginada d'usuaris (`GET /users`), que obre el perfil públic (o la pestanya Perfil si és el compte propi).
- **Fonts d'activitats (`ActivitySource`):** oficials de la Generalitat (`culturalAgenda`), creades per usuaris (`community`) i externes importades de Talaia (`external`, identificades pel prefix de categoria `talaia:` al mapper i mostrades amb etiqueta i marcador propis).

## Mapa i filtres

- **Pantalla (`ActivitiesScreen`, pestanya 2):** mapa de Google Maps a pantalla completa (`ActivitiesMap`) amb barra flotant de cerca i filtres (`MapFilterBar`). Si Google Maps no està disponible a la plataforma, mostra la llista paginada d'activitats (`GET /events`).
- **Marcadors i agrupació:** quatre icones segons procedència (`marker_official`, `marker_community`, `marker_friend`, `marker_external`), agrupació automàtica de punts propers, geolocalització opcional de l'usuari (`GeolocatorUserLocationRepository`) i targeta de previsualització en tocar un marcador.
- **Filtres (`ActivityFilters`):** panells modals per **dates** (interval inclusiu), **categories** (carregades de `GET /categories`, combinades amb OR) i **municipis** (`catalan_municipality_labels.dart`). La llista consulta el servidor abans de paginar; el mapa aplica els filtres sobre els resultats de la zona visible (`GET /events/map`).

## Fitxa d'activitat, inscripcions i creació

- **Fitxa (`ActivityDetailsScreen`):** ruta compartida (`activity_details_route.dart`) accessible des d'Inici, Mapa, Cerca, Agenda, Avisos, Perfil i Assistent. Mostra portada (`ContentImage`), descripció, horari, modalitat (`inPerson`/`online`/`mixed`), preu, adreça/mapa, enllaços i autor (amb distintiu d'amistat i fiabilitat si és comunitària).
- **Inscripcions (`EnrollmentViewModel`, `EnrollmentAction`):** apuntar-se (`POST /events/{id}/signup`) i desapuntar-se amb confirmació (`DELETE /events/{id}/signup`). L'estat es comparteix a tota l'app i expressa intenció d'assistir (no és una compra ni una reserva).
- **Crear, editar i cancel·lar (`CreateActivityScreen`):** accessible des del botó «+» d'Inici o des de la fitxa pròpia. Permet definir títol, descripció, categories, dates/horari, ubicació al mapa, preu opcional i pujar portada des de la galeria (`POST /events/{id}/image`). Les activitats pròpies es poden editar (`PUT /events/{id}`) o cancel·lar (`POST /events/{id}/cancel`).
- **Activitats retirades (`ActivityState.withdrawn`):** estat terminal aplicat per moderació. Conserva la inscripció històrica però bloqueja noves inscripcions, valoracions, confirmació d'assistència i xat (`withdrawn-activity-chat`).

## Agenda, assistència, valoracions i Google Calendar

- **Agenda (`AgendaScreen`, pestanya 1):** calendari mensual amb els plans inscrits del compte (`GET /users/{id}/events`), detall per dia (`AgendaDaySheet`) i dies planificats locals (`SharedPreferencesPlannedDayRepository`).
- **Confirmació d'assistència («Com va anar?», `features/attendance/`):** targeta a l'Agenda per confirmar si s'ha assistit a un pla ja iniciat (`GET /events/{id}/enrollment`, `PATCH /events/{id}/enrollment/attendance`).
- **Valoracions (`features/ratings/`):** disponibles a la fitxa només per a activitats iniciades on la persona ha confirmat assistència (R10) i no n'és la creadora. Permet puntuar l'activitat (1–5) i, en activitats comunitàries, també l'organitzador (alimenta la fiabilitat), així com editar o esborrar la valoració.
- **Google Calendar (`core/calendar_export/`, `features/agenda/`):** exportació manual de l'agenda via backend (`POST /users/me/agenda/export-google` amb el token OAuth de Google) i vinculació opcional per compte que sincronitza automàticament les altes i baixes d'inscripció directament contra Google Calendar API v3 (`TODO(DP-113)`).

## Assistent cultural

- **Pantalla (`AssistantScreen`):** xat a pantalla completa obert des del botó flotant d'Inici o Mapa. Envia consultes al backend (`POST /assistant/messages`), recupera la conversa (`GET /assistant/conversation`) i suggeriments localitzats (`GET /assistant/suggestions`), mostra targetes d'activitats recomanades amb inscripció directa i dreceres a pantalles de l'app, i permet valorar respostes (`POST /assistant/feedback`).
- **Dictat per veu (`DeviceSpeechRecognizer`, `speech_to_text`):** permet dictar la consulta; envia `by-voice: true` només si la transcripció no s'ha editat manualment abans d'enviar-la. Prioritza l'idioma actiu de l'app i gestiona els permisos de micròfon a Android i iOS.

## Xat de l'activitat

- **Pantalla (`ActivityChatScreen`, `features/activity_chat/`):** disponible des de la fitxa per a persones inscrites (R11) en activitats no retirades. Llegeix missatges paginats (`GET /events/{id}/messages`), envia missatges (`POST /events/{id}/messages`) i refresca periòdicament (sense WebSockets; pausa el refresc en sortir o en retirada).

## Test d'interessos

- **Pantalla (`InterestTestScreen`, `features/interest_test/`):** apareix un sol cop en l'onboarding de comptes nous (controlat per `GET /preferences/test/status`, `POST /preferences/test/prompted` i memòria local per no bloquejar l'accés si falla la xarxa) i es pot repetir en qualsevol moment des de Configuració. Presenta activitats per indicar interès (`GET /preferences/test`, `POST /preferences/test`) i refresca «Per a tu» en completar-se.

## Perfil, social, XP i configuració

- **Perfil propi (`ProfileScreen`, pestanya 4):** mostra capçalera amb avatar (edició de perfil amb nom, nom d'usuari, biografia i pujada d'avatar des de galeria), pestanyes de plans assistits i activitats creades, i progrés de gamificació (nivell, barra d'XP i 5 insígnies quan el backend les retorna).
- **Historial d'XP (`XpHistoryScreen`):** lectura paginada de guanys d'experiència (`GET /users/me/xp-history`).
- **Perfil públic i amistats (`PublicProfileScreen`, `FriendsListScreen`):** mostra perfil d'altres usuaris (`GET /users/{id}`), activitats creades i plans assistits si `plans-visible` ho permet. Gestiona enviament, acceptació, rebuig i eliminació d'amistat (`FriendshipRepository`) de manera reactiva amb Avisos.
- **Bloquejos (`BlockedUsersScreen`):** llistar, bloquejar i desbloquejar usuaris (`GET /users/me/blocked`, `POST/DELETE /users/{id}/block`).
- **Configuració (`ProfileSettingsScreen`):**
  - Idioma (`ca`, `es`, `en`, sincronitzat amb `PATCH /users/me` i `LocaleController`).
  - Tema clar, fosc o del sistema (`ThemeModeController`, local).
  - Privacitat: «Mostrar els meus plans» (`show-plans`).
  - Preferències d'avisos i dies d'antelació (`1`–`30`, vegeu [notifications-and-push.md](notifications-and-push.md)).
  - Exportació a Google Calendar, repetir el test d'interessos, usuaris bloquejats, tancar sessió i eliminar compte.
  - Les escriptures de `Settings` al backend se serialitzen a `HttpProfileSettingsRepository` per evitar sobreescriptures concurrents.

## Denúncies

- **Pantalla (`ReportScreen`, `features/reports/`):** accessible des de perfils aliens i fitxes d'activitats no oficials (excepte les pròpies). Envia denúncies tipades (`POST /reports/users` o `POST /reports/events`) amb motiu validat i confirmació `201`.
