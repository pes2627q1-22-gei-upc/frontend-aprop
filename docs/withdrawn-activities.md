# Activitats retirades — Tasca #323, història #43

## Abast i estat

La tasca queda implementada al frontend mòbil i a la web admin del mateix repositori.
L'acció administrativa reutilitza #337: `AdminEventDetailsScreen` demana confirmació i motiu,
`AdminEventDetailsViewModel` comprova R14 i espera la resposta de
`HttpAdminEventsRepository.withdraw`. No hi ha una segona implementació del diàleg ni del POST.

La branca #323 inclou la base publicada de #337 (PR #120, pendent de fusió quan es prepara
la integració). Fusionar primer aquesta PR perquè la comparació amb `develop` mostri només #323.
El backend és de només lectura; les comprovacions fan servir el seu contracte publicat.

## Contracte real

El backend ja defineix `Active`, `Cancelled` i `Withdrawn` a `event_model.Event`, amb `state` a la
fitxa i a les activitats de l'Agenda. La branca publicada
`feature/unofficial-review-336-176@6bc93a4` implementa
`POST /admin/events/{id}/withdraw` amb `{"reason":"…"}` i retorna
`event`, `report-id`, `accepted-reports` i `notified-users`.
La retirada queda persistida al servidor, que justifica l'acció amb una denúncia d'ofici si cal,
accepta les denúncies pendents i crea els avisos. Requereix rol admin i impedeix retirar activitats pròpies.
El client valida la confirmació i no altera l'estat abans de rebre-la.
Les llistes i el mapa exclouen els NoOficial no actius. La consulta de plans de l'usuari conserva
les activitats retornades pel servidor, incloses les retirades: Flutter no n'esborra la inscripció.

`activityFromJson` mapeja els estats a `ActivityState`. `Cancelled` és una cancel·lació del creador;
`Withdrawn` és una retirada. Els imports oficials no hereten un estat de moderació (R7). Un estat
comunitari desconegut produeix un error de dades, en comptes de presentar-lo com a actiu.

El mateix mapper és utilitzat pel catàleg, mapa, fitxa, Agenda i context dels avisos. Els ID i les
fonts no canvien. No es creen dades ni s'executen migracions al backend.

## UI i accions

- **Fitxa:** distintiu «Retirat», explicació de la indisponibilitat, sense inscriure/desinscriure,
  editar, cancel·lar, valorar o obrir el xat. Es pot tornar a la pantalla anterior i consultar el creador.
- **Agenda:** es conserva el pla amb «Retirat», tant a la llista com al panell d'un dia. Una activitat
  retirada no entra a «Com va anar?». El calendari no dedueix que hagi estat eliminada o desinscrita.
- **Avisos:** quan el context retorna `state: Withdrawn`, el missatge diu que s'ha retirat l'activitat
  i incorpora el distintiu. La targeta continua obrint la fitxa de lectura. La lectura no inscriu ni
  modifica l'activitat. Els recordatoris de valoració retirats no ofereixen el botó «Valorar».
- **Altres targetes:** l'acció d'inscripció compartida rep el mateix estat, també a cerca,
  recomanacions, mapa i assistent. Una còpia antiga es bloqueja si la sessió ja ha confirmat la retirada.

`EnrollmentViewModel` conserva estats terminals confirmats per usuari. La retirada té precedència
sobre una cancel·lació antiga, sense esborrar els IDs d'inscripció. Si hi havia una desinscripció
encara ajornada per «Desfer», es cancel·la el temporitzador quan es confirma la retirada.
`MainShell` observa només les retirades noves i refresca l'Agenda i el mapa. No hi ha sondeig nou. El xat ja obert també
observa aquest estat: si es confirma la retirada, es desmunta la pantalla i el seu ViewModel,
s'atura el sondeig i es mostra una explicació amb retorn a la fitxa. No es pot enviar un
missatge nou després d'aquest canvi conegut.
L'Agenda observa també l'estat compartit per amagar immediatament «Com va anar?» encara que el DTO
anterior fos actiu i el refresc falli. `AttendanceViewModel` torna a comprovar aquesta disponibilitat
abans d'enviar una resposta; no depèn només que el botó ja s'hagi reconstruït. Una resposta antiga
de cancel·lació tampoc no pot rebaixar un estat de retirada confirmat.

La inscripció del backend pot rebutjar tant una cancel·lada com una retirada amb el mateix 400
«event has been canceled». En aquest cas l'adaptador consulta `GET /events/{id}` per distingir-les.
Si la consulta falla o no confirma un dels estats, conserva l'error original: no inventa una etiqueta.

