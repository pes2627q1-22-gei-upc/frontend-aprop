# Documentació de `frontend-aprop`

Tota la documentació és en català. Si un document i el codi discrepen, mana el codi.

| Document | Contingut |
|---|---|
| [architecture.md](architecture.md) | Arquitectura MVVM, punts d'entrada, composició, regles de dependència, tema, i18n i proves. |
| [features.md](features.md) | Funcionalitats de l'app mòbil: Inici, Mapa, Fitxa, Agenda, Assistent, Xat, Perfil, Social i Denúncies. |
| [admin-web.md](admin-web.md) | Panell web d'administració i moderació (`lib/main_admin.dart`), alertes de text i classificador local d'imatges. |
| [api-consumption.md](api-consumption.md) | `ApiConfig`, `ApiClient`, convencions JSON, endpoints consumits i adaptadors `Demo*`. |
| [auth.md](auth.md) | Firebase Auth, flux d'`AuthGate`, sincronització amb el backend, compte desactivat i configuració local. |
| [notifications-and-push.md](notifications-and-push.md) | Bústia d'Avisos, accions d'amistat, preferències d'enviament i notificacions push (FCM a Android). |
| [setup-and-ci.md](setup-and-ci.md) | Posada en marxa, Google Maps, compilació iOS/Android/Web, traduccions i pipeline de CI. |
| [requirements.md](requirements.md) | Abast del producte (IS / IS NOT), històries d'usuari i requisits no funcionals destacats. |
| [glossary.md](glossary.md) | Glossari català ↔ Dart ↔ backend. |
| [decisions/](decisions/) | ADR: decisions d'arquitectura (`ADR-0000` a `ADR-0003`). |
| [decisions-pendents.md](decisions-pendents.md) | Registre de decisions pendents (`DP-NNN`) referenciades al codi amb `TODO(DP-NNN)`. |

El contracte complet de l'API és al repositori `api-aprop` (`api/openapi.yaml`).
