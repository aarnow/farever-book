# Farever Book

**English** · [Français](README.fr.md)

**Farever Book** is an app that sits beside **Farever**, on your second
screen. It follows your sessions live (damage, healing, rifts, dungeons,
loot…) and can also be used **outside the game**, to explore a topic or put a
build together.

Available in English and French, **for Windows only** (Windows 10 or 11).

## Preview

![The Encyclopedia: a mount in 3D, its family and how to get it](docs/screenshots/encyclopedia.webp)

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/build.webp" alt="A build: the hero in 3D, the gear, the spells and passives, the stats"></td>
    <td width="50%"><img src="docs/screenshots/collection.webp" alt="The collection: mounts, gliders, companions, gear and items, with their 3D model"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/codex.webp" alt="The Codex: a monster in 3D and where to find it on the map"></td>
    <td><img src="docs/screenshots/dungeons.webp" alt="Dungeons: records, victories and loot per difficulty"></td>
  </tr>
  <tr>
    <td colspan="2"><img src="docs/screenshots/boss.webp" alt="A boss sheet: health per party size, defenses and skills"></td>
  </tr>
</table>

## What it offers

* **In game**: the damage and healing meter, your party, your loot chances.
* **Progress** (Collection, Codex, Map, Achievements, Dungeons, Rifts): your
  progress, what you are missing and how to get it, the loot and a report of
  every rift and every run, your records.
* **Encyclopedia**: the game's items, monsters, companions, mounts, gliders,
  NPCs and professions, with their 3D model, where to find them and how to
  get them.
* **Inspect**: the gear, talents and spells of the players around you.
* **Build**: create and compare builds (gear, talents, runes, spells and
  passives), with their stats and a damage simulation, then share them.
* **Overlays**: the meter, the minimap, your quests around you, your group
  and other windows laid over the game, each set from its gear.

## Read-only

Farever Book relies entirely on the data of **your installed version of the
game**, and on your sessions when it runs alongside Farever.

It **only reads**: nothing is ever written or changed in the game, and nothing
is displayed in it. No data is collected: everything the app keeps stays on
your computer. Its code is public so anyone can check it.

## Installation

Farever Book works **on Windows only** (10 or 11). Download the
`FareverBook-<version>-Setup.exe` installer from the
[**releases of this repository**](https://github.com/aarnow/farever-book/releases),
and only from there, then run it. On first launch, the app reads your game's
data: it only takes a few moments.

## Updates

* **A new version of Farever Book**: an **Update** button appears in the app's
  header. One click is enough: it downloads and installs the new version,
  keeping your builds and your history.
* **A game update**: the app reads the game's data again by itself when it
  changes. If a module stops working, the **Repair** button in the Help tab
  fixes it in most cases.

## Fan project

Farever Book is a free, community fan project. It is **neither affiliated
with nor endorsed by Shiro Games**. Farever and its content belong to Shiro
Games.

Farever Book is **open source**, under the [GPL-3.0](LICENSE) license:
anyone can read, modify and redistribute it, as long as their version stays
under the same license. The game's content it reads or shows is not covered
(see [NOTICE.md](NOTICE.md)).

## Contributing

The project is maintained by its community and is looking for people who
play Farever and know how to code. Ideas, bugs and questions are welcome in
the **issues**, code changes in the **pull requests**: everything you need to
get started is in [CONTRIBUTING.md](CONTRIBUTING.md).

## Thanks

Farever Book also exists thanks to **Brudr**, author of
[**Farever+**](https://github.com/brudrbear/FareverMeter), who generously
shared the code and allowed us to build on it. That groundwork, notably reading
HashLink bytecode and reading the game with Frida, was the starting point of
this project. Many thanks, Brudr!
