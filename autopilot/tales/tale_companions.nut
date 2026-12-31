// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ACU mod_legends mod_ap_probe stdlib@dev
// include: lib/helpers.nut
// allow-errors: legend_skin_ghoul_swallow_whole_skill|SwallowedKill|the index 'm' does not exist

// Accessory Companions Updated gives a companion over to the player at level 11, with a player's
// agent in place of its own AI.

local function letOut(_e, _t) {
    local item = ::new("scripts/items/accessory/warhound_item");
    item.setType(::Const.Companions.TypeList.Warhound);
    item.m.Level = _t.state.seen.level;
    item.updateCompanion();
    ::Tales.equip(_e, item);
    local skill = _e.getSkills().getSkillByID("actives.unleash_companion");
    for (local i = 0; i < 6; i++) {
        if (!_e.getTile().hasNextTile(i)) continue;
        local tile = _e.getTile().getNextTile(i);
        if (tile.IsEmpty) return skill.onUse(_e, tile);
    }
}

// A warhound is let out by its owner's skill
local function hound(_t, _level, _opts) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    _t.state.seen <- {level = _level, manual = 0, own = 0};
    local p = _t.state.p <- ::APT.pilot(_opts);
    return _t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
}

local function watch(_st, t) {
    local seen = t.state.seen, e = ::Tactical.TurnSequenceBar.getActiveEntity();
    if (e == null || !::std.Util.isKindOf(e, "companions_warhound")) return;
    if (e.getAIAgent().getID() != ::Const.AI.Agent.ID.Player) seen.own++;
    else if (::APT.playerTurnReady()) seen.manual++;
}

foreach (level in [10, 11, 12]) {
    local level = level;
    test("a companion of level " + level + " acts by itself on AI", function (t) {
        yield hound(t, level, {before = letOut, each = watch});
        local seen = t.state.seen;
        t.eq([seen.own > 0, seen.manual], [true, 0], "played by its own AI, never by the player");
        t.eq(t.state.p.st.stuck, [], "no stuck turn");
        t.eq(t.result.survivors.enemies, 0, "company wins");
    });
}

test("a companion let out while on AI acts by itself too", function (t) {
    yield hound(t, 11, {each = function (_st, t) {
        local e = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (!("out" in t.state) && e != null && ::Autopilot.isUnderAIControl(e)) {
            t.state.out <- true;
            letOut(e, t);
        }
        watch(_st, t);
    }});
    local seen = t.state.seen;
    t.eq([seen.own > 0, seen.manual], [true, 0], "played by its own AI, never by the player");
    t.eq(t.state.p.st.stuck, [], "no stuck turn");
});

test("a cancel gives a companion back to the player", function (t) {
    yield hound(t, 11, {before = letOut, each = function (_st, t) {
        watch(_st, t);
        if (t.state.seen.own > 0 && !("cancelled" in t.state)) {
            t.state.cancelled <- true;
            ::Tactical.TurnSequenceBar.onCancelButtonPressed();
        }
        else if (t.state.seen.manual > 0) ::Tales.killAll();
    }});
    t.eq(t.state.seen.manual > 0, true, "its turn is the player's");
});
