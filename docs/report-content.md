# Denunciar un usuari o una activitat · Tasca #174 / US #41

## Comportament

El menú ⋮ del perfil aliè ofereix **Denunciar usuari**. La fitxa d’una activitat
no oficial aliena ofereix **Denunciar activitat**. No apareix per al perfil propi,
activitats pròpies, Agenda Cultural, Talaia, activitats retirades o contingut no carregat.
Una activitat cancel·lada continua sent denunciable, com permet el backend.
El servei real s’injecta a `main.dart`; sense repositori no hi ha cap enviament simulat.

El formulari identifica la destinació i demana un motiu obligatori. Es retallen els
espais exteriors i es valida el límit real de **1000 punts de codi Unicode** (no unitats
UTF-16 ni grafemes). No es trunca el text. Textos ca/es/en, tema clar/fosc i contingut
desplaçable amb teclat i text ampliat. La presentació sense mockup específic és DP-107.

Enviar inhabilita edició, repeticions i retorn fins a acabar la petició. La confirmació
retorna a la fitxa/perfil i mostra un avís; es conserva la pila de la secció. Denunciar
no inscriu, bloqueja, cancel·la ni retira res. Sortir abans d’enviar no fa cap petició.
No es desa l’esborrany ni la denúncia al dispositiu. Sortir de la sessió elimina el formulari.

## Contracte real

Backend consultat **només en lectura** a `origin/develop@8e9ab36`:
`report_handler.go`, `report_service.go`, `report_model.go` i índexs de denúncies pendents.

| Operació | Cos JSON |
|---|---|
| `POST /reports/users` | `{"user-id":"UUID","reason":"motiu"}` |
| `POST /reports/events` | `{"event-id":12,"reason":"motiu"}` |

El servidor obté qui denuncia del bearer; el client no envia `reporter-id`.
La identitat pròpia es resol amb `GET /users/me`, i tant aquesta lectura com el POST
utilitzen el mateix `ApiRequestContext`. La validació de protocol sense estat de
`ProfileApi` es reutilitza, sense importar repositoris ni ViewModels de Perfil.

Només s’accepta com a confirmació un **201** amb ID positiu, `User`/`Event`, estat
`Pending`, `ex-officio:false`, mateix motiu normalitzat i mateixa destinació.
No es conserven les dades personals addicionals de la resposta.

- **409:** ja existeix una denúncia pròpia pendent; es mostra aquesta situació i
  no es presenta com una denúncia nova ni es permet reenviar el mateix formulari.
- **400:** motiu invàlid o restricció de propietat; **403/422:** operació no permesa;
  **404:** destinació no disponible; **401:** sessió no vigent.
- Xarxa, timeout, 5xx o resposta inesperada: resultat incert; es conserva el motiu
  i només es reintenta per acció explícita. El servidor evita denúncies pendents duplicades.
- Cap POST automàtic de reintent. Els guards compartits impedeixen atribuir una resposta
  antiga a un altre compte i conserven el tractament de comptes desactivats (#322).

El servidor continua sent responsable d’autoritzar l’operació i validar R7/R14;
les comprovacions de la interfície no substitueixen aquestes restriccions.

## Arquitectura i comprovacions

`reports/models/ReportTarget` defineix destinació i elegibilitat. `ReportRepository` és
el contracte Dart pur. `HttpReportRepository` valida el protocol i tradueix errors tipats.
`ReportViewModel` gestiona esborrany, validació, enviament únic, resultat i dispose.
`ReportScreen` només presenta l’estat. `APropApp` → `AuthGate` → `MainShell` injecten
el repositori i connecten callbacks de perfil/activitat a una ruta de la mateixa secció.

Les proves cobreixen origen/propietat/retirada, límits Unicode, JSON/201/409, errors,
canvi de sessió abans i després del POST, desactivació de compte, dispose, cancel·lació,
reintent explícit, navegació de perfil/activitat i absència d’inscripció/retirada.
També es prova el formulari a 320 px, text ×2, teclat i tres idiomes.

La verificació utilitza transport controlat i fixtures: **no s’han creat denúncies reals**.
Pendent de validació conjunta amb el servidor desplegat i revisió humana de la PR.
La bústia de denúncies de la web admin correspon a **#324**, fora d’aquesta tasca.

### Resultat local (2026-12-08)

- **58 proves focals** correctes i **1738 proves** correctes a tota la suite amb cobertura.
- Format de 562 fitxers sense canvis i `flutter analyze` sense incidències.
- APK debug, web mòbil i web admin (`--base-href=/admin/`) compilades correctament.
- Revisions tècnica i de seguretat independents sense bloquejants.
- Captures Flutter amb fonts reals en clar/fosc revisades a
  `PES/output/frontend/task-174-form-{light,dark}.png`.
- No s’ha fet commit, push ni PR; aquests passos i la revisió humana corresponen a l’equip.

### Resolució amb develop (2026-12-08)

El commit funcional `2e60ec4` es combina amb `origin/develop@1ea8dc3` sense perdre les
correccions de perfil, notificacions, dates, teclat i municipis. Es conserven les
traduccions dels dos pares i es regeneren les localitzacions. La DP del formulari passa
de DP-106 a **DP-107**, perquè DP-106 ja correspon a la taula de municipis.

Verificació: **1815 proves amb cobertura**, format de 572 fitxers sense canvis,
anàlisi neta, APK debug i webs mòbil/admin correctes. Revisió tècnica independent
sense bloquejants. Resolució local preparada; commit/push a càrrec de l’usuari.
