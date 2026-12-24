// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_hackflows_perks@dev mod_hooks mod_msu stdlib@dev
// include: lib/vanilla.nut

// Promised Potential without Reforged: in a pauper's tree in Student's place, grows at levels 5, 8 and 11.

test("vanilla: paupers get Potential instead of Student, for a first perk only", function (t) {
    local beggar = ::Tales.hire("beggar_background"), farmhand = ::Tales.hire("farmhand_background");
    local spent = ::Tales.hire("cripple_background");
    spent.m.PerkPoints = 1;
    spent.unlockPerk("perk.fast_adaption");
    t.eq([::HPV.row0(beggar), ::HPV.row0(farmhand), ::HPV.row0(spent)],
        [::HPV.expectedRow0("perk.hackflows.potential_0"), null, null], "first rows of [beggar, farmhand, spent cripple]");
});

test("vanilla: Potential grows through all its stages and survives a save", function (t) {
    local bro = ::Tales.hire("beggar_background", null, "Pauper");
    local potential = ::HPV.pickPotential(bro);
    t.eq(::HPV.potentialID(bro), "perk.hackflows.potential_0", "picked");
    foreach (id in ::std.Player.BadTraitIds) bro.getSkills().removeByID(id);
    bro.getSkills().add(::new("scripts/skills/traits/clumsy_trait"));

    // No game path pins the stage rolls
    potential.m.WillSucceed = true;
    ::HPV.levelTo(bro, 5);
    t.eq([::HPV.potentialID(bro), ::HPV.row0(bro)],
        ["perk.hackflows.potential_1", ::HPV.expectedRow0("perk.hackflows.potential_1")], "[stage, tree] at level 5");

    potential.m.WillSucceed = true;
    ::HPV.levelTo(bro, 8);
    local removed = [];
    foreach (line in bro.levelUpChanges)
        foreach (item in line.items) if ("removed" in item && item.removed) removed.push(item.id);
    t.eq([::HPV.potentialID(bro), bro.getSkills().hasSkill("trait.clumsy"), removed],
        ["perk.hackflows.potential_2", false, ["trait.clumsy"]], "[stage, clumsy, shown as removed] at level 8");
    t.eq(::HPV.levelUpLines(bro), [
        ["Promising Potential", ["perk.hackflows.potential_1"]],
        ["Rising Potential grows and removes", ["perk.hackflows.potential_2", "trait.clumsy"]]
    ], "level up dialog's lines");
    local tree = ::TooltipEvents.general_queryUIPerkTooltipData(bro.getID(), "perk.hackflows.potential_2")
        .filter(@(_, row) row.type == "description")[0].text;
    local list = ::std.Str.split("\n", ::std.Str.split("\n\n", tree)[1]);
    t.eq([potential.getTooltip().map(@(row) row.id), list.slice(-2)],
        [[1, 2, 6, 8, 7], ["• Got rid of Clumsy", "• Require " + ::std.Text.negative("50%") + " more daily wage."]],
        "[effect tooltip's rows, tree tooltip's list end]");

    local points = bro.m.PerkPoints;
    potential.m.WillSucceed = true;
    ::HPV.levelTo(bro, 11);
    t.eq([::HPV.potentialID(bro), bro.m.PerkPoints - points], ["perk.hackflows.potential_3", 4],
        "[stage, perk points gained] at level 11");
    t.eq(bro.getCurrentProperties().getMeleeSkill() - bro.getBaseProperties().getMeleeSkill() >= 10, true, "+10 melee skill");

    t.save("vanilla_potential");
    yield t.load("vanilla_potential");
    t.eq(::HPV.potentialID(::Tales.byName("Pauper")), "perk.hackflows.potential_3", "stage after load");
});

test("vanilla: Rising Potential cures a permanent injury before a bad trait", function (t) {
    local bro = ::Tales.hire("beggar_background");
    local potential = ::HPV.pickPotential(bro);
    foreach (s in bro.getSkills().query(::Const.SkillType.PermanentInjury)) bro.getSkills().remove(s.get());
    bro.getSkills().add(::new("scripts/skills/injury_permanent/brain_damage_injury"));
    bro.getSkills().add(::new("scripts/skills/traits/clumsy_trait"));
    potential.m.WillSucceed = true;
    ::HPV.levelTo(bro, 5);
    potential.m.WillSucceed = true;
    ::HPV.levelTo(bro, 8);
    t.eq([::HPV.potentialID(bro), bro.getSkills().query(::Const.SkillType.PermanentInjury).len(),
          bro.getSkills().hasSkill("trait.clumsy")],
        ["perk.hackflows.potential_2", 0, true], "[stage, permanent injuries, clumsy] at level 8");
    t.eq(::HPV.levelUpLines(bro).top(), ["Rising Potential grows and fixes",
        ["perk.hackflows.potential_2", "injury.brain_damage"]], "level up dialog's last line");
    t.eq(potential.getTooltip().filter(@(_, row) row.id == 8)[0].text, "Cured Brain Damage", "the effect tooltip's cured line");
});

test("vanilla: Potion of Oblivion keeps Potential at its stage", function (t) {
    local bro = ::Tales.hire("beggar_background");
    local potential = ::HPV.pickPotential(bro);
    potential.m.WillSucceed = true;
    ::HPV.levelTo(bro, 8);
    bro.m.PerkPoints = 1;
    bro.unlockPerk("perk.fast_adaption");

    ::new("scripts/items/misc/potion_of_oblivion_item").onUse(bro);
    t.eq([::HPV.potentialID(bro), bro.m.PerkPoints, bro.m.PerkPointsSpent, bro.getSkills().hasSkill("perk.fast_adaption"),
          ::HPV.row0(bro)],
        ["perk.hackflows.potential_2", 1, 1, false, ::HPV.expectedRow0("perk.hackflows.potential_2")],
        "[stage, perk points, spent, Fast Adaptation, tree]");
});

test("Potential chances to grow drop with each stage", function (t) {
    local bro = ::Tales.hire("beggar_background");
    local potential = ::HPV.pickPotential(bro);
    foreach (id in ["trait.player" "trait.lucky"]) bro.getSkills().removeByID(id);
    local chances = [];
    foreach (stage in [0 1 2]) {
        potential.m.Stage = stage;
        chances.push(potential.getChance());
    }
    t.eq(chances, [80, 60, 50], "chances at stages 0, 1, 2");
});

test("vanilla: a failed Potential stops", function (t) {
    local bro = ::Tales.hire("refugee_background");
    local potential = ::HPV.pickPotential(bro);
    potential.m.WillSucceed = false;
    ::HPV.levelTo(bro, 8);
    t.eq([::HPV.potentialID(bro), ::HPV.row0(bro)],
        ["perk.hackflows.potential_0_fail", ::HPV.expectedRow0("perk.hackflows.potential_0_fail")], "[stage, tree] at level 8");
});

test("vanilla: Potential descriptions", function (t) {
    t.eq(::Const.Perks.findById("perk.hackflows.potential_0_fail").Tooltip,
        "This character looked promising, but either due to bad luck or simply lack of talent, they have not fulfilled the potential you thought they had.");
    t.probe("stage 2", ::Const.Perks.findById("perk.hackflows.potential_2").Tooltip);
});
