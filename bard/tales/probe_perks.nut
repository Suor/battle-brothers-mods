// mode: campaign seed=bard-shots fresh=1
// mods: mod_bard@dev stdlib@dev

// Screenshot of a bard's perks on the character screen for the mod page.
// Run by _docs/screenshots.md with -r mod_nicknames@dev.

// Each level three attributes by a front line bard's needs, the rolled gains
local function levelUp(_bro, _level) {
    _bro.m.XP = ::Const.LevelXP[_level - 1];
    _bro.updateLevel();
    local picks = [["bravery", "meleeSkill", "meleeDefense"], ["bravery", "maxFatigue", "hitpoints"]];
    for (local i = 0; _bro.getLevelUps() > 0; i++) {
        local up = _bro.getAttributeLevelUpValues();
        local v = {};
        foreach (a in ["hitpoints", "bravery", "maxFatigue", "initiative", "meleeSkill", "rangeSkill",
                       "meleeDefense", "rangeDefense"]) v[a + "Increase"] <- 0;
        foreach (a in picks[i % 2])
            v[a + "Increase"] = up[(a == "maxFatigue" ? "fatigue" : a) + "Increase"];
        _bro.setAttributeLevelUpValues(v);
    }
}

test("perks", function (t) {
    local bro = ::Tales.hire("minstrel_background");
    foreach (item in bro.getItems().getAllItems()) bro.getItems().unequip(item);
    foreach (path in ["weapons/arming_sword", "tools/bard_horn",
            "armor/barbarians/hide_and_bone_armor", "helmets/nasal_helmet"])
        ::Tales.equip(bro, ::new("scripts/items/" + path));
    levelUp(bro, 8);
    foreach (id in ["perk.colossus", "perk.recover", "perk.rotation", "perk.bard_music",
                    "perk.dodge", "perk.bard_rousing",
                    "perk.nimble"]) bro.unlockPerk(id);
    bro.setHitpoints(bro.getHitpointsMax());
    t.probe("bro", [bro.getName(), bro.getLevel(), bro.getPerkPoints()]);
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.is-brother-slot .brother').length > 0");
    local slot = ".is-brother-slot .brother:eq(" + t.js("$('.is-brother-slot .brother').map(function () "
        + "{ return $(this).data('ID'); }).get().indexOf(" + bro.getID() + ")") + ")";
    t.js("$('" + slot + "').trigger('mousedown').trigger('mouseup').trigger('click'), true");
    yield t.frames(30);
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.mHeaderModule.mSwitchToPerksButton.click(), true");
    yield t.frames(90);
    t.shot("perks");
    // The drawn cursor goes by window pixels, the page measures in its own scaled by the UI scale
    local k = ::Settings.getVideoMode().UIScale;
    foreach (name in ["music", "rousing"]) {
        local icon = "$('img[src*=\"bard/perk_" + name + "\"]:visible')";
        local at = t.js("(function (e) { var o = e.offset(); return [o.left + e.width() * 0.6,"
            + " o.top + e.height() * 0.6] })(" + icon + ")");
        ::UI.setCursorPosition((at[0] * k).tointeger(), (at[1] * k).tointeger());
        t.js(icon + ".mouseenter().mouseover(), true");
        yield t.untilJs("$('.ui-control-tooltip-module:visible').css('opacity') > 0.98", 600);
        t.shot("perks_" + name);
        t.js(icon + ".mouseleave().mouseout(), true");
        yield t.frames(30);
    }
});
