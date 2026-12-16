---
trigger: glob
globs: "docs/**/*.md, README.md, AGENTS.md"
description: "Com escriure i mantenir la documentació del projecte."
---
<!-- Font de `.cursor/rules/docs.mdc`. Edita aquest fitxer i mantén l'altre alineat. -->

# Documentació

- En català. Identificadors i noms de fitxer tal com són al codi.
- **Una sola font:** si una dada ja existeix en un altre fitxer, enllaça-la; no la copiïs.
  Ordre de veritat: codi > `docs/*`.
- L'índex és `docs/README.md`: afegeix-hi qualsevol document nou.
- Canvia `docs/` en el mateix canvi que el comportament que descriu (pantalles, endpoints consumits, configuració).
- El que no es pot confirmar es marca `TODO(confirmar)`; no t'inventis dades del projecte.
- `AGENTS.md` ha de tenir menys de 150 línies i és un prefix estable: edita'l només quan canviï una regla.
