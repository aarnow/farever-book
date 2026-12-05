# Farever Book

[English](README.md) · **Français**

**Farever Book** est une application qui vient se placer à côté de
**Farever**, sur ton second écran. Elle suit tes sessions en direct (dégâts,
soins, failles, donjons, butin…) et peut aussi s'utiliser **hors jeu**, pour
explorer un sujet ou composer un build.

Disponible en anglais et en français, **pour Windows uniquement** (Windows 10
ou 11).

## Aperçu

![L'Encyclopédie : une monture en 3D, sa famille et comment l'obtenir](docs/screenshots/encyclopedia.webp)

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/build.webp" alt="Un build : le héros en 3D, l'équipement, les sorts et passifs, les statistiques"></td>
    <td width="50%"><img src="docs/screenshots/collection.webp" alt="La collection : montures, planeurs, compagnons, équipements et objets, avec leur modèle 3D"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/codex.webp" alt="Le Codex : un monstre en 3D et où le trouver sur la carte"></td>
    <td><img src="docs/screenshots/dungeons.webp" alt="Les donjons : records, victoires et butin par difficulté"></td>
  </tr>
  <tr>
    <td colspan="2"><img src="docs/screenshots/boss.webp" alt="La fiche d'un boss : PV selon le groupe, défenses et compétences"></td>
  </tr>
</table>

## Ce qu'elle propose

* **En jeu** : le compteur de dégâts et de soins, ton groupe, tes chances de
  butin.
* **Progression** (Collection, Codex, Carte, Succès, Donjons, Failles) : ta
  progression, ce qu'il te manque et comment l'obtenir, le butin et les
  rapports de chaque faille et de chaque run, tes records.
* **Encyclopédie** : les objets, monstres, familiers, montures, planeurs, PNJ
  et métiers du jeu, avec leur modèle 3D, où les trouver et comment les
  obtenir.
* **Inspecter** : l'équipement, les talents et les sorts des joueurs autour de
  toi.
* **Build** : composer et comparer des builds (équipement, talents, runes,
  sorts et passifs), avec leurs statistiques et une simulation des dégâts,
  puis les partager.
* **Overlays** : le compteur, la minimap, tes quêtes autour de toi, ton
  groupe et d'autres fenêtres posées par-dessus le jeu, chacune réglée depuis
  son engrenage.

## Lecture seule

Farever Book s'appuie entièrement sur les données de **ta version installée du
jeu**, et sur tes sessions quand il tourne en même temps que Farever.

Il ne fait **que lire** : rien n'est jamais écrit ni modifié dans le jeu, et
rien n'y est affiché. Aucune donnée n'est collectée : tout ce que l'application
garde reste sur ton ordinateur. Son code est public pour que chacun puisse le
vérifier.

## Installation

Farever Book fonctionne **uniquement sous Windows** (10 ou 11). Télécharge
l'installateur `FareverBook-<version>-Setup.exe` dans les
[**releases de ce dépôt**](https://github.com/aarnow/farever-book/releases),
uniquement, puis lance-le. Au premier démarrage, l'application lit les données
de ton jeu : c'est l'affaire de quelques instants.

## Mises à jour

* **Une nouvelle version de Farever Book** : un bouton **Mettre à jour**
  apparaît dans l'en-tête de l'application. Un clic suffit : elle télécharge et
  installe la nouvelle version, en gardant tes builds et ton historique.
* **Une mise à jour du jeu** : l'application relit d'elle-même les données du
  jeu quand elles changent. Si un module ne fonctionne plus, le bouton
  **Réparer** de l'onglet Aide le remet en état dans la plupart des cas.

## Projet de fan

Farever Book est un projet de fan, communautaire et gratuit. Il n'est **ni
affilié à Shiro Games, ni approuvé par le studio**. Farever et ses contenus
appartiennent à Shiro Games.

Farever Book est **open source**, sous la licence [GPL-3.0](LICENSE) :
chacun peut le lire, le modifier et le redistribuer, à condition que sa
version reste sous la même licence. Les contenus du jeu qu'il lit ou affiche
n'en font pas partie (voir [NOTICE.md](NOTICE.md)).

## Contribuer

Le projet est maintenu par sa communauté et cherche des personnes qui jouent à
Farever et savent coder. Les idées, les bugs et les questions sont les
bienvenus dans les **issues**, les modifications du code dans les **pull
requests** : tout ce qu'il faut pour démarrer est dans
[CONTRIBUTING.fr.md](CONTRIBUTING.fr.md).

## Remerciements

Farever Book existe aussi grâce à **Brudr**, auteur de
[**Farever+**](https://github.com/brudrbear/FareverMeter), qui a
généreusement partagé son code et nous a autorisés à le reprendre. Sa base,
notamment la lecture du bytecode HashLink et la lecture du jeu avec Frida, a
servi de point de départ à ce projet. Merci à lui !
