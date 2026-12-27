// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends-19, legends-20
// mods: mod_autopilot_new@dev stdlib@dev
//       reforged: mod_reforged
//       19: mod_legends~=19.4
//       20: mod_legends

// A bro bleeds out as his turn ends or as he waits, his dog is let out in the middle of the turn
// bar's move to the next one (VANILLA_BUGS.md, V16). Whoever is first in the page has to be first
// in the script too, or the battle hangs.

local function label(_e) {  // foes share names
    return _e.getFaction() == ::Const.Faction.PlayerAnimals ? "dog"
        : _e.getName() + " " + _e.getID();
}

// The bro leaves his turn by _leave, dying of it or before it. Then notes whose turns come.
local function driver(_seen, _leave) {
    return function () {
        if (!::Tales.inBattle() || ::Tactical.State.isBattleEnded()) return;
        local bar = ::Tactical.TurnSequenceBar, e = bar.getActiveEntity();
        if (!("next" in _seen)) {
            // the last one's death ends the round instead
            if (e == null || !e.isPlayerControlled() || bar.m.CurrentEntities.len() < 4) return;
            local dog = ::Hooks.hasMod("mod_legends") ? "legend_warhound_item" : "warhound_item";
            ::Tales.equip(e, "scripts/items/accessory/" + dog);
            e.getBaseProperties().SurviveWithInjuryChanceMult = 1000.0;
            _seen.next <- ["dog", label(bar.m.CurrentEntities[1]), label(bar.m.CurrentEntities[2])];
            _leave(bar, e);
            _seen.fell <- !e.isAlive();
            return;
        }
        if (e != null && e.isTurnStarted() && _seen.turns.find(label(e)) == null)
            _seen.turns.push(label(e));
        if (_seen.turns.len() == 3 || ++_seen.frames == 3000) {
            bar.m.IsLocked = false;  // or a hung battle never ends
            ::Tales.killAll();
        }
        else if (e != null && e.isPlayerControlled()) bar.initNextTurn();
    };
}

local function bleed(_bro) {
    _bro.getSkills().add(::new("scripts/skills/effects/bleeding_effect"));
    _bro.setHitpoints(1);
}

local leaves = {
    "ending his turn": function (_bar, _bro) { bleed(_bro); _bar.initNextTurn(); }
    "waiting": function (_bar, _bro) { bleed(_bro); _bar.entityWaitTurn(_bro); }
};
// Legends 20 loses the dog's turn on this one, by its own insertEntity()
if (!::Tales.factor("20"))
    leaves["in the middle of his turn"] <- @(_bar, _bro) _bro.kill();
foreach (how, leave in leaves) {
    local leave = leave;
    test("a bro with a dog dies " + how + ": the dog acts, then the rest", function (t) {
        t.expectErrors("activeEntity null");  // Reforged, a death between turns
        t.expectErrors("is about to get removed");  // the page, on a death by waiting
        t.expectErrors("Failed to add entity");
        t.expectErrors("Failed to query entity data");  // the active foe killed at the end
        t.expectErrors("mSkillsContainer.find");  // late replies to the bar of a closed battle
        t.expectErrors("mStatusEffectsContainer.find");
        ::Tales.toughen(null, true);
        local seen = t.state.seen <- {frames = 0, turns = []};
        local player = driver(seen, leave);
        yield t.battle({entities = ::Tales.thugs(3), player = player, maxFrames = 9000});
        t.eq(seen.fell, true, "he fell at once");
        t.eq(seen.turns, seen.next, "the turns after him");
    });
}
