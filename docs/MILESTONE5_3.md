# Milestone 5.3: player statistics and ranks

## Data and responsibilities

- `PlayerDataService` owns lifetime `boxesOpened` alongside coins, hats, and equipment in the existing version 1 DataStore record. Older records without the field load as zero. The final-hit award adds one box in memory and the existing periodic/final saves persist it.
- `PlayerStatsService` creates Roblox `leaderstats` only after a successful profile load. Coins and Boxes mirror server-owned player data. Damage is calculated from the starter weapon and equipped hats using `HatService`. Lvl Bonus is zero until its gameplay rules are approved.
- `RankConfig` contains ordered thresholds, titles, and colors. The rank is always derived from BoxesOpened; it is never stored separately.
- `RankDisplayService` shows the derived rank and player name above each loaded character. `RankBoardUI` renders the same rank list on a Studio-authored board part and highlights the local player's rank.

## Studio board placement

Create one ordinary **Part** directly under **Workspace** and name it exactly `BoxesOpenedBoard`. Recommended starting-world placement for the existing centered spawn zone:

| Property | Value |
| --- | --- |
| Position | `0, 8, -90` |
| Size | `20, 14, 1` |
| Orientation | `0, 0, 0` |
| Anchored | `true` |
| CanCollide | `false` |
| CanTouch | `false` |
| CanQuery | `false` |
| Transparency | `0` |
| Material | `SmoothPlastic` |
| Color | dark blue or charcoal |

The board UI is drawn on the part's **Back** face, toward positive Z and the existing crate zone. Move or rotate the part if the Studio-built map differs. Keep it directly under Workspace so the client can find it. The board is optional for gameplay; without the part, combat and statistics still run.

## Studio verification

1. Synchronize the Rojo project and confirm `RankConfig`, both server progression modules, and the client board module appear in their existing mapped locations.
2. Publish the test place if needed. In Studio, open **Game Settings → Security**, enable **Studio Access to API Services**, and save. Use the separate Studio DataStore already configured by `PlayerDataService`; avoid changing live records.
3. Add `BoxesOpenedBoard` as above. Start Play. Confirm the native leaderboard shows Damage, Lvl Bonus, Coins, and Boxes. Confirm Boxes starts at the saved value, the overhead rank appears, and the board shows all 20 thresholds.
4. Destroy one crate. Confirm Coins increases by its reward and Boxes increases by exactly one. Damage must continue to reflect equipped hat bonuses. Equip or remove a hat and confirm Damage changes in the leaderboard.
5. Open at least ten crates on a fresh test profile. Verify the rank changes from Noob Unboxer at 0–9 to Fresh Unboxer at exactly 10, including the overhead label and board highlight. Repeat around 25 for Box Cutter if practical.
6. Stop Play, start again, and verify Boxes, coins, hats, and equipment return with their previous values. Reset the character and confirm the same rank appears once above the new character.
7. Run a two-player Studio session. Have both attack the same almost-destroyed crate. Confirm only the final valid hitter gains one Box and the reward; the other player's Boxes does not change. Switch targets and continue combat to check existing behavior.
8. For threshold display checks without changing saved progress, use the Studio **Server** command bar during one-player Play. Run `game.Players:GetPlayers()[1]:SetAttribute("BoxesOpened", 10)`, then repeat with `9`, `24`, `25`, and other boundaries. This tests leaderboard and display only; it does not alter the authoritative saved counter and the next earned crate restores the actual value.

Live Studio results must be recorded separately from the Rojo build and static review.
