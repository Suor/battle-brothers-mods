// mode: campaign seed=bbtest-battle
// stages: old -> dev
// mods: mod_camps_and_artifacts@dev mod_legends==20.0.10 stdlib@dev
//       old: mod_camps_and_artifacts==3.6.2

// BUGS.md KB18: under 3.6.2 a brother with Legends' cultist perks in artifacts makes a save that
// doesn't load. It's to load now, with his skills updating again.

stage("old", function () {
    test("a cultist bro in artifacts breaks the save", function (t) {
        t.expectErrors("Upgrades");
        local bro = ::Tales.hire("farmhand_background", null, "Cultist"), errs = [];
        foreach (p in ["LegendDedication", "LegendPenance"])
            ::Legends.Perks.grant(bro, ::Legends.Perk[p]);
        foreach (s in ["helmets/artifact/artifact_wolf_helmet",
                "armor/artifact/artifact_black_leather_armor"])
            try { ::Tales.equip(bro, "scripts/items/" + s); } catch (e) { errs.push(e); }
        t.eq(errs.len(), 2, "both throw");
        t.save("cultist");
    });
});

test("CA-KB18: the save loads", function (t) {
    yield t.load("cultist");
    local bro = ::Tales.byName("Cultist"), items = bro.getItems();
    t.eq([::Const.ItemSlot.Head, ::Const.ItemSlot.Body].map(@(s) items.getItemAtSlot(s).ClassName),
        ["artifact_wolf_helmet", "artifact_black_leather_armor"], "still wears them");
    bro.getSkills().add(::new("scripts/skills/traits/strong_trait"));
    t.eq([bro.getSkills().m.IsUpdating, bro.getSkills().hasSkill("trait.strong")], [false, true],
        "his skills update");
});
