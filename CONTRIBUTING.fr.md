# Contribuer à Farever Book

[English](CONTRIBUTING.md)

Farever Book est maintenu par sa communauté. Les corrections, les mises à
jour pour suivre le jeu et les nouveautés sont les bienvenues, par les
**issues** et les **pull requests** de ce dépôt.

Utiliser l'IA ne pose aucun problème, du moment que tu as des compétences en
conception et que c'est toi qui prends les décisions : tu dois comprendre,
vérifier et tester chaque modification que tu proposes.

## Les règles du projet

* **Lecture seule.** Farever Book lit le jeu et met en forme ce qu'il lit dans
  l'application et dans ses overlays. Il n'écrit jamais dans la mémoire du jeu,
  ne crée aucun objet du jeu, n'appelle aucune fonction du jeu qui change son
  état et n'affiche rien dans le jeu. Une modification qui enfreint cette règle
  est refusée : c'est elle qui tient l'application à l'écart des alertes des
  antivirus et du jeu.
* **Des informations fiables uniquement.** Tout ce qui est affiché vient des
  données du jeu, de son code ou de ce qu'il fait pendant la partie. Jamais une
  supposition, jamais une mécanique déduite sans preuve : si le jeu ne le dit
  pas, l'application ne dit rien.
* **Aucun fichier du jeu dans le dépôt**, hors des données générées déjà
  suivies dans `analysis_out/` (voir [NOTICE.md](NOTICE.md)).
* **Aucune donnée personnelle collectée.** Tout reste sur l'ordinateur du
  joueur.

## Démarrer

Il te faut Windows 10 ou 11, Farever installé et Python 3.13.

```
py -m pip install pillow frida==17.18.0 pywebview
py meter/farever_book.py
```

Au lancement, l'application vérifie les données du jeu et régénère
`analysis_out/` quand il manque ou n'est plus à jour.

## Comment le projet est organisé

* `frida/meter_hook.js` : le hook chargé dans le jeu avec Frida. Il lit la
  mémoire et intercepte quelques fonctions, puis envoie ce qu'il lit à
  l'application.
* `meter/` : l'application en Python. `farever_book.py` la démarre, et le
  texte en tête du fichier donne le rôle de chaque module. `meter/web/` est
  l'interface de la fenêtre, `native_overlay.py` les overlays.
* `hltools/` : les outils qui lisent les fichiers du jeu (bytecode HashLink,
  données, niveaux, images) et génèrent `analysis_out/`. `build_targets.py`
  trouve les fonctions du jeu utilisées par le hook, `emit_offsets.py` les
  positions des champs qu'il lit.
* `packaging/` : la fabrication de l'exécutable et de l'installateur.

## Après une mise à jour du jeu

C'est le travail le plus fréquent. L'application régénère ses données
d'elle-même quand le jeu change. Quand un module ne fonctionne plus, la cause
est en général une fonction ou un champ du jeu déplacé ou renommé : relance les
outils de `hltools/`, et corrige `build_targets.py` ou `emit_offsets.py` là où
ils ne trouvent plus ce qu'ils cherchent.

## Proposer une modification

1. Forke le dépôt et crée une branche.
2. Une modification par pull request, testée en jeu.
3. Décris ce qu'elle fait et comment tu l'as testée.

Les textes de l'application sont écrits en français dans le code et traduits
dans `meter/web/i18n/en.json` : ajoute l'anglais de chaque nouveau texte.

## Les versions

Les mainteneurs publient les versions : ils augmentent `VERSION` dans
`meter/common.py`, fabriquent l'installateur avec `packaging/build.ps1`
(PyInstaller et Inno Setup, voir le haut du fichier) et le joignent à une
release GitHub de tag `v<version>`. Le bouton de mise à jour de l'application
lit la dernière release de ce dépôt.

## Licence

En contribuant, tu acceptes que ta contribution soit publiée sous la licence
[GPL-3.0](LICENSE), comme le reste du code.
