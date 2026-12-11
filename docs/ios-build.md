# iOS / IPA · Tasca #289 (US #222)

**Estat actual: IPA amb la correcció del mapa generada, verificada,
instal·lada i arrencada a l'iPhone; pendent prova visual del mapa.**

La release anterior arrencava però la càmera quedava al Pacífic. La nova
exportació inclou els commits del mapa indicats més avall. Després de reconnectar
el telèfon, devicectl confirma instal·lació i arrencada correctes.

L'export oficial de Flutter/Xcode amb `method=debugging` ha generat
`build/ios/ipa/aprop.ipa` (18,8 MB), versió 0.1.0, build 1. S'ha comprovat el ZIP,
la firma estricta del payload, el bundle i la inclusió de l'iPhone al perfil.
El contingut exacte de la IPA s'ha instal·lat al dispositiu i `devicectl` confirma
l'arrencada de `cat.fiveguys.aprop`, després de la confiança del perfil.
El perfil Personal Team caduca el **16 de desembre de 2026 a les 01:21:38 UTC**:
és un lliurable de desenvolupament per al dispositiu autoritzat, no una distribució
App Store/TestFlight ni una app que qualsevol iPhone pugui instal·lar.

SHA-256 de l'última IPA amb la correcció instal·lada:
`16162ae10d205734ce72c054bebb61d38a5a71163a5d188da64bffd03749f907`.
La prova de login, mapa, ubicació, fotografia i Calendar amb el compte real
correspon a la validació funcional manual; l'arrencada no les certifica.

El Mac ja té Xcode 27.2, SDK iOS 27.2 i CocoaPods 1.17. El selector global
encara apunta a Command Line Tools; les comprovacions usen `DEVELOPER_DIR`
sense canviar la configuració global.
Una APK Android no es pot instal·lar a iOS. Una compilació web, un arxiu sense signar
o una app de simulador tampoc no són una IPA instal·lable.

## Estructura i límits actuals

Es conserva el projecte `ios/` existent, amb identificador `cat.fiveguys.aprop`, nom
`AProp!`, icones pròpies i deployment target iOS 15. No es canvien capes MVVM,
backend ni versions de paquets. S'utilitza CocoaPods per resoldre els plugins
natius. `tool/build_ios.sh` centralitza la
comprovació i les ordres oficials de Flutter; no instal·la eines ni modifica comptes.

Abans de considerar-la una versió equivalent a Android cal completar i provar:

| Integració | Estat verificat | Acció pendent |
| --- | --- | --- |
| Firebase/Auth | App iOS registrada al projecte existent; configuració local generada, OAuth natiu i repositori real activats. | Validar correu/Google i sincronització amb l'API al dispositiu (DP-026). |
| Google Maps | Inicialització nativa preparada amb una clau local (DP-020). | Clau iOS aportada i incorporada al build; provar mapa i permisos. |
| Google Calendar | Client iOS i esquema URL preparats des de Firebase (DP-085). | Validar consentiment, permisos i retorn de Google. |
| Push | Només activat a Android (DP-072). | Capacitat push, APNs/Firebase i registre del dispositiu, si entra en aquesta entrega. |
| Signatura | Personal Team configurat localment, certificat i perfil creats amb autorització; app signada i dispositiu autoritzat. | IPA exportada, instal·lada i arrencada; renovar perfil quan caduqui (DP-109). |

L'equip de firma es desa a `ios/Flutter/Signing.xcconfig` ignorat, compartit per
Debug/Release/Profile. El projecte no fixa el Team ID personal d'un desenvolupador.
`Signing.example.xcconfig` és la plantilla sense compte ni certificat.
No s'inventa una clau, un Team ID, un perfil o una configuració Firebase.
FlutterFire reutilitza Android/web i registra el bundle iOS existent al projecte de l'equip. L'script
avisa d'aquests límits; **que compili no confirma que les integracions funcionin**.

## Preparar el Mac

1. Instal·lar Xcode des de l'App Store i obrir-lo. Llegir i acceptar les seves
   condicions personalment i completar la instal·lació de components iOS.
2. Seleccionar les eines de Xcode. Si és a la ubicació habitual:

   ```sh
   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
   sudo xcodebuild -runFirstLaunch
   xcodebuild -downloadPlatform iOS
   ```

3. Seguir la guia oficial de Flutter per a les dependències natives (incloent
   CocoaPods quan sigui necessari). Executar `flutter doctor -v` i resoldre iOS.
4. Generar els fitxers locals de Firebase segons [Firebase](firebase-auth.md).
   No versionar `GoogleService-Info.plist`, claus, certificats, perfils ni export options.

