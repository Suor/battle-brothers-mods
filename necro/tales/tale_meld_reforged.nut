// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged==0.9.3 mod_hackflows_perks@dev mod_necro@dev mod_hooks stdlib@dev

// Mind Meld gives perks hidden at the moment too, but not the ones for levels or a partner
test("Mind Meld under Reforged: stacking perks are shared, player only ones aren't", function (t) {
    ::Tales.toughen();
    local shared = ["perk.fast_adaption", "perk.head_hunter", "perk.rf_unstoppable"];
    local skipped = ["perk.hackflows.potential_0", "perk.rf_dynamic_duo", "perk.rf_rising_star"];
    local necro = ::Tales.hireTough("necro_background", 13);
    foreach (ids in [["perk.necro.mind_meld"], shared, skipped])
        foreach (id in ids) necro.getSkills().add(::new(::Const.Perks.LookupMap[id].Script));
    t.state.id <- necro.getID();
    t.state.ids <- [shared, skipped];
    local out = t.state.out <- {};
    yield t.battle({spawn = "BanditRaiders", resources = 40, player = ::Tales.scripted([function (t) {
        local necro = ::Tactical.getEntityByID(t.state.id), tile = ::Tales.freeNear(necro);
        local thug = ::Tales.spawn("scripts/entity/tactical/enemies/bandit_thug", tile,
            ::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits).getID());
        thug.kill(necro, ::Tales.attack(necro), ::Const.FatalityType.None);
        necro.getSkills().getSkillByID("actives.raise_undead").onUse(necro, tile);
        local skills = tile.getEntity().getSkills();
        t.state.out.has <- t.state.ids.map(@(ids) ids.filter(@(_, id) skills.hasSkill(id)));
    }, ::Tales.wait(120)], @(t) ::Tactical.getEntityByID(t.state.id))});
    t.eq(out.has, [shared, []], "[shared, skipped] the raised one has");
});
