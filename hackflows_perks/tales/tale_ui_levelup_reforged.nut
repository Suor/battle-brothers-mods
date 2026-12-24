// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged==0.9.3 mod_hackflows_perks@dev mod_hooks stdlib@dev
// needs: ui
// langs: ru

// The level up dialog shows the perk group Rising Potential adds, with the group's own tooltip.

test("Rising Potential and the perk group it adds share a title", function (t) {
    local bro = ::Tales.hire("beggar_background");
    foreach (s in bro.getSkills().query(::Const.SkillType.PermanentInjury))
        bro.getSkills().remove(s.get());
    local potential = ::new("scripts/skills/perks/perk_hackflows_potential");
    bro.getPerkTree().addPerk(potential.getID());
    bro.getSkills().add(potential);
    local before;
    foreach (level in [7 8]) {
        before = clone bro.getPerkTree().getPerkGroups();
        potential.m.WillSucceed = true;
        bro.levelUpChanges <- [];
        bro.m.XP = ::Const.LevelXP[level - 1];
        bro.updateLevel();
    }
    local group = ::DynamicPerks.PerkGroups.findById(bro.getPerkTree().getPerkGroups()
        .filter(@(_, id) before.find(id) == null)[0]);

    ::World.State.showCharacterScreen();
    yield t.until(@(t) !::World.State.m.CharacterScreen.isAnimating(), 300, "the screen faded in");
    t.js("Screens.WorldCharacterScreen.mDataSource.selectedBrotherById("
        + bro.getID() + "), true");
    yield t.frames(2);
    t.js("$('.character-screen .xp-container .progressbar').click(), true");
    yield t.untilJs("$('.levelup-popup').length == 1");
    yield t.untilJs("$('.levelup-popup .change-items img').get().every("
        + "function (img) { return img.complete && img.naturalWidth > 0 })");
    t.eq(t.js("[$('.levelup-popup .change-title').text(), $('.levelup-popup .change-items img')"
            + ".map(function () { return $(this).attr('src').split('gfx/')[1] }).get()]"),
        ["Растущий потенциал растёт и открывает", [potential.getIcon(), group.getIcon()]],
        "[title, icons]");

    t.hover(".levelup-popup .change-items img:last");
    yield t.untilJs("$('.tooltip-module .title:visible').length > 0");
    t.eq(t.js("$('.tooltip-module .title:visible').text()"), ::Rosetta._(group.getName()),
        "the tooltip's title");
});
