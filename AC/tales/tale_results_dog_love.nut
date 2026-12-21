// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_AC@dev mod_msu stdlib@dev mod_dog_love@../../../3rdparty/dog_love
// include: lib/helpers.nut

// Under our More Love For Dogs a beast struck down stays with its owner: on the combat results
// screen it shows as a brother with a fresh permanent injury does, not dead.

test("a wardog struck down shows as a survivor", function (t) {
    ::Tales.toughen();
    local out = t.state.out <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local out = t.state.out, bro = t.roster()[0];
        local item = out.item <- ::ACT.collar(::Const.Companions.TypeList.Wardog);
        ::Tales.equip(bro, item);
        bro.getSkills().getSkillByID("actives.unleash_companion").onUse(bro, ::Tales.freeNear(bro));
        item.getEntity().kill(null, null);
        out.accessory <- bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory);
        ::Tactical.CombatResultRoster <- [bro];
        out.rows <- [];
        foreach (row in ::Tactical.State.m.TacticalCombatResultScreen.onQueryStatistics())
            if ("acImages" in row) out.rows.push(row);
    }], @(t) t.roster()[0])});

    local out = t.state.out;
    t.eq(out.accessory == out.item, true, "the collar stays on");
    t.eq(::World.Statistics.getFallen().len(), 0, "not in the obituary");
    t.eq(out.rows.len(), 1, "one companion row");
    local row = out.rows[0];
    t.eq([row.isDead, row.isSurvivor, row.acImages.len()], [false, true, 1],
        "[dead, survivor, portraits]");
});
