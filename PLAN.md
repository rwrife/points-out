# Plan

## Scope and architecture
- `core/`: pure GDScript rules (board, routes, departures, point flipping, undo) with no scene dependencies
- `core/solver.gd`: breadth-first search over (trams remaining, point states); used by tests to prove every level solvable
- `levels/`: JSON level files with a schema version
- `scenes/`: board, level select, settings
- Data model: Level {id, width, height, tiles[], trams[{id, cell, heading}]}; Progress {level id: solved, fewest undos}

## Rules
A tram drives forward along the track. At a point tile it takes the branch currently set. If it reaches an exit without meeting another tram it leaves and every point it crossed flips; otherwise the move is refused and nothing changes.

## Tech and UX
Godot 4 (current stable), GDScript, Compatibility renderer. Flat primitive shapes. The set branch of each point is always drawn clearly; colour is never the only cue. Large touch targets, mouse, and keyboard (arrows, Enter, U undo, R restart). Layout adapts to portrait and landscape.

## Outside services, export, permissions
None. No network. Progress is a local JSON file that can be reset from settings.

## Testing
Headless unit tests for rules and undo, solver check over all levels, screenshot tests at phone and desktop sizes.

## Packaging and release
Identifier `com.infinityball.pointsout`. Windows export first, Android second. `.github/workflows/release.yml` runs on `v*` tags or manual dispatch on `windows-latest`, exports, and publishes a GitHub release.

## Milestones
M1 skeleton, M2 rules and solver, M3 board and levels, M4 UI and packaging, M5 release.

## Risks and non-goals
The flip rule may make boards hard to read (mitigate with route preview) or too easy (the solver reports solution counts). Non-goals are listed in the README.