Des de l'arrel del frontend, utilitzant el Flutter del workspace:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer FLUTTER_BIN=../.tools/flutter/bin/flutter sh tool/build_ios.sh check
```

`check` només comprova macOS, Xcode, SDK de dispositiu i Flutter. No certifica
la signatura, els plugins ni la preparació funcional de l'app.

## Serveis natius locals

Després de `flutterfire configure` amb `--platforms=android,ios,web` i el bundle
`cat.fiveguys.aprop`, executar:

```sh
python3 tool/configure_ios_firebase.py
```

L'script valida bundle i client OAuth i deriva `ios/Flutter/Firebase.xcconfig`
del plist local. El build també l'executa, perquè no es reutilitzin clients antics.
Aquest fitxer i `GoogleService-Info.plist` estan ignorats. Les configuracions
Debug/Release comparteixen aquests valors i el callback URL de Google a Info.plist.
No cal enganxar credencials a Swift, Dart ni Git.

Per a Maps, copiar `ios/Flutter/Maps.example.xcconfig` a `Maps.xcconfig` i configurar-hi
una clau del SDK **Maps per a iOS**, restringida a `cat.fiveguys.aprop`. No reutilitzar
una clau restringida a Android ni enviar-la al xat/PR. L'AppDelegate llegeix el valor
a través d'Info.plist i inicialitza el SDK. Sense aquesta configuració, el mapa
natiu no està preparat per lliurar ni provar; no es declara aquesta integració acabada. L'export IPA exigeix una clau no buida;
l'archive de diagnòstic pot generar-se sense ella.

Actualització de l'equip (2026-12-09): el responsable confirma Google Cloud
configurat i aporta la clau Maps per a iOS i el client OAuth. La clau es desa
únicament a Maps.xcconfig ignorat; el client aportat coincideix amb el del plist
Firebase existent. No s'han modificat serveis, restriccions ni facturació.
La consulta anterior que mostrava SDK desactivat era anterior a aquesta configuració;
no descriu necessàriament l'estat actual. Cal validar el mapa al telèfon.

## Correcció del mapa a iOS (#79)

El responsable confirma que hi ha **dos projectes**: Firebase/Auth és
`aprop-919ec`; Maps és `aprop-fiveguys`, ID `natural-client-512213-k8`.
La consulta de SDK/billing del projecte Firebase no valida la configuració de
Maps. Es conserva la clau iOS aportada, que coincideix amb la de la IPA.

La branca `feature/fix-mapa-ios` aporta els commits `ba2c64b` i `4812468`.
El límit de càmera mundial es convertia, al plugin iOS, en un requadre mínim
al voltant de l'antimeridià: la càmera quedava atrapada al Pacífic. A iOS
`cameraLimitsFor` usa ara `CameraTargetBounds.unbounded`; Android conserva
el límit mundial. El mapa es crea en mostrar la pestanya per primer cop i es
conserva després. `requestableArea` evita zones degenerades/no finites i
normalitza rangs/cruaments de l'antimeridià abans de consultar activitats.

Els tres fitxers de codi/proves s'han incorporat localment per generar i provar
la IPA, sense canviar de branca, fer commits, fusionar historial ni sobrescriure
la configuració de #289. La DP-109 també recull aquesta validació; no es duplica
l'identificador de la decisió que aporta la branca del mapa.

Nova exportació amb la correcció completada i firma/bundle/clau/perfil verificats.
46 proves focalitzades i 1898 de la suite completa passen; anàlisi neta.
El primer intent va fallar per desconnexió CoreDevice; després de reconnectar,
la instal·lació i l'arrencada de la IPA corregida s'han completat correctament.
Validació física pendent de la nova IPA: Catalunya/ubicació inicial coherent,
arrossegament i zoom, activitats sense error de zona i botó d'ubicació correcte.
No s'han modificat claus, serveis Cloud ni facturació.

## Tocs sobre marcadors iOS (2026-12-11)

L'usuari confirma que el mapa corregit ja funciona. Detecta que tocar una
activitat no mostra la previsualització. La protecció d'overlays DP-045 només
reconeixia PlatformViewRenderBox; iOS fa servir RenderUiKitView, de manera que
el pointer-up del mapa es classificava com a overlay i el marcador s'ignorava.
El guard reconeix ara també RenderUiKitView. La regressió s'ha reproduït amb
la superfície de renderització real d'iOS (sense SDK natiu) i després passa:
pointer-up → callback del marcador → targeta → navegació a l'activitat.
Les 47 proves focalitzades passen, inclosa la protecció d'overlays existent.
La nova IPA inclou la correcció de càmera i la de toc. Exportació, firma estricta,
clau/bundle/perfil, instal·lació i arrencada verificats. Anàlisi neta i tres proves
de navegació correctes, a més de les 47 de mapa. Pendent confirmació de targeta
→ fitxa al telèfon; la càmera ja ha estat confirmada per l'usuari.

## Compilar i exportar

Diagnòstic de compilació sense signatura, un cop instal·lat Xcode:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer FLUTTER_BIN=../.tools/flutter/bin/flutter sh tool/build_ios.sh archive
```

