// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends
// mods: mod_fixes@dev mod_hooks mod_msu stdlib@dev
//       reforged: mod_reforged
//       legends: mod_legends

// The skill a man strikes one leaving with is the one vanilla gives, whatever he holds and suffers

local function wanted(_actor) {
    local ret = null, ap = 999;
    foreach (s in _actor.getSkills().m.Skills) {
        if (!s.isActive() || !s.isAttack() || !s.isTargeted() || s.isIgnoredAsAOO()
            || s.isDisabled() || !s.isUsable()) continue;
        if (s.getMinRange() > 1 || s.isRanged() || s.getActionPointCost() > ap) continue;
        ret = s;
        ap = s.getActionPointCost();
    }
    return ret == null ? null : ret.getID();
}
local function given(_actor) {
    local s = _actor.getSkills().getAttackOfOpportunity();
    return s == null ? null : s.getID();
}

test("a strike at one leaving", function (t) {
    t.state.seen <- null;
    yield t.battle({entities = ::Tales.thugs(2), fight = false, maxFrames = 6000,
            player = function (t) {
        if (t.state.seen != null) return ::Tales.killAll();
        local seen = t.state.seen = [], man = ::Tales.hostiles()[0], skills = man.getSkills();
        local note = function (_what) { seen.push([_what, given(man), wanted(man)]); }
        foreach (a in ::Tactical.Entities.getAllInstancesAsArray())
            seen.push([a.getName(), given(a), wanted(a)]);

        local items = man.getItems(), Slot = ::Const.ItemSlot;
        items.unequip(items.getItemAtSlot(Slot.Offhand));
        foreach (weapon in ["billhook", "pike", "short_bow", "dagger", "greatsword"]) {
            items.unequip(items.getItemAtSlot(Slot.Mainhand));
            items.equip(::new("scripts/items/weapons/" + weapon));
            note(weapon);
        }
        foreach (s in skills.m.Skills) {
            if (!s.isActive() || !s.isAttack()) continue;
            s.m.ActionPointCost = 4;
            s.m.IsIgnoredAsAOO = false;
        }
        note("any of them, all for the same points");
        skills.getAttackOfOpportunity().m.IsRanged = true;
        note("the best one ranged");
        skills.getAttackOfOpportunity().m.IsUsable = false;
        note("the best one disabled");
        skills.add(::new("scripts/skills/effects/disarmed_effect"));
        note("disarmed");
        skills.add(::new("scripts/skills/effects/stunned_effect"));
        note("and stunned");
    }});
    foreach (s in t.state.seen) t.eq(s[1], s[2], s[0]);
    t.probe("strikes", t.state.seen.map(@(s) s[0] + ": " + s[1]));
});
