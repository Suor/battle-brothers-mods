// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_reforged stdlib@dev

// Flaming arrows set tiles on fire, one burnt to death is killed by the archer with no skill

test("a foe burnt by one with Feral Rage dies, the battle ends", function (t) {
    t.state.rage <- null;
    yield t.battle({entities = ::Tales.thugs(1), fight = false, maxFrames = 6000,
            player = function (t) {
        local me = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (me == null || !me.isPlayerControlled() || t.state.rage != null) return;
        local perk = ::new("scripts/skills/perks/perk_rf_feral_rage"), rage = [];
        me.getSkills().add(perk);
        ::Tales.hostiles()[0].kill(me, null);
        rage.push(perk.m.RageStacks);
        perk.onTargetKilled(null, ::new("scripts/skills/actives/chop"));
        rage.push(perk.m.RageStacks);
        t.state.rage = rage;
    }});
    t.eq(t.state.rage, [0, 3], "rage after the fire, after a melee kill");
});
