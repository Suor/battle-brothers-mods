# More Blood — bugs

Found by the scenario tests in this dir; no player reports collected.

## Open

None.

## Fixed

### MB1. Overwrote Events Delayed Fix's `::EventsFix` global — fixed after 0.5.0

- Test: `core::MB1: More Blood leaves ::EventsFix to Events Delayed Fix`.
- Never seen by a player: nothing reads `::EventsFix`, both mods use a local.
