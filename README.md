# Karma

A 2D game built with Godot 4.8.

## Play
https://iliox.github.io/karma/ (landscape only)

## Run
Open `project.godot` in Godot, then press F5.

## Controls
| Action | Keys |
| --- | --- |
| Move | A / D, arrow keys, left stick |
| Jump, press again in the air to dash | Space, W, Up, gamepad A |
| Pause | Esc, gamepad Start |

## Menu
Start, then pick a character. How to play explains the rules.

## Leaderboard
Ranked by karma, then time, and shared by all players through Supabase
(`scenes/ui/leaderboard_config.gd`). The table is defined in `docs/leaderboard.sql`.

## Level 1
Cross the logs to the plate of momos. Flames, pointy grass, Pahadia the ghost and falling all kill.
It takes over two minutes, with three checkpoints. Gold coins are karma; dying returns the ones picked up since the last checkpoint. The orbs hang high over gaps. The blue orb shields you for 5 seconds (not from falling). The weed scrambles the screen for 5 seconds.
Touch buttons are on screen for phones.

## Layout
- `autoload/` global singletons (`Events` signal bus, `Game` state)
- `scenes/` scenes, each next to its script
- `assets/` sprites, audio, fonts

## Publish the web version
Export the "Web" preset to `build/web/`, then push that folder to the `gh-pages` branch.
