// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged==0.9.3 mod_hackflows_perks@dev mod_hooks stdlib@dev

// Hackflow's Perks under Reforged 0.9.3: perks in Reforged's perk groups, Promised Potential
// replaced by the graded one.

test("HP1: perks are added to Reforged's perk groups", function (t) {
    local groups = ["pg.rf_soldier", "pg.rf_militia", "pg.rf_pauper", "pg.rf_vigorous", "pg.rf_agile", "pg.rf_power",
                    "pg.rf_medium_armor", "pg.rf_heavy_armor", "pg.rf_tough"];
    t.eq(groups.filter(@(_, g) ::DynamicPerks.PerkGroups.findById(g) == null), [], "groups the mod targets that Reforged lacks");
    local find = function (_group, _perk) {
        local g = ::DynamicPerks.PerkGroups.findById(_group);
        return g != null && g.hasPerk(_perk);
    };
    t.eq([find("pg.rf_soldier", "perk.hackflows.flesh_on_the_bones"), find("pg.rf_agile", "perk.hackflows.balance"),
          find("pg.rf_power", "perk.hackflows.full_force"), find("pg.rf_tough", "perk.hackflows.full_force")],
        [true, true, true, true], "[soldier FotB, agile balance, power FF, tough FF]");
});

test("Promised Potential grows at level 5 and survives a save", function (t) {
    local bro = ::World.getPlayerRoster().create("scripts/entity/tactical/player");
    bro.setStartValuesEx(["beggar_background"]);
    bro.m.PerkPoints = 1;
    bro.unlockPerk("perk.rf_promised_potential");
    yield t.frames(20);  // the perk syncs its level 200 ms after it's added
    local ids = function () {
        local out = [];
        foreach (sk in bro.getSkills().getAllSkillsOfType(::Const.SkillType.Perk))
            if (sk.getID().find("potential") != null) out.push(sk.getID());
        foreach (sk in bro.getSkills().m.Skills)
            if (sk.isHidden() && sk.getID().find("potential") != null) out.push(sk.getID());
        return out;
    };
    t.eq(ids(), ["perk.hackflows.potential_0"], "replaced on unlock");
    local pot = bro.getSkills().getSkillByID("perk.hackflows.potential_0");
    local will = pot.m.WillSucceed;
    bro.m.XP = ::Const.LevelXP[4];
    bro.updateLevel();
    local expected = will ? "perk.hackflows.potential_1" : "perk.hackflows.potential_0_fail";
    t.probe("will succeed", will);
    t.eq([bro.getLevel(), ids()], [5, [expected]], "[level, perk] after level 5");
    t.eq(bro.getPerkTree().hasPerk(expected), true, "the tree shows the new stage");
    local id = bro.getID();
    t.save("potential");
    yield t.load("potential");
    local loaded = null;
    foreach (b in t.roster()) if (b.getName() == bro.getName()) loaded = b;
    t.eq(loaded.getSkills().getSkillByID(expected) != null, true, "stage kept after load");
});

// Rising Potential cures a permanent injury, never a bad trait; without one it adds a weapon perk group
test("Rising Potential cures a permanent injury or adds a perk group", function (t) {
    local rise = function (_injury) {
        local bro = ::World.getPlayerRoster().create("scripts/entity/tactical/player");
        bro.setStartValuesEx(["beggar_background"]);
        foreach (s in bro.getSkills().query(::Const.SkillType.PermanentInjury)) bro.getSkills().remove(s.get());
        if (_injury) bro.getSkills().add(::new("scripts/skills/injury_permanent/brain_damage_injury"));
        bro.getSkills().add(::new("scripts/skills/traits/clumsy_trait"));
        local pot = ::new("scripts/skills/perks/perk_hackflows_potential");
        bro.getPerkTree().addPerk(pot.getID());
        bro.getSkills().add(pot);
        pot.m.WillSucceed = true;
        bro.m.XP = ::Const.LevelXP[4];
        bro.updateLevel();
        pot.m.WillSucceed = true;
        local groups = bro.getPerkTree().getPerkGroups().len();
        bro.m.XP = ::Const.LevelXP[7];
        bro.updateLevel();
        return [pot.getID(), bro.getSkills().query(::Const.SkillType.PermanentInjury).len(),
                bro.getPerkTree().getPerkGroups().len() - groups, bro.getSkills().hasSkill("trait.clumsy")];
    };
    t.eq(rise(true), ["perk.hackflows.potential_2", 0, 0, true],
        "[stage, injuries, groups added, clumsy] with an injury");
    t.eq(rise(false), ["perk.hackflows.potential_2", 0, 1, true],
        "[stage, injuries, groups added, clumsy] without one");
});

test("the level up dialog shows the perk groups Potential adds, a save keeps them", function (t) {
    local bro = ::World.getPlayerRoster().create("scripts/entity/tactical/player");
    bro.setStartValuesEx(["beggar_background"]);
    foreach (s in bro.getSkills().query(::Const.SkillType.PermanentInjury))
        bro.getSkills().remove(s.get());
    local potential = ::new("scripts/skills/perks/perk_hackflows_potential");
    bro.getPerkTree().addPerk(potential.getID());
    bro.getSkills().add(potential);
    // The last line of the dialog after the level and what it should be
    local grow = function (_level, _title) {
        potential.m.WillSucceed = true;
        local before = clone bro.getPerkTree().getPerkGroups();
        bro.m.XP = ::Const.LevelXP[_level - 1];
        bro.updateLevel();
        local items = [[potential.getID(), potential.getIcon()]];
        foreach (id in bro.getPerkTree().getPerkGroups())
            if (before.find(id) == null)
                items.push([id, ::DynamicPerks.PerkGroups.findById(id).getIcon()]);
        local line = bro.levelUpChanges.top();
        return [[line.title, line.items.map(@(item) [item.id, item.icon])], [_title, items]];
    };
    grow(5, "");
    local rising = grow(8, "Rising Potential grows and unlocks");
    t.eq(rising[0], rising[1], "[title, [id, icon] of items] at level 8");
    local realized = grow(11, "Realized Potential grows and unlocks");
    t.eq([realized[0], realized[0][1].len()], [realized[1], 3],
        "[[title, [id, icon] of items], number of items] at level 11");

    local groupID = realized[0][1][1][0];
    local tooltip = ::DynamicPerks.PerkGroups.findById(groupID).getTooltip();
    t.eq(::TooltipEvents.onQueryStatusEffectTooltipData(bro.getID(), groupID), tooltip,
        "the group's tooltip");
    t.save("groups");
    yield t.load("groups");
    foreach (b in t.roster()) if (b.getName() == bro.getName()) bro = b;
    local line = bro.levelUpChanges.top();
    t.eq([line.title, line.items.map(@(item) [item.id, item.icon])], realized[0], "after load");
    t.eq(::TooltipEvents.onQueryStatusEffectTooltipData(bro.getID(), groupID), tooltip,
        "the group's tooltip after load");
});
