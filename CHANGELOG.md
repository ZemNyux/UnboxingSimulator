# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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

[Unreleased]: https://github.com/ZemNyux/UnboxingSimulator/compare/v0.1.0-alpha.1...HEAD
[0.1.0-alpha.1]: https://github.com/ZemNyux/UnboxingSimulator/releases/tag/v0.1.0-alpha.1
