// Helpers for the Autopilot tests with the real Legends mod (legends_*.nut).

::APL <- {};

// _bro raises a Legends skeleton (a zombie on Legends 20) on a free adjacent tile with Legends' own skill and a stash item.
// Returns the summoned entity or an error string.
::APL.summon <- function (_bro, _skill = null, _item = null) {
    // Legends 20 has no skeleton summons
    local legends20 = ::Tales.factor("legends20");
    if (_skill == null) _skill = legends20 ? "legend_spawn_zombie_low_skill" : "legend_spawn_skeleton_low_skill";
    if (_item == null) _item = legends20 ? "legend_zombie_item" : "legend_skeleton_item";
    ::World.Assets.getStash().add(::new("scripts/items/spawns/" + _item));
    local skill = ::new("scripts/skills/actives/" + _skill);
    _bro.getSkills().add(skill);
    _bro.setActionPoints(_bro.getActionPointsMax());
    _bro.setFatigue(0);
    local target = null;
    foreach (tile in ::std.Tile.iterAdjacent(_bro.getTile()))
        if (tile.IsEmpty) { target = tile; break; }
    local before = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player).len();
    local ok = skill.use(target);
    // Legends 20 puts summons in the player's animals faction
    local mine = clone ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player);
    mine.extend(::Tactical.Entities.getInstancesOfFaction(::Const.Faction.PlayerAnimals));
    foreach (u in mine) {
        if (::std.Util.isKindOf(u, "player")) continue;
        // sturdy, so the thugs don't kill it before its first turn
        ::Tales.toughen([u]);
        // a zombie may rise unarmed, a swap needs a weapon to put away
        if (u.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand) == null) ::Tales.equip(u, "scripts/items/weapons/wooden_stick");
        return u;
    }
    return "no summon: use() = " + ok + ", usable " + skill.isUsable() + ", faction size " + before;
}

::APL.isSummon <- @(_e) _e != null && !::std.Util.isKindOf(_e, "player");
