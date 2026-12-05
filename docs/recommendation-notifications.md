# Recomanacions a Avisos — Tasca #130, història #18

## Abast

La tasca completa i verifica la presentació de recomanacions rebudes i l'accés a la fitxa compartida.
La bústia, el filtre i la navegació ja es van incorporar amb #86 i la seva integració HTTP: es
reutilitzen els models, repositoris i ViewModels existents. No es crea una segona font d'inscripcions
ni un sistema de recomanacions al dispositiu.

La targeta conserva el disseny aprovat (`aprop-avisos-recomanacions-v1-prompt.txt`, figura 17):
icona de bombeta, etiqueta de tipus, hora de recepció, missatge, categoria, municipi, data de
l'activitat i fletxa de navegació. Tota la targeta és pulsable; no porta «M'hi apunto» ni un segon
botó de navegació. La categoria utilitza el mateix formatador que les altres pantalles: traducció
ca/es/en i resum `+N` quan hi ha més d'una categoria. Els colors i la tipografia són els del tema.

## Contracte real i dependència del backend

Contracte consultat a `api-aprop@2b2ccfa`, només en lectura:

- `GET /users/me`: identitat de la sessió, Firebase UID i UUID d'AProp!.
- `GET /notifications/user/{uuid}`: avisos rebuts, amb `type`, `event`, data i `read`.
- `GET /notificationtypes`: el nom `Recomanacio` identifica el tipus; no es fixa un ID de PostgreSQL.
- `GET /events/{id}`: context i fitxa de l'activitat recomanada.
- `GET /notifications/{id}` i `POST /notifications/{id}/read`: lectura confirmada per al destinatari.

El backend té el tipus i la creació genèrica de notificacions, però al `develop` inspeccionat no
hi ha cap productor automàtic de recomanacions de la història #18. Això correspon a #129: ha de
generar avisos del tipus `Recomanacio`, amb destinatari i referència `event` vàlida, respectant les
preferències. Consultar `/events/recommended` no crea un avís rebut. Les recomanacions del xat
tampoc no són notificacions de la bústia.

La UI pot consumir aquests avisos amb el contracte existent quan el servidor els generi. No
s'han canviat backend, migracions, credencials o dades del servidor. Vegeu DP-039 i la
[guia HTTP d'Avisos](notifications-backend.md).

## Flux i estat

```text
NotificationsScreen → NotificationsViewModel.load → HttpNotificationRepository
  → identitat autenticada → bústia i tipus → context d'activitat
  → filtre Recomanacions (local, sense escriptures)

Tocar una targeta → markAsRead → GET avís + POST lectura confirmada
  → onActivitySelected(id) → MainShell → ActivityDetailsScreen
```

La pantalla no rep `EnrollmentRepository` ni pot inscriure des d'aquest callback. Llegir i obrir
la recomanació manté l'estat d'inscripció, tant si l'usuari hi està apuntat com si no. Només
l'acció explícita «M'hi apunto» de la fitxa crida `POST /events/{id}/signup`.

Tornar de la fitxa conserva el filtre, el desplaçament i l'avís ja llegit. Un avís llegit no
desapareix de Recomanacions. Si la lectura falla, no es navega, l'avís continua sense llegir i
es pot reintentar. Els guards existents eviten lectures duplicades i navegació tardana cap a una
altra pestanya o un altre compte.

Si l'activitat respon 404, l'avís es conserva amb el missatge d'indisponibilitat, sense enllaç mort;
es pot marcar com a llegit. Una fallada temporal del context conserva la referència, i obrir la
fitxa permet tornar a consultar-la. Sense cap referència d'activitat, només es pot llegir l'avís.
Càrrega, buit, error, refresc i ordre per recepció es mantenen a `NotificationsViewModel`.

## Verificació

- `recommendation_notification_card_test.dart`: categoria traduïda i resum, lectura, icones i acció
  sense botons d'inscripció, en ca/es/en, clar/fosc i 390 px/320 px amb text 100 %/200 %.
- `recommendation_notifications_flow_test.dart`: HTTP simulat amb identitat realista Firebase/UUID;
  consulta sense inscripció, conservació d'una inscripció prèvia, retorn amb filtre i lectura,
  reobertura sense repetir l'escriptura, inscripció només després de pulsar el botó de la fitxa,
  activitat eliminada, error de context i error de lectura amb reintent.
- Es mantenen les proves existents de `notifications_flow_test.dart`, `notifications_http_flow_test.dart`,
  pantalla, ViewModel i repositori: desplaçament, canvis de pestanya/compte, càrrega, buit i errors.

Són proves amb transport simulat. La recepció automàtica real requereix #129 i una prova conjunta
amb un compte del servidor; no es presenta una fixture com si fos un avís de producció.
