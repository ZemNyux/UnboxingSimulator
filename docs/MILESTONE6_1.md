# Milestone 6.1: weapons and interactive showroom

## Catalog and save migration

| ID | Weapon | Base damage | Attack interval | Price |
| --- | --- | ---: | ---: | ---: |
| `starter_hammer` | Starter Hammer | 10 | 0.60 s | Free |
| `wooden_sword` | Wooden Sword | 15 | 0.55 s | 150 |
| `iron_sword` | Iron Sword | 25 | 0.50 s | 500 |
| `steel_sword` | Steel Sword | 40 | 0.45 s | 1,500 |
| `golden_sword` | Golden Sword | 65 | 0.40 s | 5,000 |

The version 1 player record now adds `ownedWeapons` (ID-to-true map) and `equippedWeaponId`. A record missing these fields receives Starter Hammer ownership and selection. Existing coins, hats, three hat slots, BoxesOpened, and lock fields remain in the same DataStore names. Invalid present weapon data fails loading rather than resetting progress. A purchase deducts coins and grants ownership without yielding, then requests a serialized save. `Accepted` means usable this session; `Saved` means the corresponding revision reached DataStore. `SavePending` means the session keeps the purchase while ordinary saves continue to retry. The server-owned `WeaponSaveState` attribute keeps this distinction visible after closing and reopening the shop.

## Reproducible shop placement

No manual Studio Parts are required for this milestone. On server startup, `ShopWorld` builds `Workspace.WeaponShop` and `Workspace.WeaponShopZone` from the Rojo source. It places the showroom around **(125, 0, 0)** and the invisible entry volume at **(95, 4, 0)**, Size **(14, 8, 14)**. A yellow circular `YellowEntrance` part marks the trigger on the floor. Five pedestals and separate display weapon models sit at Z = -20, -10, 0, 10, 20. A Weapons sign and decorative merchant are included.

This placement is east of the documented crate spawn area (X = -80 to 80) and away from the BoxesOpenedBoard near (0, 8, -90). The project does not contain the Studio-authored map, so verify the actual place before Play. The generator checks its planned footprint, including non-queryable Parts, and samples for clear, level ground. If occupied or unsupported, it warns in Server Output and leaves existing Studio objects untouched. Adjust `CENTER` and `ENTRANCE` in `ShopWorld.luau` to a clear location outside the crate area, restart Play, and confirm the yellow circle and invisible zone move together. Do not add a duplicate shop manually. Re-start Play after Rojo changes to regenerate the model.

The yellow circle marks the horizontal activation boundary described in [Milestone 6.2](MILESTONE6_2.md). The server validates the player's live HumanoidRootPart inside `WeaponShopZone` on each purchase or equipment request. Entering the volume opens the local showroom automatically. The close button keeps it closed until the player leaves and reenters. Camera and movement state restore on close, death, or zone removal.

## Studio test checklist

1. Open a **published test place**, enable Studio API access, connect Rojo, and start Play. Confirm Server Output has no `[WeaponShop] Planned area is occupied` warning. Inspect `Workspace.WeaponShop`: one structure, five pedestals, five models in `Displays`, colored enclosures, sign, merchant, yellow entrance, and `Workspace.WeaponShopZone`.
2. Use an old Studio test profile. Confirm coins, hats, three hat slots, BoxesOpened, and Starter Hammer load unchanged. Confirm the selected weapon is equipped automatically. Stop and start Play again to check migration and no duplicate Tools.
3. For purchase tests, use a test profile with enough coins. In a disposable Studio test profile only, the **Server** command bar can credit coins with `require(game.ServerScriptService.Server.Data.PlayerDataService).award(game.Players:GetPlayers()[1], 7150, nil)`. This also adds one test BoxesOpened; do not use it on production data.
4. Walk into the yellow entrance. Confirm auto-combat stops, walking pauses, the camera frames the first pedestal, and the showroom controls appear. Select Previous and Next; check smooth camera moves, correct name, damage, interval, price, and smaller viewport layout.
5. Buy each nonstarter weapon. Confirm its price is deducted once, it becomes owned and auto-equipped, damage updates in HUD and leaderstats, and the UI first reports session acceptance and later a confirmed save. Try buying a more expensive weapon without buying earlier ones.
6. Try a purchase without enough coins and repeat the same purchase request quickly. Confirm no negative balance or duplicate charge. In a Studio **Client** command bar, first run `game.ReplicatedStorage.WeaponActionResult.OnClientEvent:Connect(function(status) print("Weapon result:", status) end)`. From outside the zone, run `game.ReplicatedStorage.WeaponAction:FireServer("Buy", "wooden_sword")`; confirm `OutOfRange`. Enter the zone and send `"Equip"` with an unowned ID; confirm `NotOwned`.
7. Inside the shop, switch among owned weapons for free. Confirm exactly one issued Tool exists, its Handle and decoration follow the hand, and old attack movement/Grip does not continue. Attack a crate immediately after switching to a faster weapon; confirm the previous weapon's cooldown deadline still applies.
8. Break Small, Medium, and Large crates with each weapon. Confirm health decreases by weapon base damage plus the three equipped hat bonuses, final-hit rewards remain single, and attack pacing matches the catalog. Check two players attacking the same crate.
9. Close while standing on the entrance. Confirm camera, walking, and crate targeting return without resuming the previous target. Wait inside: the shop must stay closed. Leave and reenter: it opens once. Repeat with death, respawn, and temporary shop-zone removal in Studio.
10. Stop Play and rejoin. Confirm coins, owned weapons, selected weapon, hats, equipment slots, and BoxesOpened persist. Inspect Server Output for final-save/lock messages. If a purchase reports `SavePending`, do not claim that purchase survived until a later confirmed save or a successful rejoin test.

Rojo build and static review cannot confirm live camera behavior, map clearance, DataStore calls, or multiplayer timing; these require Studio play.
