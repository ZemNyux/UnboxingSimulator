# Unboxing Simulator

Unboxing Simulator is a Roblox game built with Luau and Rojo. Players target crates for automatic melee attacks, collect coins and hats, equip up to three hats, and advance through ranks earned by opening boxes.

## Implemented features

- Weighted Small, Medium, and Large crate spawning in a designated starting-world area, with up to 35 active crates.
- Click-to-target navigation and automatic combat. The server validates attacks and decides damage, final-hit rewards, and hat drops.
- Persistent coins, hat quantities, three equipment slots, and lifetime BoxesOpened, protected by session locks. Duplicate hats can be equipped up to the owned quantity; bonuses add together.
- Simple 3D Common Cap and Rare Crown visuals attached to the character, including after respawn.
- Responsive hat inventory, HUD, reward notifications, and contextual crate health bars.
- Native Roblox leaderboard for Damage, Lvl Bonus (currently zero), Coins, and Boxes. Twenty box-count ranks appear above characters and on an in-world board.

The UI and hat models are placeholders. There are no weapon shops, additional worlds, gems, perks, pets, or trading yet. Navigation uses direct Humanoid movement and does not route around complex obstacles.

## Technology and architecture

Roblox Studio runs the game. Rojo maps `src/server` to `ServerScriptService.Server`, `src/client` to `StarterPlayer.StarterPlayerScripts.Client`, and `src/shared` to `ReplicatedStorage.Shared`. The server owns spawning, combat outcomes, rewards, equipment validation, ranks, and saved data. The client handles targeting, navigation, and presentation. Shared modules define crate geometry, hat metadata, and rank thresholds. See [architecture](docs/ARCHITECTURE.md), [game design](docs/GAME_DESIGN.md), and [development instructions](AGENTS.md).

Player data remains in the version 1 store. Older records without three-slot equipment or BoxesOpened are migrated on load without discarding coins or hats. Studio uses a separate DataStore name from live servers.

## Local setup

1. Install Roblox Studio and Rojo. Open a published test experience in Studio.
2. From this directory run `rojo serve default.project.json` and connect the Studio Rojo plugin.
3. Create or verify **Workspace → CrateSpawnZone** using the exact [spawn-zone setup](docs/MILESTONE5_1.md). Create or verify **Workspace → BoxesOpenedBoard** using the [rank-board setup](docs/MILESTONE5_3.md). These two Studio-authored Parts are **not** in `default.project.json` or Git; save them in each Studio place that uses this code. Rojo supplies the Baseplate and Lighting configuration.
4. For persistence tests, enable **Game Settings → Security → Studio Access to API Services** in the published test experience. Use a separate test experience to keep Studio testing away from production player data.
5. Play in Studio and follow the milestone checks in [Milestone 5](docs/MILESTONE5.md), [Milestone 5.1](docs/MILESTONE5_1.md), [Milestone 5.2](docs/MILESTONE5_2.md), and [Milestone 5.3](docs/MILESTONE5_3.md).

Run `rojo build default.project.json --output UnboxingSimulator.rbxlx` to validate the project mapping and produce a local place file. The generated file is ignored by Git. This build does not include the two Studio-authored Parts.

## Development workflow

`main` holds tested development versions. Use `feature/*` for gameplay work, `fix/*` for corrections, and `docs/*` for documentation. Make Conventional Commits on a branch and merge verified changes through a pull request. Record user-visible changes in [CHANGELOG.md](CHANGELOG.md).

The latest tested release is `v0.2.0-alpha.1`. Its scope and limitations are listed in the changelog.
