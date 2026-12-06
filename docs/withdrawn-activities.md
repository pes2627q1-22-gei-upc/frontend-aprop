# Activitats retirades — Tasca #323, història #43

## Abast i estat

**Implementació parcial de #323: la part Flutter.** La tasca també demana una acció amb motiu i
confirmació a la web d'administració. No hi ha aquesta web al workspace ni als repositoris visibles
de l'organització consultats, i `api-aprop@2b2ccfa` no exposa cap endpoint de retirada. No s'ha creat
un panell fictici ni s'ha reutilitzat la cancel·lació del creador per simular una retirada.

La part administrativa i el canvi real d'estat al servidor queden pendents de contracte. La història
#43 i la tasca #323 completa no es donen per acabades només amb aquests canvis de Flutter.

## Contracte real

El backend ja defineix `Active`, `Cancelled` i `Withdrawn` a `event_model.Event`, amb `state` a la
fitxa i a les activitats de l'Agenda. `Withdrawn` encara no es pot establir amb cap endpoint.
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
`MainShell` observa només les retirades noves i refresca l'Agenda i el mapa. No hi ha sondeig nou.
L'Agenda observa també l'estat compartit per amagar immediatament «Com va anar?» encara que el DTO
anterior fos actiu i el refresc falli. `AttendanceViewModel` torna a comprovar aquesta disponibilitat
abans d'enviar una resposta; no depèn només que el botó ja s'hagi reconstruït. Una resposta antiga
de cancel·lació tampoc no pot rebaixar un estat de retirada confirmat.

La inscripció del backend pot rebutjar tant una cancel·lada com una retirada amb el mateix 400
«event has been canceled». En aquest cas l'adaptador consulta `GET /events/{id}` per distingir-les.
Si la consulta falla o no confirma un dels estats, conserva l'error original: no inventa una etiqueta.

## Avisos i dependències d'administració

El backend no té un tipus estructurat de notificació de retirada ni un productor de retirada.
No se n'inventa un al client, no es dedueix d'una frase i no es mouen avisos entre filtres segons
supòsits. Es conserva el tipus rebut; l'estat verificat de l'activitat determina el distintiu i el
missatge actual. Sense context disponible, es manté el tractament existent d'activitat no disponible.

Per completar la part web/admin cal que l'equip concreti:

1. Repositori i arquitectura de la web, identitat i autorització de l'administrador.
2. Ruta, cos del motiu, límits i respostes d'èxit/error de la retirada.
3. Validació R7 al servidor: només NoOficial i retirada justificada, sense substituir-la per cancel·lació.
4. Persistència de `Withdrawn`, contingut dels avisos, preferències i referència a l'activitat.
5. Prova conjunta: confirmació a admin → canvi persistit → fitxa/Agenda/avís en un altre client.

No s'han acordat rutes ni JSON nous. DP-096 recull aquesta dependència i les decisions de presentació.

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
- Es mantenen les proves de cancel·lació i de la resta del projecte.

Les fixtures representen respostes que el contracte ja pot llegir; no són retirades fetes al servidor.
La confirmació de retirada real, el motiu administratiu i la generació de l'avís continuen pendents.
