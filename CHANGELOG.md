# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0-alpha.1] - 2026-12-27

### Added

- Shared weapon catalog with Starter Hammer, Wooden Sword, Iron Sword, Steel Sword, and Golden Sword. Each has configured base damage and attack interval.
- Server-authoritative purchases and equipment, with persistent ownership and selected weapon. The selected weapon restores after respawn.
- A source-generated showroom with five interactive displays, camera browsing, and ownership colors specific to each player.
- Affordability, purchase acceptance, and save-status feedback.
- GitHub Actions validation for the project JSON, repository integrity, whitespace, and Rojo build.

### Changed

- Combat, HUD, and leaderstats use the selected weapon's base damage plus bonuses from all equipped hat slots.
- Improved placeholder weapon silhouettes, local showroom lighting, camera framing, and browsing controls.
- Separated showroom scenery, display models, and camera anchors so a Studio-authored model can replace the generated visuals.

### Fixed

- Switching weapons preserves the previous attack's server cooldown deadline.
- Removed overlapping permanent display labels and oversized browsing controls.
- The shop hides the Roblox hotbar while browsing and restores its previous state on exit or character reset.
- Camera framing accounts for the full exhibit and viewport size. Shop exit cancels the camera transition and restores gameplay controls.

### Known limitations

- Weapon models and showroom art are placeholders, and the economy balance is provisional.
- Direct navigation does not route around complex obstacles. Full multiplayer and load testing are pending.
- Immediate DataStore saves can fail during service outages. A purchase marked save pending is active in its current session, with later save attempts.
- New worlds, gems, pets, perks, and trading are outside this release.
- `CrateSpawnZone` and `BoxesOpenedBoard` still require the documented Roblox Studio setup.

## [0.2.0-alpha.1] - 2026-12-27

### Added

- Three simultaneous hat equipment slots, including duplicate hats up to the owned quantity and cumulative damage bonuses.
- Placeholder 3D hat equipment that follows the character and restores after respawn.
- Responsive inventory, improved HUD, and queued hat-drop notifications.
- Expanded crate spawning with a maximum of 35 active crates.
- Persistent lifetime BoxesOpened statistic and native Roblox leaderstats for Damage, Lvl Bonus (zero), Coins, and Boxes.
- Twenty configured unboxing ranks, a character rank display, and an in-world progression board.

### Changed

- Improved crate placement checks and spawn throughput for the expanded starting area.
- Replaced permanent crate HP labels with contextual hover and target health bars.
- Improved hat attachment alignment, equipment persistence, combat targeting, and visual feedback.

### Fixed

- Vertical stacking of equipped hat visuals and potential duplicate visuals when changing equipment or respawning.
- Overlapping permanent crate HP labels.

### Known limitations

- Hat models and interface art are placeholders.
- Placeholder hats share head-relative attachment positions; bespoke per-slot visual layout remains future work.
- `CrateSpawnZone` and `BoxesOpenedBoard` are authored and saved in Roblox Studio; they are documented but not included in the Rojo build.
- No weapon shop, additional worlds, gems, perks, pets, or trading.
- Navigation uses direct Humanoid movement and does not route around complex obstacles.

## [0.1.0-alpha.1] - 2026-12-27

### Added

- Weighted random spawning for Small, Medium, and Large crates.
- Click-to-target navigation and automatic melee combat.
- Server-authoritative damage, crate destruction, coin rewards, and hat rolls.
- Coin balances persisted across sessions.
- Common and Rare hat drops with configured rarity probabilities.
- Hat inventory, duplicate quantities, one equipped hat, and persistent hat data.
- Server-calculated damage bonuses from equipped hats.
- Basic crate health, coin, and hat inventory UI.

### Fixed

- Session lock release during final save and shutdown.
- Client and server melee distance calculations now use the same crate surface geometry.
- Character positioning around Large crates and repeated selection of the same target.
- Starter Hammer Grip rotation accumulation across attacks.

### Known limitations

- UI and hat presentation are placeholders. Hats have no wearable visuals.
- No weapon shop or additional worlds.
- No gems, perks, pets, or trading.
- Navigation uses direct Humanoid movement and does not route around complex obstacles.

[Unreleased]: https://github.com/ZemNyux/UnboxingSimulator/compare/v0.3.0-alpha.1...HEAD
[0.3.0-alpha.1]: https://github.com/ZemNyux/UnboxingSimulator/compare/v0.2.0-alpha.1...v0.3.0-alpha.1
[0.2.0-alpha.1]: https://github.com/ZemNyux/UnboxingSimulator/compare/v0.1.0-alpha.1...v0.2.0-alpha.1
[0.1.0-alpha.1]: https://github.com/ZemNyux/UnboxingSimulator/releases/tag/v0.1.0-alpha.1
