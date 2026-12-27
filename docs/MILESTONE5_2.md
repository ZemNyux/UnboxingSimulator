# Milestone 5.2: hat alignment and crate health UI

## Implemented

- Equipped hat visuals use fixed, head-relative weld offsets rather than a cumulative vertical offset. The placeholder hats share those attachment positions; bespoke per-slot art placement remains future work.
- Crate health is displayed only for hovered and selected crates. The client reuses two BillboardGuis and updates them from server-owned Health and MaxHealth attributes.
- Target changes and crate destruction clear the corresponding indicator and connection.

## Studio checks

1. Equip three hats, including duplicate copies when owned. Inspect their placement while walking, attacking, and respawning.
2. Hover one crate, select another, and switch targets. Confirm at most two health indicators are visible and no permanent labels cover the crate field.
3. Destroy a selected crate. Confirm its health indicator disappears, and newly spawned crates remain targetable.
4. Repeat on Small, Medium, and Large crates and with two players.
