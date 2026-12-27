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

No framework, dependency, data schema, networking layout, or full Roblox hierarchy is selected yet. Choose the smallest design needed for the first approved gameplay slice.
