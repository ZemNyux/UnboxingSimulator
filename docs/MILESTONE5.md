# Milestone 5: visuals and interface

## Implemented

- `HatVisualService` builds simple native-Part visuals for Common Cap and Rare Crown. Server equipment determines which visual appears, including after respawn. Parts are welded to the head, massless, and non-colliding.
- `HatUI` presents owned quantities, rarity, bonus damage, and equipment controls. `HudUI` shows coins, total damage, and inventory access. `RewardNotification` queues hat-drop feedback.
- The server continues to validate ownership, combat, damage, and rewards. UI state comes from server-maintained player attributes.

## Studio checks

1. Equip and unequip each hat. Confirm its visual follows the character and disappears when removed.
2. Reset the character. Confirm equipped visuals return once, without collision or targeting interference.
3. Test the inventory and HUD at a narrow viewport size. Check coins, damage, rarity, and quantity displays.
4. Earn hats in quick succession. Confirm the notifications appear in order without blocking combat.

This milestone's visual models and interface are placeholders for later art work.
