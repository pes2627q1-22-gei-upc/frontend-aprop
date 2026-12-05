# Esdeveniments externs de Talaia — Tasca #111, història #100

## Contracte consultat

El backend (`api-aprop`, `develop@2b2ccfa`) importa Talaia al catàleg d'AProp!:

- `talaia_client.mapEvent` afegeix `talaia:ambits/astronomic` i `talaia:categories/<tipus>`.
- `CreateAstronomical` crea l'esdeveniment i la seva correspondència amb l'ID extern. El registre
  també és a `officialevents`, de manera que l'API retorna `is-official: true`.
- `setCategories` reserva el prefix `talaia` a la importació astronòmica. Una activitat comunitària
  no el pot publicar. No hi ha un camp `source` al DTO actual.

Flutter continua llegint `/events`, `/events/map`, `/events/{id}` i
`/users/{userId}/events`. No consulta Talaia directament, no porta cap clau seva i no importa ni
fusiona un segon catàleg. L'ID de navegació i inscripció és sempre l'ID numèric d'AProp! (R1);
la correspondència i la unicitat de l'ID extern són responsabilitat del backend.

## Flux i presentació

`activityFromJson` detecta el prefix cru `talaia:` abans de normalitzar les categories i abans de
classificar `is-official`. Retorna `ActivitySource.external`, sense creador fictici. L'àmbit fix es
tradueix a «Astronomia» (ca/es/en); els subtipus desconeguts utilitzen la normalització existent,
sense inventar un catàleg de tipus de Talaia.

`ActivitySourceLabel` comparteix el distintiu amb estrella «Extern» i «Font: Talaia» entre:

- targeta de llista (també la llista alternativa si no es pot dibuixar Google Maps);
- previsualització del mapa;
- fitxa, sota la portada;
- targeta de l'Agenda i panell del dia.

El mapa reutilitza el sistema de marcadors amb `ActivityMarkerKind.external` i
`marker_external.png`: pin verd amb estrella crema, distingible pel símbol, no només pel color.
La llegenda incorpora «Extern · Talaia». Els grups continuen mostrant el recompte total encara
que continguin activitats de fonts diferents. Les coordenades, la manca d'ubicació i de portada
segueixen els mateixos tractaments que la resta del catàleg.

Apuntar-s'hi continua amb `EnrollmentViewModel` i `EnrollmentRepository`; consultar un marcador
no crea una inscripció. Només les inscripcions confirmades apareixen a l'Agenda. Es pot obrir la
mateixa fitxa des d'allà. Les accions de creador i valoracions d'organitzador continuen reservades
a activitats comunitàries: una importació externa no es pot editar ni retirar des del client (R7).

El camp `schedule` de Talaia pot dir «Moment màxim: … UTC». La fitxa en conserva el text i la zona;
les targetes compactes mostren la data sense retallar aquest horari ni amagar-ne la zona. A més,
`activityStartTime` no el converteix en hora local d'inici. Amb una data sense hora, s'aplica el
tractament existent d'hora desconeguda; si l'API proporciona una hora explícita, es conserva.

## Verificació

- `talaia_events_test.dart`: origen davant d'`is-official`, falsos positius, ID, absència de creador,
  categories i filtres en tres idiomes, màxim UTC i adaptadors HTTP de catàleg, mapa, fitxa i Agenda.
- `activities_map_test.dart`: pin, previsualització, llegenda i navegació d'un grup mixt.
- `talaia_presentation_test.dart`: targetes de llista i Agenda en ca/es/en, clar/fosc i text 100/200 %;
  fitxa sense font Generalitat i amb horari original.
- `talaia_enrollment_flow_test.dart`: mapa → fitxa → inscripció HTTP simulada amb ID AProp! → Agenda.

Les proves utilitzen fixtures i HTTP simulat. La disponibilitat real d'esdeveniments depèn de la
importació del backend i del servei Talaia; no s'han creat dades ni executat importacions al servidor.
Disseny provisional i dependència del namespace documentats a DP-094.
