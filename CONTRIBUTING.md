# Contributing to Farever Book

[Français](CONTRIBUTING.fr.md)

Farever Book is maintained by its community. Fixes, game updates and new
features are welcome, through the **issues** and **pull requests** of this
repository.

Using AI tools is fine, as long as you have design skills and you make the
decisions: you must understand, check and test every change you propose.

## Rules of the project

* **Read-only.** Farever Book reads the game and shows what it reads in the
  app and in its overlays. It never writes into the game's memory, never
  creates game objects, never calls a game function that changes its state,
  and never draws anything inside the game. A change that breaks this rule is
  refused: it is what keeps the app clear of antivirus alerts and of the game.
* **Reliable information only.** Everything shown comes from the game's data,
  its code or what it does while you play. Never a guess, never a mechanic
  deduced without proof: if the game doesn't say it, the app says nothing.
* **No game files in the repository** beyond the generated data already
  tracked in `analysis_out/` (see [NOTICE.md](NOTICE.md)).
* **No personal data collected.** Everything stays on the player's computer.

## Getting started

You need Windows 10 or 11, Farever installed, and Python 3.13.

```
py -m pip install pillow frida==17.18.0 pywebview
py meter/farever_book.py
```

On launch, the app checks the game's data and regenerates `analysis_out/`
when it is missing or out of date.

## How it is organised

* `frida/meter_hook.js`: the hook loaded into the game with Frida. It reads
  memory and intercepts a few functions, then sends what it reads to the app.
* `meter/`: the app in Python. `farever_book.py` starts it, and the docstring
  at its top lists each module's role. `meter/web/` is the window's interface,
  `native_overlay.py` the overlays.
* `hltools/`: the tools that read the game's files (HashLink bytecode, data,
  levels, images) and generate `analysis_out/`. `build_targets.py` finds the
  game functions the hook uses, `emit_offsets.py` the field offsets it reads.
* `packaging/`: the build of the executable and the installer.

## After a game update

The most frequent work. The app regenerates its data by itself when the game
changes. When a module breaks, the cause is usually a game function or a field
that moved or was renamed: run the `hltools/` tools again, and adjust
`build_targets.py` or `emit_offsets.py` where they fail to find what they
look for.

## Proposing a change

**If you are not a collaborator of the repository:**

1. Fork the repository and create a branch from `main`.
2. Make one change per pull request, and test it in the game.
3. Open a pull request to `main`, describing what it does and how you tested
   it.

**If you are a collaborator** (you were added to the repository), no fork is
needed:

1. Start from an up-to-date `main`, and create a branch named after what you
   do, like `fix/minimap-chests` or `feat/quests-filter`:
   ```
   git switch main
   git pull
   git switch -c fix/minimap-chests
   ```
2. Commit, push your branch, then open a pull request to `main`.
3. Merge it once it is tested in the game. When another collaborator is
   available, ask them to read it first.

Never push directly to `main`: it is what the next version is built from, so
it must always work.

**Good to know:**

* The app's texts are written in French in the code and translated in
  `meter/web/i18n/en.json`: add the English of every new text.
* Don't commit the files of `analysis_out/` that the app regenerated on your
  computer: they depend on your version of the game.
* Commit messages are written in French: what changes, in one short sentence.

## Releases

Collaborators publish the releases:

1. Raise `VERSION` in `meter/common.py`: the last number for fixes only
   (1.22.0 → 1.22.1), the middle one when there is something new (1.22.1 →
   1.23.0).
2. Build the installer with `packaging/build.ps1` (PyInstaller and Inno Setup,
   see the top of the file).
3. Create a GitHub release tagged `v<version>`, attach
   `FareverBook-<version>-Setup.exe`, and write its notes like the previous
   releases: English then French, sections ✨ New, 🔧 Changes, 🗑️ Removed,
   🐛 Fixes, and the installer's SHA-256 at the end.

The app's update button reads the latest release of this repository: once
published, every player is offered the new version.

## License

By contributing, you agree that your contribution is published under the
[GPL-3.0](LICENSE) license, like the rest of the code.
