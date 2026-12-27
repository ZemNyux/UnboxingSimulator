# Three-slot hat migration

Existing version 1 player records store coins, a hat quantity map, and optionally one `equippedHat` identifier. New records will retain version 1 and add `equippedHats`, an array of exactly three strings. An empty string represents an unused slot. The store name, coin field, hat quantities, and session lock stay the same.

On load, a valid `equippedHats` array takes precedence. If it is absent, a valid legacy `equippedHat` is placed in slot 1 and slots 2–3 remain empty. Coin-only records load three empty slots. This rule is repeatable because saved records with `equippedHats` never reapply the legacy field. The server rejects invalid slot arrays or equipment counts that exceed owned copies, rather than replacing existing progress.

On save, the server writes the three-slot array and removes the superseded `equippedHat` field. It preserves coins, hat quantities, other existing fields, and session-lock behavior. The player attribute `EquippedHats` carries the current slots to the UI. The server validates every equipment request against the current inventory and all three slots.

For Studio migration testing, use an existing test account with a saved single hat. Confirm it appears once in slot 1 after joining, then stop and restart Play. Confirm it remains in slot 1, the coins and inventory are unchanged, and no extra copy appears.
