---
name: pantalla-flutter
description: Crea o amplia una pantalla o un widget de l'app Flutter seguint el MVVM del projecte (contracte, ViewModel amb ChangeNotifier, pantalla amb ListenableBuilder), el tema únic, textos en català, accessibilitat WCAG AA i proves de ViewModel i de widget. Fes-la servir quan s'hagi d'implementar una pantalla, secció o component visual.
paths:
  - "lib/**/*.dart"
  - "test/**/*.dart"
---

# Pantalla Flutter

Llegeix abans `docs/architecture.md` (regles de dependència) i `docs/features.md`.
No afegeixis paquets (ni Riverpod, ni go_router, ni Dio): el projecte fa servir `ChangeNotifier` i
`Navigator`. Plantilles completes: `references/plantilles.md`.

## Passos

1. **Model** a `features/<f>/models/` (immutable, sense Flutter). Reutilitza'l si ja existeix.
2. **Contracte** a `features/<f>/repositories/<x>_repository.dart` (`abstract interface class`). Documenta
   quan retorna `null` i quan llança una excepció.
3. **Implementació** a `features/<f>/data/` (`Demo<X>Repository` mentre no hi hagi backend). No inventis cap DTO.
4. **ViewModel** a `presentation/view_models/`: rep el contracte pel constructor; exposa l'estat amb getters
   (`isLoading`, `errorMessage`, dades); evita peticions duplicades; té el flag `_isDisposed` i ignora les
   respostes posteriors al `dispose`. Missatges d'error en català.
5. **Pantalla** a `presentation/screens/`: `StatefulWidget` que crea el ViewModel a `initState`, l'allibera a
   `dispose` i el pinta amb `ListenableBuilder`. Té quatre estats: càrrega, error amb «Torna-ho a provar»,
   buit i contingut. La navegació surt per callbacks (`onActivitySelected`); la feature **no** importa `app/`.
6. **Widgets** propis a `presentation/widgets/`; els genèrics, a `core/widgets/`.
7. **Composició** a `app/` (`MainShell` o la ruta corresponent): hi injectes el repositori compartit.
8. **Proves:** ViewModel (estats, errors, duplicats, dispose) i widget (renderitzat de cada estat,
   interacció, text ampliat). *Fake* a `test/features/<f>/fake_<x>_repository.dart`.
9. Documentació: actualitza `docs/features.md` i `docs/architecture.md` si canvies l'estructura o el flux.

## Tema i design tokens

- Colors: `Theme.of(context).colorScheme`, `Theme.of(context).extension<...>()` o les constants d'`AppTheme`. Cap hex fora de `lib/app/theme/`.
- Tipografia: `Theme.of(context).textTheme`. Espaiats: múltiples de 4.
- Mode clar i fosc: `AppTheme` defineix `light` i `dark`; comprova que els components nous funcionin en tots dos.

## Accessibilitat (WCAG 2.1 AA)

- Contrast de text ≥ 4,5:1 (≥ 3:1 en text gran).
- Àrees tàctils ≥ 48×48. Els botons que només tenen icona porten `tooltip` o `Semantics(label:)`.
- Les imatges decoratives porten `excludeSemantics`; les informatives, `semanticLabel`.
- Prova amb text escalat ×2 que no hi hagi desbordaments.
- L'estat no es comunica només amb el color («Apuntat» porta text i icona).

## Textos

En català per defecte, amb `ca`/`es`/`en` als fitxers ARB (`lib/l10n/app_{ca,es,en}.arb`) mitjançant
`context.l10n` o `currentL10n` (vegeu la skill `i18n-textos`). Executa `flutter gen-l10n` després d'editar-los.

## Verificació

```bash
flutter gen-l10n
dart format lib test integration_test
flutter analyze
flutter test test/features/<f>/
flutter test
```

Sortida a l'usuari: fitxers creats o modificats, estats coberts, què és de demostració i què queda pendent (≤ 15 línies).
