# Milestone 6.2: weapon showroom visual redesign

This milestone changes the presentation of the Milestone 6.1 shop. It does not change weapon prices, damage, attack intervals, purchase rules, saved records, or combat calculations.

## Generated showroom

`ShopWorld` creates the shop on the server each Play session from tracked Luau source. The center remains **(125, 0, 0)**. The five pedestals are in one row at Z = **-20, -10, 0, 10, 20**. Each has a translucent glass capsule and a thin colored front outline. The room has cream walls, a gray tiled floor, dark wood beams, blue windows, simple outdoor trees, and warm lights. There is one entrance sign and no permanent weapon-name labels over the displays. A native-Part merchant stands near the first display. No Toolbox assets or manual Studio objects are needed for this shop.

The circular yellow entrance marker is centered at **(95, 0.65, 0)** and spans roughly **14 studs** on a small tiled entrance apron. The invisible `Workspace.WeaponShopZone` remains centered at **(95, 4, 0)** with Size **(14, 8, 14)**. `ShopZoneGeometry.contains` now applies an elliptical horizontal boundary, so the client entry check and server transaction check match the visible circle. The zone still requires the player's live character to be within its vertical bounds.

The server generates neutral gray outlines. `ShopDisplayColors` changes those decorative parts on each client: blue for weapons in that player's `OwnedWeapons` attribute and red for other weapons. These local color changes do not grant ownership and are not used for server purchase checks. A second player can see different colors on the same displays. The client handles models that arrive after the ownership attribute and refreshes colors when ownership changes.

## Camera and interface

The selected display is viewed from the open side of the room. The camera aims at its weapon and uses a 58-degree field of view so neighboring displays can appear at the sides on standard screens. The existing tween, close, death, and zone-exit restoration remain in `ShopZoneController`. The regular HUD is hidden only while the showroom is open, then restored to its prior enabled state.

The shop UI leaves the 3D display visible: selected name at the top, a compact stats card to the right, navigation arrows and the purchase/equip action near the bottom, and a smaller Close button below. It continues to show ownership, affordability, processing, and save-status feedback from the existing player attributes and server responses.

## Studio verification

1. Connect Rojo to a **published test place** and start Play. Check Server Output for any `[WeaponShop]` placement warning. The shop is generated only if the documented footprint is clear and level; if it does not appear, inspect the actual Studio map before changing placement.
2. Inspect `Workspace.WeaponShop`: five separate pedestal assemblies, five models in `Displays`, five models in `DisplayCases`, cream walls, windows, trees, merchant, tiled floor, and one `WeaponsEntranceSign`. Confirm there are no permanent weapon-name BillboardGuis.
3. Walk toward the yellow circle from several directions. Confirm the showroom opens on the visible circle and stays closed just outside it. Close it, remain inside, then leave and reenter. Confirm the same open/close behavior as Milestone 6.1.
4. Browse all five weapons. Check that the selected weapon is centered, adjacent displays are visible where screen width permits, and the camera stays outside the capsules and walls. Check a narrow Studio viewport as well as a desktop-sized viewport. Confirm weapon name, damage, interval, price, Buy/Equip/Equipped, and insufficient-coin text remain readable.
5. With two test players who own different weapons, compare outline colors for the same case. Blue must mean owned **for that player**; red means unowned. Buy a weapon on one player and confirm only that player's outline changes. If both players have identical saved ownership, use separate test profiles or a separate test place to exercise this case.
6. Buy and equip a weapon. Confirm the cost is deducted once, the selected Tool is stable in the hand, current damage and hat bonuses remain correct, and the new ownership survives a confirmed save and rejoin. Attack crates after leaving the shop.
7. Close the UI, leave the circle, reenter, and respawn several times. Confirm camera, movement, HUD, and combat resume, the previous combat target does not resume, and neither the UI nor the shop model duplicates.

Rojo build and source review can verify mappings and implementation boundaries. Visual framing, small-screen readability, live replication, map clearance, and DataStore behavior still require the Studio checks above.
