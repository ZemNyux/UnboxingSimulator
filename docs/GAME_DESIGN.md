# Game design

## Overview

Unboxing Simulator combines random crate opening, collectible hats and pets, equipment and damage progression, unlockable worlds, passive perks, and multiplayer trading. The details below describe system relationships. Unresolved choices are tracked in [Open questions](OPEN_QUESTIONS.md).

## Core gameplay loop

1. Open a crate when the required conditions are met.
2. Receive a random collectible according to the crate's configured reward rules.
3. Manage collected items and equipment.
4. Use progression to improve damage and work toward world unlocks.
5. Continue collecting and progressing, with trading available as a separate multiplayer activity.

The sources of crate access, exact rewards, and relationship between combat and progression remain undecided.

## Main systems

### Crates

Crates produce random rewards. Crate types, reward pools, probabilities, costs, and duplicate handling require approval.

### Hats and equipment

Hats are collectible and have different rarities. Equipment and damage progress over time. Whether hats provide stats, how equipment slots work, and how damage is calculated remain open.

### Worlds

Players can unlock worlds. Unlock requirements, world content, and how worlds affect rewards or progression remain open.

### Pets and passive perks

Pets are collectible and passive perks are part of progression. The relationship between pets and perks, stacking rules, and limits remain open.

### Trading

Players can trade with each other. Eligible items, the trade confirmation flow, and restrictions require a design decision.

## Progression

Progression connects equipment, damage, and world access. The game design does not yet specify currencies, numerical balance, milestones, or the order in which systems unlock. Define these before implementing progression rules.

## Future features

The systems above are in the project scope. Additional content, events, or social features can be evaluated later. No additional feature is approved by this document.