## Avisos i dependències d'administració

El contracte publicat crea dos avisos diferents:

- **Persones inscrites:** tipus `Cancelacio` amb referència a l'activitat, respectant les
  preferències d'avisos d'aquest tipus. Quan el context confirma `Withdrawn`, la targeta
  mostra el missatge traduït de retirada i el distintiu «Retirat»; queda a Recordatoris.
- **Creador:** tipus `Administracio`, sempre enviat, amb el motiu de moderació al camp `text`.
  `/notificationtypes` només enumera tipus configurables i omet aquest tipus intern.
  Es conserva com a avís genèric a Tots, sense assignar un ID fix ni deduir el tipus a partir
  d'una frase. Es mostra el text original complet, inclòs el motiu, i el distintiu quan el
  context confirma la retirada. No s'afegeix un interruptor per silenciar-lo.

L'estat verificat del context proporciona el distintiu; el text no es fa servir per fabricar
un estat, eliminar la inscripció o habilitar accions. Si la lectura del context falla,
la bústia conserva l'avís i el text rebut. La lectura i l'obertura no inscriuen l'usuari.
El text original del backend pot estar en català amb l'app en un altre idioma (DP-092).

El backend ha d'integrar/desplegar #333, #336/#176 i les dependències de denúncies,
notificacions i base de dades. El frontend no executa migracions ni crea avisos pel seu compte.
DP-096 registra el contracte ara disponible i la validació conjunta pendent al desplegament.

## Petició concreta pendent de backend

A la branca publicada, `MessageService.checkSignUp` només comprova existència de l'activitat
+ inscripció; no consulta `state`. Com que la retirada conserva les inscripcions, el servidor
encara pot admetre missatges d'un client que no hagi actualitzat l'estat. Cal rebutjar
`GET /events/{id}/messages` i `POST /events/{id}/messages` quan el NoOficial sigui `Withdrawn`,
sense esborrar la inscripció. El bloqueig visual/client no substitueix aquesta comprovació del servidor.
No s'ha modificat backend ni s'ha inventat un codi d'error nou. DP-096 ho registra.

## Verificació

- `withdrawn_activity_test.dart`: estats i R7, error de valor desconegut, guards de negoci, inscripció
  conservada, temporitzador ajornat, resposta HTTP amb estat confirmat, error de lectura i assistència.
- `withdrawn_activity_presentation_test.dart`: Agenda/avís/acció en ca/es/en, clar/fosc i text ampliat;
  fitxa sense accions de participació o creador, amb xat desactivat.
- `withdrawn_activity_flow_test.dart`: transport HTTP simulat amb identitat Firebase/UUID; Agenda →
  fitxa → retorn → avís → fitxa, només escriptura de lectura, estat conservat amb instàncies noves.
  Un avís antic de cancel·lació no sobreescriu un context que ara confirma `Withdrawn`.
- `withdrawn_attendance_prompt_test.dart`: retirada coneguda amb DTO antic i refresc fallit;
  desapareix la pregunta d'assistència i una resposta antiga no pot escriure.
- `withdrawn_open_chat_test.dart`: chat obert → retirada confirmada a l'estat compartit →
  pantalla d'indisponibilitat, entrada eliminada, sondeig aturat i cap enviament nou; es conserva el pla.
- Es mantenen les proves de cancel·lació i de la resta del projecte.

- `moderation_withdrawal_flow_test.dart`: moderador autenticat → detall admin → confirmació i
  POST amb motiu → estat retornat per l'API → nova instància de l'app → Agenda i avisos del
  participant/creador → fitxa sense accions → reobertura. Només s'envien la retirada administrativa
  i la lectura de l'avís; no hi ha inscripcions ni desinscripcions automàtiques.
- `withdrawal_notification_test.dart`: el motiu original es conserva en ca/es/en i després de
  marcar com llegit, sense inferir estats ni tipus a partir del text.

Les proves de transport usen respostes simulades del contracte publicat. No s'han fet escriptures
reals de moderació a Render. La validació amb comptes reals requereix el desplegament conjunt.

Verificació final (2026-12-07): **1509 proves superades**, format i anàlisi sense incidències,
APK debug i compilacions web de l'app i del panell admin correctes. Revisió tècnica independent
sense bloquejants. Captures amb fixtures d'Agenda, fitxa i avís del creador amb el motiu revisades.
