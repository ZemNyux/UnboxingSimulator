# Milestone 6.3 · Showroom composition

The generated showroom uses display-only weapon models, short pedestals, thin ownership outlines, nearly clear capsule shells, and local fill lighting. The browsing camera sits 22 studs from each exhibit. It starts at a 38-degree vertical field of view and widens when the exhibit bounds need more room on a narrow or short screen. Entry cuts to the first display. Browsing slides along the open aisle, including when wrapping between the end displays.

## Visual replacement contract

The generated placeholder remains the default. To replace it in Studio, create a Model named `WeaponShowroomVisuals` under ServerStorage. Set its pivot at the intended center of the showroom at floor height. On Play, the server clones it to Workspace as `WeaponShop` with its pivot at **(125, 0, 0)**. Use archived, anchored parts and reviewed meshes. The template must contain no scripts.

- `CameraAnchors/<weapon ID>` is an invisible anchored BasePart. Its Size encloses that display's pedestal and entire weapon. Its LookVector points from the viewer toward the backdrop, so the camera sits 22 studs in the opposite direction. Leave that viewing aisle clear, including the path between adjacent anchors and the path between the end anchors.
- `Displays/<weapon ID>` is the visible Model. It can use any reviewed geometry and has no dependency on the equipped Tool.
- `DisplayCases/<weapon ID>/ColorParts` optionally holds decorative BaseParts recolored for each viewer. Include it to keep ownership colors.
- Keep decorative scenery, lighting, and the entrance marker in the template. The yellow marker belongs 30 studs to the negative X side of the showroom pivot. Match the existing 14-stud horizontal trigger diameter. ShopWorld creates and positions the authoritative trigger separately.

Use the IDs in `WeaponConfig.Order` for all five displays. An invalid template falls back to procedural visuals. The generated site's clearance check still applies. Keep replacement art inside the existing footprint or review placement before expanding it.

## Studio checks

1. Sync Rojo to the published test place and start a new Play session. Enter the yellow circle and inspect the first, middle, and last displays in both directions, including wrapping. Confirm each weapon and pedestal is visible from top to bottom, the camera does not cross geometry, and neighboring cases are visible on wide screens.
2. Repeat in Device Emulator with portrait and short landscape viewports. Check the title, stat badges, availability states, arrows, Buy or Equip, Close, and status text. Rotate or resize while browsing.
3. Open and close with the Backpack hotbar enabled, then repeat with it disabled beforehand. In the client command bar, its state can be set with `game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)`. While browsing, reset the character and verify the previous hotbar state, camera, movement, HUD, and combat after respawn. Repeat with a forced zone exit.
4. With two test players, check that outline colors still reflect each player's own weapons. Buy or equip a weapon, exit, and attack a crate. Rejoin after a confirmed save to verify the shop's existing persistence flow.
