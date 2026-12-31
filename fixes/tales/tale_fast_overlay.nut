// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends, own_query
// mods: mod_fixes@dev mod_hooks mod_msu stdlib@dev
//       reforged: mod_reforged
//       legends: mod_legends
//       own_query: mod_fx_own_query

// Icons over a man are those of his effects not hidden, asked in another order than vanilla does

local function wanted(_actor) {
    local type = ::Const.SkillType.StatusEffect | ::Const.SkillType.Terrain, ret = [];
    foreach (s in _actor.getSkills().query(type))
        if (s.getIconMini().len() != 0) ret.push(s.getIconMini());
    return ret;
}
local function shown(_actor) {
    local seen = null;
    _actor.setOverlayIcons <- function (_icons) { seen = _icons; }
    _actor.updateOverlay();
    delete _actor.setOverlayIcons;
    return seen;
}

test("icons over men", function (t) {
    t.state.seen <- null;
    yield t.battle({entities = ::Tales.thugs(2), fight = false, maxFrames = 6000,
            player = function (t) {
        if (t.state.seen != null) return ::Tales.killAll();
        local all = ::Tactical.Entities.getAllInstancesAsArray(), man = all[0];
        local seen = t.state.seen = {men = [], man = [], dead = null};
        foreach (a in all) seen.men.push([shown(a), wanted(a)]);

        local note = function (_what) { seen.man.push([_what, shown(man), wanted(man)]); }
        man.getSkills().add(::new("scripts/skills/effects/dazed_effect"));
        note("dazed");
        man.getSkills().add(::new("scripts/skills/effects/stunned_effect"));
        note("and stunned");
        man.getSkills().getSkillByID("effects.dazed").m.IsHidden = true;
        note("the first one hidden");
        local weapon = man.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
        if (weapon != null) weapon.setCondition(1.0);
        note("the weapon about to break");
        man.m.IsAlive = false;
        seen.dead = shown(man);
        man.m.IsAlive = true;
    }});
    local seen = t.state.seen;
    foreach (s in seen.men) t.eq(s[0], s[1]);
    foreach (s in seen.man) t.eq(s[1], s[2], s[0]);
    local dazed = seen.man.map(@(s) s[1].filter(@(_, i) i == "status_effect_87_mini").len());
    local first = ::Tales.factor("own_query") ? 0 : 1;
    t.eq(dazed, [first, first, 0, 0], "the daze is shown until hidden");
    t.eq(seen.dead, null, "nothing for the dead");
});
