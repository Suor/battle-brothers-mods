// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends19, legends20
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
//       reforged: mod_reforged==0.9.3
//       legends19: mod_legends==19.4.23
//       legends20: mod_legends==20.0.0
// include: lib/helpers.nut

// A bro falling on a Wait while not player controlled, as Verbose AI's idle wait once did: vanilla's kill() skips its
// roster remove. Bertel waits on his first turn, bleeding on 1 HP, and falls; _survive makes it a struck down.
local function fallOnWait(_survive) {
    return ::APT.pilot({
        press = false,
        before = function (_e, t) {
            local cur = ::Tactical.TurnSequenceBar.m.CurrentEntities;
            if (_e.getName() != "Bertel" || cur.top().getID() == _e.getID()) return "pass";  // the last can't wait
            t.state.seen.bro <- _e;
            _e.getBaseProperties().SurviveWithInjuryChanceMult = _survive ? 1000.0 : 0.0;
            _e.getSkills().add(::new("scripts/skills/effects/bleeding_effect"));
            _e.setHitpoints(1);
            _e.m.IsControlledByPlayer = false;
            t.state.seen.waited <- ::Tactical.TurnSequenceBar.entityWaitTurn(_e);
            _e.m.IsControlledByPlayer = true;
        },
        each = function (_st, t) {
            local seen = t.state.seen, bro = seen.bro;
            if (bro.isAlive()) return;
            if (!("fell" in seen)) {
                local actor = bro.getItems().getActor();
                seen.fell <- [::World.getPlayerRoster().getAll().find(bro) != null, typeof actor, ::std.Util.isNull(actor)];
            }
            // The game keeps the dead in the turn bar and hangs: unstuck as by hand in the live console
            local tsb = ::Tactical.TurnSequenceBar;
            local dead = tsb.m.CurrentEntities.filter(@(_, e) !e.isAlive());
            foreach (e in dead) tsb.removeEntity(e);
            if (tsb.getActiveEntity() == null) tsb.initNextTurn();
            ::Tales.killAll();
        }});
}

// Reforged's log of a death between turns and the turn bar UI on the fallen and the foes killed at once
local function expectNoise(_t) {
    foreach (text in ["activeEntity null", "Failed to query entity data", "is about to get removed", "Failed to add entity",
                      "mSkillsContainer.find", "mStatusEffectsContainer.find", "(reading 'find')"])
        _t.expectErrors(text);
}

local function names(_t) {
    local names = _t.roster().map(@(b) b.getName());
    names.sort();
    return names;
}

test("a dead bro left on the roster is dropped after the battle, the save loads", {needs = ["saves"]}, function (t) {
    ::Tales.toughen(null, true);
    expectNoise(t);
    local seen = t.state.seen <- {};
    local p = fallOnWait(false);
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 6000});
    // His items unhooked from him, the wrapper of a null that compares != null
    t.eq([seen.waited, seen.fell], [true, [true, "instance", true]], "[waited, fell: [on the roster, items' actor, its isNull]]");
    t.eq(names(t), ["Torkel", "Wendel"], "after the battle");
    t.save("ghost");
    yield t.load("ghost");
    t.eq(names(t), ["Torkel", "Wendel"], "loaded");
});

test("a struck down bro stays on the roster, the save loads", {needs = ["saves"]}, function (t) {
    ::Tales.toughen(null, true);
    expectNoise(t);
    local seen = t.state.seen <- {};
    local p = fallOnWait(true);
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 6000});
    t.eq([seen.waited, seen.fell], [true, [true, "instance", false]], "[waited, fell: [on the roster, items' actor, its isNull]]");
    t.eq(names(t), ["Bertel", "Torkel", "Wendel"], "after the battle");
    t.save("struck");
    yield t.load("struck");
    t.eq(names(t), ["Bertel", "Torkel", "Wendel"], "loaded");
});
