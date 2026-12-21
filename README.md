# Points Out

A Godot puzzle game where you send trams out of a crowded depot, and every departure flips the points for the ones left behind.

> Status: planning scaffold. Nothing is playable yet.

## Motivation
"Tap to clear the board" puzzles are popular and easy to pick up, but most only ask which piece is unblocked right now. Points Out adds one rule: each tram that leaves flips the switches it crossed. Order now changes the routes, not just the traffic.

## Target users
Players who like short logic puzzles with no timers and no guessing: a board in one to five minutes, by mouse, touch or keyboard.

## Use cases
- A quick puzzle on a phone during a wait.
- A calm desktop break with a mouse.
- Replaying a board to solve it with no undos.

## Workflow
1. Pick a depot level.
2. Tap a tram to preview its route through the current points.
3. Send it. If the route is clear it leaves, and the points it crossed flip.
4. Empty the depot. Undo or restart at any time.

## MVP features
- Grid depot with straight track, curves and two-way points
- Route preview, send, undo, restart
- 30 hand-checked levels, each verified solvable by an automated solver
- Level select with saved progress
- Windows and Android builds

## Non-goals
Ads, purchases, accounts, leaderboards, timers, energy systems, iOS or macOS builds, generated art or audio.

## Privacy, permissions and data
No data leaves the device. Progress and settings are saved in Godot's `user://` folder. The Android build requests no permissions.

## Status and milestones
- [ ] M1 Project skeleton and CI
- [ ] M2 Rules engine and solver
- [ ] M3 Playable board and levels
- [ ] M4 Adaptive UI, settings and packaging
- [ ] M5 Release 0.1.0 with screenshots and quickstart

## Developer quickstart
Install [Godot 4.8](https://godotengine.org/download) and open `project.godot`. The main scene is empty for now.

Run the headless tests (also run by CI on every pull request):

```
godot --headless --path . --import
godot --headless --path . -s tests/run_tests.gd
```

## Screenshots
Placeholder. The MVP release must replace this with real captures of the running game in `docs/screenshots/`.

## Quickstart for users
Not released yet. The MVP release must describe here how to download or install, run, and play the first level.

## Idea origin
Track: game. Store chart scan, December 2026: tap-to-escape and logic puzzles (for example Arrows – Puzzle Escape, Meowdoku) sit high in puzzle rankings ([Similarweb](https://www.similarweb.com/top-apps/google/games/puzzle/top-free/), [Appfigures](https://app.appfigures.com/top-apps/google-play/united-states/games/puzzle)). Angle: a novel variation, with original name, rules twist and levels.
