# Milestone 5.1 Studio setup and verification

## Spawn zone

The Rojo project defines a 512 × 512 stud Baseplate at Position (0, -10, 0), with its top at Y = 0. The current crate zone is authored in Studio and is not part of Rojo. In Explorer, insert an ordinary **Part** directly under **Workspace** and name it exactly `CrateSpawnZone`, or select the existing Part with that name. Set Anchored `true`, Transparency `1`, CanCollide `false`, CanTouch `false`, and CanQuery `false`. Set Size to (160, 12, 160), Position to (0, 4, 0), and Orientation to (0, 0, 0). Save the place.

If your Studio-built map differs from the Rojo Baseplate, inspect the whole 160 × 160 footprint before resizing the zone. Place it above a continuous, level, queryable floor with space clear of walls and other scenery. The server checks up to five spawn slots per one-second tick, so the initial 35 crates take several ticks to fill. It checks ground under each crate's center and corners and rejects overlapping placements. The server does not change the map or zone automatically.

## Equipment and migration tests

1. Start Play using an existing test account. Confirm coins and hat quantities load. A record with the old single `equippedHat` value should display that hat in slot 1. Stop and restart Play to confirm it remains in slot 1 without creating another copy.
2. Acquire at least three owned hat copies. Equip one in each slot. Confirm the inventory shows owned, equipped, and available counts, and the HUD shows the summed damage bonus.
3. With two Rare Crowns and one Common Cap, equip Rare in slots 1 and 2 and Common in slot 3. Confirm total damage is 22 with the Starter Hammer. A third Rare Crown request with only two owned copies must be rejected by the server.
4. With all slots full, select a new hat. Confirm the UI asks for a slot to replace. Choose a slot and replace its hat. Unequip one slot and confirm the other two stay equipped.
5. Inspect the character in Explorer for at most one `EquippedHatVisual1`, `EquippedHatVisual2`, and `EquippedHatVisual3`. Confirm each follows the head. Unequipping one slot removes only that model. Reset the character and confirm all equipped visuals return once.
6. Stop and restart Play. Confirm coins, hat quantities, and three equipped slots persist. Repeat with an old coin-only test record if available.

## Crate and multiplayer tests

1. Wait several spawn ticks, then confirm up to 35 crates appear across the enlarged zone. Count them under `Workspace > MilestoneCrates`. Check the edges and several large crates for ground support and visual clearance.
2. Break crates rapidly with two players. Confirm replacements appear after about 1.5 seconds plus the next spawn tick and the shared active count never exceeds 35.
3. Attack each crate size from different directions. Confirm targeting, non-blocking crates, server-validated damage, and a single final-hit reward. Hats must not obstruct mouse targeting, raycasts, or movement.
4. If the zone contains too little valid ground, the server may fill fewer than 35 slots. Move or resize the Studio zone only after checking the map. Spawn diagnostics can be enabled temporarily in `CrateConfig.luau`.

The Rojo build verifies the project mapping. Live Studio play is required to verify visual placement, DataStore migration, responsiveness, and multiplayer behavior.
