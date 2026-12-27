# Crate milestone

## Studio setup

Start Rojo with `rojo serve default.project.json` and connect the Studio plugin.

Create a Part directly under Workspace named `CrateSpawnZone`. For the existing Baseplate, use Position (0, 4, 0), Size (80, 12, 80), and Orientation (0, 0, 0). Set Anchored true, Transparency 1, CanCollide false, CanTouch false, and CanQuery false. This volume spans the Baseplate surface at Y = 0. Position it over clear, level ground if your map differs. Keep its orientation zero. Save the place in Studio. The zone is authored in Studio and must be present in each place using this code.

The server waits for this zone and creates its own MilestoneCrates folder. It samples the zone, checks ground support and overlap, and fills up to eight slots. If space is blocked, it retries. Each destroyed slot becomes eligible after four seconds and is filled on the next one-second spawn tick when a valid position exists.

## Playing

Press Play, equip Starter Hammer from the hotbar and click a crate once. The character approaches and attacks automatically. The weapon is a simple handleless Tool. Crate labels display health. The HUD displays session coins. Death gives a fresh starter weapon while retaining coins. Coins load from a versioned DataStore record and are saved during play and on exit.

## Configuration and responsibilities

All approved balance values, dimensions, spawn timing, placement attempts, and clearance live in src/server/Crates/CrateConfig.luau. CrateSpawner owns placement and replenishment. CrateService owns health, hit validation, and reward rolling. The server entry point owns session balances and starter weapons. The client entry point handles input and presentation.

CrateService checks registered targets, living characters, the exact server-issued equipped weapon, cooldown, surface distance, and line of sight. A lethal hit removes the registry entry before granting coins, with no yield between those operations. Later requests for that crate therefore have no eligible target. Range validation uses the character position observed by the server. Character movement validation remains outside this milestone.

## Studio verification

1. Start a solo test and confirm up to eight crates appear within the zone and clear of scenery. Obstruct the zone and verify spawning waits instead of forcing overlap.
2. Equip the weapon. Confirm Small, Medium, and Large take 3, 9, and 21 hits. Click rapidly and confirm the cooldown limits damage.
3. Attack from beyond six studs, through a wall, and with the weapon unequipped. Confirm health stays unchanged.
4. Destroy each size and verify rewards fall within 4–6, 14–20, and 35–49 coins respectively. Check replenishment after four seconds plus up to one spawn tick.
5. Start a two-player local server. Have both players attack a nearly destroyed crate together. Confirm only the final valid attacker receives one reward and only one replacement appears.
6. Reset a character and confirm coins remain and the weapon returns. End the session and start again to confirm balances begin at zero.

## Validation status

Rojo successfully built the project. Live Studio play and multiplayer tests are still required. A standalone Luau analyzer was unavailable in the development environment.

## Automatic combat verification

Hover over a crate and confirm a white outline appears only on that crate. Click once and confirm approach, repeated swings every 0.6 seconds, server-confirmed health loss, and final-hit coins. Switch targets by clicking another crate. Move with keyboard, left-side touch controls, or the gamepad left stick to cancel. Unequip, die, or destroy the target and confirm combat stops. Test an obstructed target and confirm navigation times out rather than continuing indefinitely.

Run a two-player Studio test with both players targeting the same crate. Verify each player's cooldown remains independent and exactly one final-hit reward is awarded. Check that crates remain targetable and visible while players can pass through them. In the server Output, spawn diagnostics print each rolled size, placed count, failed rolls, and failed position attempts. Compare roll and placement totals over time to detect size-dependent placement failures.

The approach uses direct Humanoid movement with a 12-second navigation limit and a 2.5-second stalled or blocked limit. It does not route around complex obstacles. Mouse targeting is intended for desktop play, while the cancellation controls also cover touch and gamepad movement.

## Coin persistence testing

Publish a separate test experience for persistence checks. In Studio, open File > Experience Settings > Security, enable **Enable Studio Access to API Services**, and save. Studio uses the dedicated `UnboxingPlayerData_v1_Studio` store, while live servers use `UnboxingPlayerData_v1`. For the safest test, use a separate published experience because Studio API access can reach real stores in that experience. [Roblox DataStore guidance](https://create.roblox.com/docs/cloud-services/data-stores)

1. Start Play in the test experience, wait for the coin label to finish loading, destroy a crate, and record the balance.
2. Stop Play and start again with the same account. Confirm the balance loads. Wait more than 60 seconds after another reward and repeat to check autosave.
3. Test with two Studio clients. Each account should retain its own balance after the server stops.
4. To simulate a load failure, turn off Studio API access in the test experience. The player should be removed with a load error before earning coins. Re-enable access and confirm the previous balance still loads.
5. Check Studio Output for retry warnings if DataStore operations fail. Server shutdown waits for pending player saves, within Roblox's shutdown time limit.

The stored record has version 1, coins, and a short session lock. A second server refuses to load a record with an active lock, avoiding concurrent writes from two sessions. A failed load prevents play and never initializes a zero-coin save. Failed final saves can still leave the latest coins unsaved if Roblox DataStore remains unavailable through all retries and shutdown.