Això genera un `.xcarchive` sense signar; Flutter omet l'IPA. **No serveix com a
lliurable instal·lable de la #289.**

Per a una IPA, configurar l'equip i el signing del target Runner a Xcode
(`open ios/Runner.xcworkspace`). Exportar amb l'assistent de distribució de Xcode
i conservar el seu `ExportOptions.plist` fora del repositori. L'equip decideix el
mètode que permeten la seva subscripció i els dispositius destinataris; no cal
publicar a l'App Store per requerir un paquet iOS.

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer FLUTTER_BIN=../.tools/flutter/bin/flutter sh tool/build_ios.sh ipa /absolute/path/ExportOptions.plist
```

L'script usa `flutter build ipa --release --export-options-plist=...`, amb la versió
de `pubspec.yaml` i la configuració API existent. Exigeix una IPA nova a
`build/ios/ipa/` i comprova que és un ZIP vàlid; un export fallit o una IPA antiga
no es presenten com a èxit. No puja res a Apple ni registra dispositius.
Rebutja expressament `destination=upload` a les opcions de Xcode: només admet
`destination=export` (o la seva absència, que usa l'export local per defecte).

Una Apple Account gratuïta permet proves personals amb Xcode, amb limitacions.
La distribució per TestFlight/App Store necessita una subscripció adequada.
Confirmar primer si l'equip o la universitat ja en té; no cal pagar per preparar
el projecte. La signatura vàlida no es pot substituir amb codi.

## Tancament de la tasca

- Compilació nativa real, archive i export sense errors.
- IPA signada amb identificador, versió, equip i mètode correctes.
- Instal·lació al dispositiu autoritzat i arrencada des de la icona.
- Validació de login real, API, mapa, permisos, retorn OAuth i funcions acordades.
- Registrar artefacte i resultat de prova; no incloure certificats al Git.
- Revisió humana, PR i estat/hores a Taiga quan compleixi l'abast acordat.

Google Maps iOS necessita CocoaPods. El projecte fixa
`flutter.config.enable-swift-package-manager: false` per evitar una resolució SPM
parcial amb pins incompatibles de Firebase/Google Sign-In. Es conserven les
versions originals de `pubspec.lock`; no s'actualitzen paquets per generar la IPA.
`ios/Podfile.lock` fixa el SDK efectiu verificat: Firebase iOS 12.19.3, Google Maps
9.4.0 i Google Sign-In 9.2.0. El lock SPM residual de les proves s'ha eliminat.
No s'han modificat paquets de la memòria cau. Firebase Auth 7.1.0, provat durant
el diagnòstic, fallava en compilar Kotlin a Android; no forma part del resultat.

La CI actual comprova Android i web. No s'ha afegit un job que produeixi una
IPA demo o sense signar sota un nom que suggereixi distribució real.
El job de qualitat també executa `python3 -m unittest discover -s tool -p
'test_build_ios.py' -v`: proves amb eines simulades de prerequisits, export fallit,
artefacte antic, ZIP invàlid i propagació d'errors. **No són una compilació iOS.**

Fonts oficials: [Flutter iOS setup](https://docs.flutter.dev/platform-integration/ios/setup),
[Flutter iOS release](https://docs.flutter.dev/deployment/ios),
[Apple membership](https://developer.apple.com/support/compare-memberships/).

## Cobertura del tooling a CI (PR #131)

Les proves de shell/CLI continuen executant-se al job de qualitat amb unittest.
S'afegeixen proves directes del configurador i dels errors del CLI: 24 proves en
conjunt. El job Sonar crea un entorn temporal, instal·la
`tool/requirements-test.txt` i genera `coverage/python.xml` amb `tool/coverage.ini`.
Sonar importa l'informe Python a més de LCOV; només les proves `tool/test_*.py`
s'exclouen de cobertura, com les proves Dart. No s'exclou el configurador ni
s'abaixa el llindar del Quality Gate. DP-110.

Reproducció (amb el Python del venv de desenvolupament):

```sh
python -m pip install -r tool/requirements-test.txt
python -m coverage run --rcfile=tool/coverage.ini -m unittest discover -s tool -p 'test_build_ios.py' -v
python -m coverage xml --rcfile=tool/coverage.ini
python -m coverage report --rcfile=tool/coverage.ini
```

Això mesura el tooling Python, no la compilació ni la firma iOS.
