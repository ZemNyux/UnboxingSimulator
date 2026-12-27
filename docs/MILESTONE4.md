# Milestone 4 verification

## Combat findings

The previous click handler read Mouse.Target when the button was released, so moving the pointer during a click could select nothing or another crate. Clicking the current target restarted navigation timers. The inside-crate check considered only the root point and used a narrow margin, which could leave the character footprint inside a large non-blocking crate. The navigation goal and attack threshold also needed room for Humanoid MoveTo's arrival tolerance.

Selection now reads on mouse press and ignores a second click on the same crate. The approach uses crate dimensions, a root clearance margin, and a goal slightly inside the accepted melee distance so MoveTo can complete without leaving the player too far away. A character already within the crate footprint gets an outward goal. The existing single Heartbeat loop handles one target at a time. Selection changes cancel the active swing and invalidate its completion callback. Server rejection messages are rate-limited to one warning per reason every five seconds per player.

## Hat system

Common Cap (`common_cap`) adds 2 damage. Rare Crown (`rare_crown`) adds 5 damage. These are stable saved IDs and functional inventory entries, with no wearable accessory assets. Each destroyed crate always awards coins and independently rolls at most one hat. Small crates have 7% Common and 1% Rare chances, Medium have 18% and 5%, Large have 31% and 12%. Copies accumulate in the inventory. The server validates equip requests, and only one hat can be equipped.

Existing version 1 records with coins alone load with an empty inventory. The first save adds `hats` and `equippedHat` fields while retaining the same store name, version, lock, and existing coins.

## Studio test procedure

1. In the published test experience, enable Studio API access and confirm the existing crate spawn zone is present. Start Rojo and connect Studio.
2. Equip Starter Hammer. Click Small, Medium, and Large crates once from each side and from diagonal approaches. Move the mouse away during each click. Confirm the character stays outside the crate footprint, faces the crate, and attacks repeatedly.
3. Click the same crate repeatedly while approaching, then switch to another. Confirm there is only one active target. Move manually, unequip, and reset the character in separate runs. Confirm combat stops and normal rotation returns.
4. In a two-player local server, attack the same crate. Confirm only the final valid attacker receives the coins and any hat. Check the server Output for rate-limited `[CrateCombat]` rejection reasons when a hit is invalid.
5. Continue breaking crates until each hat appears. Check quantities, rarity, and bonuses in the Hats panel. Equip Common Cap, then Rare Crown, and confirm damage rises from 10 to 12 and 15 respectively. Click the equipped hat to remove it and confirm damage returns to 10.
6. Stop Play and start again with the same account. Confirm coins, hat quantities, and equipped hat return. Repeat after another hat reward and after unequipping.
7. For a coin-only migration check, use an existing test account with a version 1 coin record and no hat fields. Confirm its coins load unchanged and its hat panel starts empty. Do not edit production records for this test.

The Rojo build verifies the project graph. Live Studio interaction, persistence, and multiplayer behavior require the above play tests.
