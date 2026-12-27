# Unboxing Simulator

Unboxing Simulator is a Roblox game built with Luau and Rojo. Players select crates, approach and attack them automatically, earn coins and hats, and equip one hat for a damage bonus.

## Current features

- Weighted spawning of Small, Medium, and Large crates in a designated starting-world area
- Automatic melee combat with server-validated targets, reach, cooldown, damage, and final-hit rewards
- Session coin balance with DataStore persistence and session-lock recovery
- Independent Common and Rare hat drops, duplicate hat quantities, and one equipped hat
- Persistent hat inventory and equipment with server-calculated damage bonuses
- Basic crate health, coin balance, and hat inventory UI

The UI and hats use placeholder presentation. Wearable hat models, shops, additional worlds, gems, pets, perks, and trading remain future work.

## Technology and architecture

Roblox Studio runs the game. Rojo maps `src/server` to `ServerScriptService.Server`, `src/client` to `StarterPlayer.StarterPlayerScripts.Client`, and `src/shared` to `ReplicatedStorage.Shared`. The server owns spawning, combat outcomes, rewards, and player data. The client handles targeting, navigation, and UI. Shared modules contain crate geometry and public hat definitions. See [architecture](docs/ARCHITECTURE.md), [game design](docs/GAME_DESIGN.md), and [development instructions](AGENTS.md).

## Local setup

1. Install Roblox Studio and Rojo, then open a published test experience in Studio.
2. From this directory run `rojo serve default.project.json` and connect the Studio Rojo plugin.
3. Create `Workspace.CrateSpawnZone` following [crate setup](docs/CRATE_MILESTONE.md). The existing Baseplate and Lighting settings come from `default.project.json`.
4. For persistence testing, enable **Studio Access to API Services** in the test experience's Security settings. Studio uses a separate data store name. Use a separate published test experience to keep test data away from live player data.
5. Play in Studio. Follow the [Milestone 4 test procedure](docs/MILESTONE4.md) for combat, hats, multiplayer, and persistence checks.

Run `rojo build default.project.json --output UnboxingSimulator.rbxlx` to validate the project mapping and produce a local place file. The generated file is ignored by Git.

## Development workflow

`main` holds tested development versions. Create `feature/*` branches for gameplay work, `fix/*` branches for corrections, and `docs/*` branches for documentation. Use Conventional Commits and merge verified changes into `main`. Record user-visible changes in [CHANGELOG.md](CHANGELOG.md).

The current tested snapshot is `v0.1.0-alpha.1`. See the changelog for its scope and limitations.
