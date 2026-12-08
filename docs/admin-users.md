# Moderació d’usuaris — Tasca #340 / US #338

## Abast

Secció Usuaris de la web admin Flutter, al mateix repositori i entrada `main_admin.dart`.
Reutilitza la sessió Firebase verificada amb `/admin/me`, el shell, tema i ARB ca/es/en.
La implementació no modifica backend ni desactiva comptes reals durant les proves.
L’avís de compte desactivat a l’app mòbil és #322, una tasca separada.

## Contracte consultat

Branca backend publicada `feature/user-moderation-339-175@2da1f24`, només lectura.

| Operació | Contracte |
|---|---|
| Llista | `GET /admin/users?q=&state=&reported=&pageNum=&pageSize=` |
| Fitxa | `GET /admin/users/{id}` |
| Desactivar | `POST /admin/users/{id}/deactivate`, `{"reason":"…"}` |
| Reactivar | `POST /admin/users/{id}/reactivate`, sense motiu |

`state` és `Active`, `Deactivated` o `all`; `reported=true` limita als comptes amb denúncies
d’usuari pendents, ordenats pel servidor. La cerca inclou usuari, nom i correu. Pàgines de 20,
cerca retallada de fins a 100 punts de codi Unicode i motiu retallat d’1–1000.
Els identificadors de comptes són UUID del backend, no UID Firebase.

La resposta de llista conté `users`, `total`, `page-num`, `page-size`. La fitxa amplia
l’usuari amb `events` i `reports`. Es validen estats, camps, dates, comptadors, identitat,
duplicats i pertinença dels esdeveniments/denúncies al compte abans de presentar accions.

La desactivació retorna `user`, `report-id`, `accepted-reports`, `withdrawn-events`,
`notified-users` i `firebase-synced`. La reactivació retorna `user`, `restored-events` i
`firebase-synced`. El client comprova ID i estat final. El servidor genera la denúncia
justificativa, retira/restaura els esdeveniments corresponents i gestiona Firebase i avisos.
El client no fabrica aquests efectes ni desinscriu persones.

## Pantalles i flux

- Llista paginada amb cercador, estat i filtre de denúncies pendents; estats de càrrega,
  buit, error i reintent. Un error de pàgina addicional conserva les files i reintenta la pàgina.
- Fitxa del compte amb nom/usuari/correu, registre, estat, rol, comptadors, desactivació,
  esdeveniments no oficials i denúncies (motiu, tipus, estat, dates, resolució i autoria).
- Els esdeveniments obren la fitxa de moderació ja existent. Tornar a Usuaris conserva la
  cerca, els filtres i el recorregut; canviar de secció també conserva la seva pila.
- Desactivar demana confirmació i motiu; reactivar té confirmació sense inventar un camp
  de motiu. Cancel·lar o tancar el diàleg no envia res. El ViewModel torna a validar permisos.
- Cap desactivació/reactivació pròpia (R14). No es pot desactivar un altre moderador;
  cal retirar-li el rol fora d’aquesta pantalla. Reactivar-lo segueix el contracte del servidor.
- No hi ha actualització optimista ni operacions duplicades. Després d’una resposta de
  mutació vàlida es mostra l’estat confirmat i es refresquen les dades relacionades i la llista.
  Si aquest GET falla, s’indica que cal refrescar; el POST no es repeteix. També es requereix
  llegir l’estat després d’un POST ambigu/fallit abans d’exposar una altra acció.
  Un GET de reconciliació reeixit invalida també la llista i el Backlog, encara que la resposta
  original de la mutació s’hagi perdut. Un comptador del ViewModel comunica els canvis confirmats.
- `firebase-synced: false` mostra que el canvi està desat però la sincronització d’accés
  necessita revisió. No es presenta com a operació totalment sincronitzada ni es reenvia.
- La moderació d’un compte invalida el detall antic del Backlog i en refresca la llista,
  conservant els filtres, perquè els seus esdeveniments poden haver canviat d’estat.

## Sessió i seguretat

Les peticions comproven la vigència abans i després d’obtenir el token. Els ViewModels ignoren
respostes antigues després de dispose, canvi de consulta o pèrdua de sessió. El shell verificat
es desmunta en sortir, canviar de compte o revalidar el rol. Un 401/403 de sessió retorna a la
porta d’accés, sense bucle de reautorització. Els 403 de R14 i protecció de moderadors són errors
de negoci diferenciats i no tanquen una sessió vàlida. Les regles continuen sent obligatòries
al servidor; ocultar/desactivar un botó no substitueix els permisos.

No es desa informació privilegiada al dispositiu ni als logs; els textos rebuts es mostren com
a text, no com a HTML. No s’han afegit paquets, secrets ni contractes ficticis.

## Límits i validació conjunta — DP-101

El detall backend inclou només els primers 50 esdeveniments i 50 denúncies, sense cursor ni
total complet de denúncies (també hi entren les dels esdeveniments). El client mostra els
registres rebuts i avisa del límit quan s’assoleix o quan el recompte d’esdeveniments supera
les files. Per navegar tota la història d’un compte molt actiu cal que backend exposi paginació
relacionada/cursors; no s’han inventat endpoints per suplir-la.

Cal integrar/desplegar #333, #339/#175 i les dependències de moderació/denúncies, configurar
Firebase i validar amb un compte moderador real. La comprovació automatitzada usa transport
simulat del contracte publicat, no escriptures contra Render. No es tanquen DP-097/DP-101
automàticament ni es declara provada una integració real no desplegada.

## Proves

- Repositori/mapper: contracte i bearer, UUID, Unicode, paginació, objectius, respostes
  malformades, errors 400/401/403/404/409/503 i token d’una sessió caducada.
- ViewModels: càrrega/error/reintent, filtre nou amb resposta antiga, pàgines sense duplicats,
  R14, protecció de rol, doble pulsació, estat no anticipat, resultat parcial i GET posterior fallit.
- Widgets: cerca/retorn, confirmacions i cancel·lació, detall d’esdeveniment, buit/error,
  ca/es/en, clar/fosc i 320 px amb text 2×.
- Flux del panell amb adaptadors HTTP: desactivar/reactivar, actualitzar llista/Backlog i
  impedir POST després de logout, canvi de compte, revalidació o caducitat del token.

Verificació final (2026-12-08): **1524 proves superades** (53 noves), format de 518 fitxers
sense canvis, anàlisi neta, APK debug i webs mòbil/admin correctes. Revisió tècnica independent
i de seguretat sense bloquejants. Captures amb fixtures revisades en clar/fosc; cap prova real
de moderació contra Render ni cap canvi de backend.
