# Autenticació i sessió

L'autenticació es delega a **Firebase Authentication** (projecte `aprop-919ec`, [ADR-0003](decisions/ADR-0003-firebase-auth.md)) a Android, iOS i web, sincronitzada amb el backend d'AProp!.

## Flux d'accés (`AuthGate`)

`AuthRepository.authStateChanges()` és la font única de la sessió. `APropApp` i `AuthGate` (`lib/app/navigation/auth_gate.dart`) resolen les pantalles en aquest ordre:

1. **Idioma inicial (`LanguageSelectionScreen`):** només en instal·lacions noves sense idioma desat i sense sessió activa.
2. **Compte desactivat (`DeactivatedAccountScreen`):** si el backend respon `403` amb `{"error": "account deactivated"}` (en sincronitzar o en qualsevol crida d'`ApiClient`), `AuthSessionViewModel` mostra l'avís, neteja les rutes privades del navegador arrel i tanca la sessió de Firebase (si el tancament falla, no permet tornar a l'app).
3. **Inici de sessió (`LoginScreen`):** correu i contrasenya, accés amb Google (`google_sign_in` a Android/iOS; `signInWithPopup` a web), enllaç a `RegisterScreen` i recuperació de contrasenya (`ForgotPasswordScreen`, amb 60 s d'espera entre enviaments i missatge neutre que no revela si el correu existeix, DP-056).
4. **Verificació del correu (`VerifyEmailScreen`):** obligatòria mentre `AppUser.emailVerified` és fals. Comprova l'estat amb `reload`, demana un token fresc en verificar, limita el reenviament a 60 s i permet tancar sessió.
5. **Nom d'usuari (`ChooseUsernameScreen`):** quan `AppUser.username == null` (per exemple, primer accés amb Google). Valida format (`username_validator.dart`) i unicitat contra el backend.
6. **Sincronització d'idioma (`_LanguageSyncGate`):** aplica l'idioma del perfil (`GET /users/me/settings`) o hi envia l'escollit localment (`PATCH /users/me`), amb un límit de 3 s sense bloquejar l'entrada si falla.
7. **Test d'interessos (`_InterestTestOnboardingGate`):** es mostra un sol cop a comptes nous (`GET /preferences/test/status` + `POST /preferences/test/prompted` + memòria local en `SharedPreferences`), amb límit de 3 s i opció «Més tard».
8. **Aplicació (`MainShell`):** muntada amb clau `(user.id, user.serverId)`.

## Sincronització amb el backend i esborrat de compte

`HttpUserSyncRepository` (`lib/features/auth/data/http_user_sync_repository.dart`) envia el token de Firebase a `Authorization: Bearer`:

- **`POST /auth/sync`:** obté o crea l'usuari a la base de dades i retorna el seu UUID (`serverId`, usat per a inscripcions, xat i notificacions). Retorna `409` si el nom d'usuari ja existeix i `422` si encara falta triar-ne un.
- **`PATCH /users/me`:** actualitza nom i/o nom d'usuari. El nom i els cognoms es desen en un sol camp al backend i el client els separa pel primer espai (DP-028).
- **`DELETE /users/me`:** elimina el compte al backend; `FirebaseAuthRepository.deleteAccount()` completa l'esborrat a Firebase si cal i tanca la sessió.
- **Límit conegut:** l'inici de sessió real amb Firebase utilitza el correu electrònic (DP-026); l'accés per nom d'usuari només existeix al repositori `DemoAuthRepository`.

## Configuració local de Firebase

Els fitxers generats contenen claus d'API i **no es versionen** (són al `.gitignore`, DP-004):

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist` (per compilar iOS; després executa `python3 tool/configure_ios_firebase.py`)

`firebase.json` sí que es versiona (sense claus). Per generar els fitxers locals:

1. Demana accés (rol Editor) al projecte Firebase `aprop-919ec`.
2. Instal·la Node.js LTS i `npm install -g firebase-tools`, i executa `firebase login` (a PowerShell, `firebase.cmd login`).
3. Activa `flutterfire_cli` i genera la configuració des de l'arrel del repo:

   ```bash
   dart pub global activate flutterfire_cli
   dart pub global run flutterfire_cli:flutterfire configure \
     --project=aprop-919ec \
     --platforms=android,ios,web \
     --android-package-name=cat.fiveguys.aprop \
     --ios-bundle-id=cat.fiveguys.aprop
   ```

### Accés amb Google a Android (empremta SHA-1)

Cada ordinador necessita tenir registrada la seva empremta **SHA-1 de depuració** a l'app Android de Firebase; si no, el selector de comptes falla.

```bash
keytool -J-Duser.language=en -list -v -keystore ~/.android/debug.keystore \
  -alias androiddebugkey -storepass android -keypass android
firebase apps:android:sha:create <APP_ID> <SHA1> --project aprop-919ec
```

Després torna a executar `flutterfire configure` perquè `google-services.json` inclogui el client OAuth actualitzat. A la web, `localhost` ja està autoritzat per defecte; qualsevol altre domini s'ha d'afegir a *Authentication → Configuració → Dominis autoritzats*.

### Enllaços dels correus (DP-031)

Els correus de verificació i recuperació apunten a `aprop-919ec.firebaseapp.com/__/auth/action` i utilitzen la clau web associada al projecte a Google Cloud (*APIs i serveis → Credencials*). **No esborris aquesta clau**: fer-ho invalida tots els enllaços de correu.
