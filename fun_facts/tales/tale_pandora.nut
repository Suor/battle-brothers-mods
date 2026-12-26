// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_pandoras_hobby@../../../3rdparty/pandoras_hobby mod_fun_facts@dev stdlib@dev
// include: lib/helpers.nut

// Pandora's Hobby: its potions give permanent injuries, its temple and medicine heal them.

test("a permanent injury from Perk Powder is suffered", function (t) {
    ::FFT.reset();
    local bro = t.roster()[0];
    ::new("scripts/items/special/ph_perk_powder_item").onUse(bro);
    local got = bro.getSkills().query(::Const.SkillType.PermanentInjury).map(@(s) s.getID());
    t.eq(got.len(), 1, "permanent injuries");
    t.eq(::FFT.stats(bro).Injuries.map(@(r) "injury." + r.Injury), got, "suffered");
});

test("a crisis of faith from the Barbarian King's potion is suffered", function (t) {
    ::FFT.reset();
    local bro = ::Tales.hire("cultist_background");
    ::new("scripts/items/special/ph_barb_king_potion_item").onUse(bro);
    t.eq(::FFT.stats(bro).Injuries.map(@(r) r.Injury), ["ph_faith_crisis"], "suffered");
});

test("a permanent injury healed in a temple: the money and the medicine are counted", function (t) {
    ::FFT.reset();
    local bro = t.roster()[0], town = ::Tales.townWith("building.temple");
    t.ok(town != null, "a town with a temple");
    ::World.Assets.addMoney(20000);
    ::World.Assets.addMedicine(20);
    bro.getSkills().add(::new("scripts/skills/injury_permanent/missing_finger_injury"));
    local temple = ::Tales.visit(town, "building.temple").getTempleDialogModule();
    local money = ::World.Assets.getMoney();
    temple.onTreatInjury([bro.getID(), "injury.missing_finger"]);
    local paid = money - ::World.Assets.getMoney();
    t.ok(paid > 0, "paid");
    t.eq(::FFT.stats(bro).Spent.Temple, [paid], "Spent.Temple vs money paid");

    local medicine = ::World.Assets.getMedicine();
    bro.getSkills().getSkillByID("injury.missing_finger").onNewDay();
    local used = medicine - ::World.Assets.getMedicine();
    t.ok(used > 0, "medicine was used");
    t.eq(::FFT.stats(bro).Spent.Herbs, used, "Spent.Herbs vs medicine used");
});
