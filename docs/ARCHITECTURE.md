# Proposed architecture

## Principles

Use a small set of modules with explicit responsibilities. Keep gameplay rules on the server, presentation on the client, and shared definitions in a place both can read when needed. The module names below describe proposed responsibilities and do not prescribe a folder tree.

## Responsibilities

### Server

- Crate service: determine eligibility, select rewards, and apply the resulting inventory changes.
- Inventory and equipment service: own collected items, equipment state, and valid equipment changes.
- Progression service: calculate damage and world access from approved rules.
- Pet and perk logic: track relevant state and calculate effects once their rules are approved.
- Trading service: manage trade state and apply agreed item transfers consistently.
- Player data handling: load and save approved persistent state when a persistence design is chosen.

Start with fewer modules if responsibilities are small. Split them when behavior grows or ownership becomes unclear.

### Client

- Display inventory, crate results, progression, world access, pets, and trade state.
- Collect player input and send requests to the server.
- Present animations and feedback using the server's confirmed results.

### Shared

- Define types and identifiers used on both sides.
- Provide common display metadata and configuration where both sides need the same values.
- Keep authoritative decisions on the server even when related definitions are visible to clients.

## Data flow

1. The client submits an intention, such as opening a crate or equipping an item.
2. The server checks the request against current player state and approved gameplay rules.
3. The responsible server module applies the result to authoritative state.
4. The server sends the relevant result or updated state to the client.
5. The client updates its interface. Persistent changes are handled by the server once persistence is designed.

Trading involves both players. The server owns the trade state and confirms that both sides still satisfy the trade rules before transferring items.

## Gameplay integrity

The server determines rewards, ownership, damage, unlocks, and trade outcomes. Client displays and requests do not establish these values. Requests must correspond to valid actions in the current game state. Item transfers must preserve ownership consistently, including when a trade is cancelled or a player leaves. Exact trade and persistence behavior needs approval before implementation.

## Implementation boundaries

The original architecture did not select a framework or full hierarchy. The implemented Rojo mappings, version 1 player record, and Remotes now follow the approved milestone designs below. Keep future additions as small as their responsibilities allow.

## Milestone 6.1: weapons and showroom

`ReplicatedStorage.Shared.WeaponConfig` provides public display metadata and the same five weapon definitions to both sides. The server selects the authoritative definition from the loaded player's weapon ID; client Tool attributes and UI requests do not set damage or price. `ShopZoneGeometry` provides one geometric test for the client entry view and the server transaction check.

`PlayerDataService` owns coins, hat state, BoxesOpened, owned weapon IDs, and the selected weapon ID in the existing version 1 record. `WeaponService` checks shop access and character state, applies purchase and equipment requests through that data service, and issues one Tool through `WeaponFactory`. `CrateService` checks the issued Tool and retains its per-player cooldown deadline when weapons change. `ShopWorld` builds original native-Part scenery at runtime and refuses to place it over existing Studio objects.

On the client, `ShopZoneController` handles automatic entry, camera, movement, and combat cancellation. `WeaponShopUI` shows only the selected 3D exhibit's data and action state. The server confirms purchase acceptance separately from a successful DataStore save. If saving fails, the purchase remains active in the session and the existing periodic/final save path can retry it; it is not reported as durably saved.

`ShopDisplayColors` reads the local player's replicated ownership attribute and colors only the decorative outlines in the generated showroom. Ownership and purchase decisions remain in `WeaponService` and `PlayerDataService`. Both the client entrance check and the server shop-access check use the circular horizontal boundary in `ShopZoneGeometry`, matching the visible floor marker.

## Milestone 6.3 showroom presentation

`ShopWorld` owns placement and the entry zone. `ShopEnvironment` builds scenery and local lighting. `ShopDisplays` builds preview geometry, cases, and camera anchors. On the client, `ShowroomCamera` frames the bounds described by those anchors and `WeaponShopUI` lays out browsing controls inside Roblox's safe area. A server-only visual template can replace the generated art through the [showroom model contract](MILESTONE6_3.md).
