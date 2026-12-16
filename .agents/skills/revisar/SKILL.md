---
name: revisar
description: "Comanda /revisar [branca|PR]: revisió tipus PR amb la checklist de l'equip en un context separat."
disable-model-invocation: true
metadata:
  repos: both
---

L'argument és la branca o el número de PR (per defecte, la branca actual contra `origin/develop`).

Fes-ho en un context net, sense l'historial d'implementació (un agent separat o una sessió nova), i aplica
la skill `revisio-pr`. Si el canvi toca autenticació, dades personals, secrets o permisos, revisa també
l'impacte de seguretat i privacitat (RGPD, autorització i secrets). Torna només el veredicte i la llista de bloquejants.
