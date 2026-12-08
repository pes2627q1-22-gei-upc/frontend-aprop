# Web d'administració — #334 / US #332

## Abast

La web admin viu a `frontend-aprop`, amb Flutter Web i MVVM, tal com ha acordat l'equip.
`lib/main_admin.dart` arrenca el panell; `lib/main.dart` continua arrencant l'app d'AProp!.
La composició administrativa no importa `APropApp`, `AuthGate` ni `MainShell`.
Es comparteixen el tema, les traduccions, els recursos de marca i `ApiClient`.
No s'ha modificat el codi del backend.

#334 implementa l'accés, la comprovació de permisos, els estats de càrrega/error/403,
el tancament de sessió i el menú **Alertes · Backlog · Usuaris · Denúncies**.
La secció Backlog s'ha implementat amb #337: [llista, fitxa i accions de revisió](admin-backlog.md).
Les funcionalitats posteriors reutilitzen aquesta base: [alertes d’imatges #331](admin-image-alerts.md),
[alertes de text #329](admin-text-alerts.md), [usuaris #340](admin-users.md) i
[denúncies #324](admin-reports.md). Les quatre seccions tenen servei real injectat;
si falta un servei, es mostra indisponibilitat, sense dades ni accions simulades.
La retirada a Flutter #323 també està integrada; vegeu [estat Retirat](withdrawn-activities.md).

## Flux i responsabilitats

```text
main_admin → AdminBootstrap → AdminApp → AdminSessionScreen
                                         ↓
                               AdminSessionViewModel
                                ↙                 ↘
                    AdminAuthRepository     AdminAccessRepository
                    Firebase Auth           GET /admin/me + Bearer
```

- `AdminBootstrap` inicialitza Firebase i les preferències locals; mostra un error amb
  reintent si falla, sense donar accés de demostració. Tanca els recursos que crea.
- `FirebaseAdminAuthRepository` és un adaptador petit del mateix projecte Firebase:
  correu/contrasenya, Google popup, canvis de token i sortida. No té formulari de registre ni executa
  sincronització d'usuaris, test d'interessos ni escriptures del perfil mòbil.
- S'utilitza l'app Firebase amb nom `aprop-admin` i persistència `SESSION`. El rol no
  es desa al navegador. Google pot crear una identitat Firebase en el primer accés;
  això no crea un moderador ni un usuari de l’API: el servidor exigeix un compte
  registrat amb el rol assignat. No s'incorporen claus ni credencials d'administració al client.
- `HttpAdminAccessRepository` rep el transport i el proveïdor del token. Només consulta
  `GET /admin/me`; no envia `X-User-ID`. Exigeix `is-admin: true`, `account-state: Active`
  i un perfil vàlid. Un `200` incomplet tampoc no obre el panell.
- `AdminSessionViewModel` separa identitat de permís. Cada canvi de sessió/token invalida
  la comprovació anterior. Les respostes tardanes d'un altre compte, després de sortir
  o després de `dispose`, no poden tornar a autoritzar l'accés.
- En passar el navegador a segon pla, s'amaga el contingut autoritzat; en tornar,
  es consulta el servidor. Una fallada de xarxa no conserva un permís antic.
- La pantalla conserva els widgets, controllers i navegació. La secció triada es conserva en revalidar el mateix moderador; un altre compte
  comença a Alertes. El ViewModel no rep
  `BuildContext`; els errors són tipats i es tradueixen en presentar-los.
- Menú lateral en escriptori i calaix desplaçable en amplades petites. UI ca/es/en,
  tema clar/fosc compartit, controls de teclat i text ampliat.

## Contracte real i dependència de #333

Revisat a `api-aprop`, branca publicada `origin/feature/admin-access-333`, commit `0f7aad0`.
Encara no està a `origin/develop@2b2ccfa` en el moment d'implementar #334.

`GET /admin/me` retorna:

```json
{
  "id": "11111111-2222-4333-8444-555555555555",
  "username": "moderador",
  "name": "Compte de proves",
  "email": "mod@example.test",
  "profile-picture": "",
  "account-state": "Active",
  "is-admin": true
}
```

- `401`: sessió no vàlida o compte no registrat al servidor. Permet sortir i entrar de nou.
- `403`: compte sense permisos (inclou moderador no actiu). Pantalla d'accés denegat,
  reintent i canvi de compte, sense inventar el motiu concret a partir del text rebut.
- `404/405/501/503`: servei administratiu no disponible; no es confon amb un usuari sense rol.
- Xarxa/timeout: error recuperable; el client existent limita la petició a 60 segons.
- JSON invàlid o perfil incomplet: error de dades, sense obrir el panell.

La comprovació del client serveix per mostrar la UI correcta. `RequireAdmin` ha de
continuar protegint **cada** endpoint `/admin/*` al servidor, també en les tasques següents.
La designació de moderadors és responsabilitat del backend/equip; el client no pot
concedir-se el rol ni crear comptes moderadors.

## Executar i compilar

Amb Flutter al PATH i el mateix `lib/firebase_options.dart` local que ja utilitza l'app:

```bash
flutter run -d chrome -t lib/main_admin.dart --web-port 7357 \
  --dart-define=API_BASE_URL=http://localhost:8080
```

Cal executar un backend que inclogui #333 amb Firebase configurat. L'API ha de permetre
l'origen `http://localhost:7357` a CORS i Firebase Auth ha de permetre el domini local.
El compte ha d'existir tant a Firebase com al backend i haver rebut el rol de moderador.
El port fix permet configurar CORS una sola vegada. No s'ha activat cap bypass local
d'autenticació ni s'ha canviat cap rol o configuració de producció.

Compilació independent:

```bash
sh tool/build_admin_web.sh --dart-define=API_BASE_URL=https://servidor-api.example
```

El resultat és `build/admin/`. L'script conserva el `base-href` de Flutter i aplica
`web/admin_index.html` a aquest resultat, sense scripts de Maps ni manifest de l'app mòbil.
També admet `--base-href=/admin/` si el desplegament utilitza aquest subdirectori.
Amb l'SDK del workspace: `FLUTTER_BIN=../.tools/flutter/bin/flutter sh tool/build_admin_web.sh`.
La CI compila les dues entrades web. L'script de build no publica ni desplega res.

Per a desenvolupament, `flutter run` comparteix el host HTML existent i pot carregar
els scripts de Maps de la previsualització mòbil; la compilació admin usa el host propi.
El domini de producció i el desplegament admin queden pendents de l'equip (DP-097).

## Verificació i pendents

Les proves cobreixen el contracte HTTP real amb transport simulat, la frontera Firebase,
rol absent/inactiu, 401/403/servei absent, JSON incomplet, xarxa, reintent, canvis de
compte, resposta tardana, sortida, canvi de token, retorn al navegador i `dispose`.
El flux de pantalla verifica que no es consulta l'API abans del login, que només el
servidor pot obrir el menú i que navegar no fa escriptures. ca/es/en, clar/fosc i
320 px amb text ×2 estan coberts; els estats d'inicialització tenen reintent.

Resultat local final: **68 proves noves**, **1323 proves totals superades**, format
(464 fitxers), anàlisi i APK debug correctes. Compilacions web de les dues entrades
correctes; l’admin conserva `--base-href=/admin/` sense carregar Maps ni el manifest mòbil.
Revisió tècnica independent aprovada després de corregir i provar les carreres de
suspensió/renovació de token i sortida fallida amb una resposta tardana. Captures
revisades amb fonts reals a `PES/output/frontend/task-334-admin-*.png` (dades de prova).
La revisió humana i la CI de GitHub es faran amb la PR; no s’han publicat aquests canvis.

**Pendent de prova conjunta:** fusionar/desplegar #333, configurar domini/CORS, habilitar
un compte de prova i comprovar login autoritzat, login normal (403), revocació del rol
i sortida al navegador real. Les proves locals no acrediten que Render ja tingui #333.
DP-097 recull aquests pendents i el disseny administratiu sense mockup aprovat.
