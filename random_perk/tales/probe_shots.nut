// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_random_perk@dev mod_msu
// needs: ui

// Frames of a roll, for eyeballing the animation, on the tuning panel of the mod's `Debug = true`.
test("roll frames", function (t) {
    local bro = t.roster()[0];
    foreach (id in ["perk.colossus", "perk.pathfinder", "perk.recover", "perk.dodge"]) bro.unlockPerk(id);
    bro.setPerkPoints(1);
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.random-perk-button').length > 0");
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.switchToPerks(), true");
    yield t.frames(30);
    t.js("$('.random-perk-tuning .pick:first').click(), true");
    yield t.frames(5);
    t.shot("panel");
    t.js("$('.random-perk-tuning .option').eq(1).click(), true");
    t.js("$('.random-perk-button .ui-control').click(), true");
    for (local i = 0; i < 40; i++) {
        yield t.frames(15);
        t.shot(format("f%02d", i));
        if (t.js("$('.random-perk-card').length > 0")) break;
    }
    for (local i = 0; i < 4; i++) {
        yield t.frames(10);
        t.shot(format("cards%d", i));
    }
    // :hover needs a real mouse, so apply that rule's style by hand
    t.js("[].slice.call(document.styleSheets).forEach(function (s) { [].slice.call(s.cssRules || []).forEach(function (r) {"
        + " if (/random-perk-card:hover/.test(r.selectorText)) $(r.selectorText.replace(':hover', ':first'))"
        + ".each(function () { this.style.cssText += r.style.cssText }) }) }), true");
    yield t.frames(5);
    t.shot("hover");

    t.eq(t.js("(function (e) { var o = e.offset(); return $(document.elementFromPoint(o.left + 5, o.top + 5)).closest('.reroll').length })($('.random-perk-tuning .reroll:first'))"),
        1, "Reroll is on top of the cards' popup");
    t.js("$('.random-perk-tuning .reroll:first').click(), true");
    yield t.untilJs("$('.random-perk-popup').length == 0 && $('.random-perk-lit').length > 0", 60);
    yield t.untilJs("$('.random-perk-card').length == 3", 1200);
    t.shot("rerolled");

    t.js("RandomPerk.Tune.Look = 'background', true");
    t.js("$(document).trigger($.Event('keyup', {keyCode: 80})), true");
    yield t.untilJs("$('.random-perk-popup').length == 0 && $('.random-perk-chosen').length == 3 && !"
        + "Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule.mRandomPerkRoll", 1200);
    yield t.frames(120);
    t.eq(t.js("$('.random-perk-popup').length"), 0, "P spins without the cards");
    t.shot("spun");
});

// Shots for the mod page, the cards of a roll: 1 and 3 in vanilla, 2 and 4 with `-r mod_reforged`.
// Background, level, weapon, offhand, armor, helmet, formation slot; the first three are the seed's own bros.
local company = [
    [null,                         7, "weapons/fighting_axe",   "shields/heater_shield", "armor/mail_hauberk",            "helmets/nasal_helmet_with_mail", 4],
    [null,                         6, "weapons/heavy_crossbow", null,                    "armor/padded_leather",          "helmets/full_aketon_cap",        12],
    [null,                         6, "weapons/billhook",       null,                    "armor/gambeson",                "helmets/padded_kettle_hat",      13],
    ["sellsword_background",       8, "weapons/warbrand",       null,                    "armor/lamellar_harness",        "helmets/flat_top_with_mail",     3],
    ["hedge_knight_background",    8, "weapons/longaxe",        null,                    "armor/reinforced_mail_hauberk", "helmets/closed_flat_top_helmet", 14],
    ["retired_soldier_background", 7, "weapons/fighting_spear", "shields/heater_shield", "armor/mail_hauberk",            "helmets/nasal_helmet_with_mail", 5],
    ["militia_background",         6, "weapons/fighting_spear", "shields/kite_shield",   "armor/scale_armor",             "helmets/kettle_hat_with_mail",   2],
    ["hunter_background",          6, "weapons/war_bow",        null,                    "armor/mail_shirt",              "helmets/padded_kettle_hat",      11],
    ["squire_background",          5, "weapons/noble_sword",    "shields/heater_shield", "armor/mail_hauberk",            "helmets/flat_top_with_mail",     6],
    ["brawler_background",         5, "weapons/winged_mace",    "shields/kite_shield",   "armor/lamellar_harness",        "helmets/nasal_helmet_with_mail", 1],
    ["deserter_background",        4, "weapons/military_pick",  "shields/heater_shield", "armor/scale_armor",             "helmets/kettle_hat_with_mail",   7],
    ["farmhand_background",        3, "weapons/pitchfork",      null,                    "armor/leather_tunic",           "helmets/hood",                   10],
];
local mastery = {
    fighting_axe = "axe", heavy_crossbow = "crossbow", billhook = "polearm", warbrand = "sword", longaxe = "axe",
    fighting_spear = "spear", war_bow = "bow", noble_sword = "sword", winged_mace = "mace", military_pick = "hammer",
    pitchfork = "polearm"
};
local function perksFor(_row) {
    local weapon = _row[2].slice(8), m = "perk.mastery." + mastery[weapon];
    if (weapon == "war_bow" || weapon == "heavy_crossbow")
        return ["perk.fast_adaption", "perk.recover", "perk.quick_hands", m, "perk.bullseye", "perk.footwork", "perk.anticipation"];
    local perks = ["perk.colossus", "perk.recover", "perk.steel_brow", m];
    if (_row[3] != null) perks.push("perk.shield_expert");
    perks.extend(["perk.battle_forged", "perk.reach_advantage", "perk.berserk"]);
    return perks;
}
// Each level three attributes by the bro's role, the rolled gains
local function levelUp(_bro, _level, _ranged) {
    _bro.m.XP = ::Const.LevelXP[_level - 1];
    _bro.updateLevel();
    local picks = _ranged ? [["rangeSkill", "fatigue", "hitpoints"], ["rangeSkill", "initiative", "rangeDefense"]]
        : [["hitpoints", "meleeSkill", "meleeDefense"], ["meleeSkill", "fatigue", "bravery"]];
    for (local i = 0; _bro.getLevelUps() > 0; i++) {
        local up = _bro.getAttributeLevelUpValues();
        local v = {hitpointsIncrease = 0, braveryIncrease = 0, maxFatigueIncrease = 0, initiativeIncrease = 0,
            meleeSkillIncrease = 0, rangeSkillIncrease = 0, meleeDefenseIncrease = 0, rangeDefenseIncrease = 0};
        foreach (a in picks[i % 2]) v[(a == "fatigue" ? "maxFatigue" : a) + "Increase"] = up[a + "Increase"];
        _bro.setAttributeLevelUpValues(v);
    }
}
// Every bro spends his perk points but the shot ones, who keep one for the roll
local function setupCompany(t, _shotRows) {
    local roster = t.roster();
    foreach (i, row in company) {
        local bro = i < roster.len() ? roster[i] : ::Tales.hire(row[0]);
        foreach (item in bro.getItems().getAllItems()) bro.getItems().unequip(item);
        foreach (j, path in [row[2], row[3], row[4], row[5]]) {
            if (path == null) continue;
            local item = ::new("scripts/items/" + path);
            item.setCondition(item.getConditionMax() * (j == 0 ? 1.0 : 0.97 - (i % 4) * 0.05));
            ::Tales.equip(bro, item);
        }
        levelUp(bro, row[1], row[2] == "weapons/war_bow" || row[2] == "weapons/heavy_crossbow");
        local keep = _shotRows.find(i) != null ? 1 : 0;
        foreach (perk in perksFor(row)) if (bro.getPerkPoints() > keep) bro.unlockPerk(perk);
        bro.setPlaceInFormation(row[6]);
        bro.setHitpoints(bro.getHitpointsMax());
    }
}

// The drawn cursor goes by window pixels, the page measures in its own scaled by the UI scale
local function pointAt(t, _at) {
    local k = ::Settings.getVideoMode().UIScale;
    t.probe("cursor", [_at, k]);
    ::UI.setCursorPosition((_at[0] * k).tointeger(), (_at[1] * k).tointeger());
}

test("page shots", function (t) {
    local reforged = ::Hooks.hasMod("mod_reforged");
    // Choices, the company row of the bro, whether the cursor hovers a card
    local shots = reforged ? [[2, 4, false], [4, 0, true]] : [[1, 3, true], [3, 7, false]];
    setupCompany(t, shots.map(@(s) s[1]));
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.is-brother-slot .brother').length > 0 && $('.random-perk-button').length > 0");
    local button = ".random-perk-button:not(.random-perk-debug-button) .ui-control";
    foreach (s in shots) {
        local bro = t.roster()[s[1]];
        t.probe(bro.getName(), [bro.getBackground().getID(), bro.getLevel(), bro.getPerkPoints()]);
        t.js("RandomPerk.choices = function () { return " + s[0] + " }, true");
        local slot = ".is-brother-slot .brother:eq(" + t.js("$('.is-brother-slot .brother').map(function () "
            + "{ return $(this).data('ID'); }).get().indexOf(" + bro.getID() + ")") + ")";
        t.js("$('" + slot + "').trigger('mousedown').trigger('mouseup').trigger('click'), true");
        yield t.frames(30);
        t.js("Screens.WorldCharacterScreen.mRightPanelModule.mHeaderModule.mSwitchToPerksButton.click(), true");
        yield t.untilJs("$('" + button + "').is(':visible')");
        yield t.frames(30);
        t.js("$('" + button + "').click(), true");
        yield t.untilJs("$('.random-perk-card').length == " + s[0], 1200);
        yield t.untilJs("$('.random-perk-card:last').css('opacity') == 1");
        if (s[2]) {
            // The middle card, in its lower part below the text; :hover needs a real mouse, so its style goes by hand
            local k = (s[0] - 1) / 2;
            t.js("[].slice.call(document.styleSheets).forEach(function (s) { [].slice.call(s.cssRules || []).forEach(function (r) {"
                + " if (/random-perk-card:hover/.test(r.selectorText)) $(r.selectorText.replace(':hover', ':eq(" + k + ")'))"
                + ".each(function () { this.style.cssText += r.style.cssText }) }) }), true");
            local at = t.js("(function (c) { var o = c.offset(), h = c.outerHeight(), d = c.find('.description');"
                + " var below = d.offset().top + d.outerHeight() + 20;"
                + " return [o.left + c.outerWidth() * 0.55, Math.min(o.top + h - 20, Math.max(below, o.top + h * 0.8))] })"
                + "($('.random-perk-card:eq(" + k + ")'))");
            pointAt(t, at);
        } else {
            // On the board left of Cancel, over no card
            local at = t.js("(function (b) { var o = b.offset(); return [o.left - 160, o.top + b.outerHeight() / 2] })"
                + "($('.random-perk-popup').findPopupDialogCancelButton())");
            pointAt(t, at);
        }
        yield t.frames(60);
        // MSU's popup of mod updates, which a player has long closed
        t.js("(function (p) { if (p) [p.mContainer, p.mSmallContainer].forEach(function (c) { c && c.hide() }) })(Screens.MSUPopup), true");
        yield t.frames(5);
        t.shot(format("random-perk-%d%s", s[0], reforged ? "-reforged" : ""));
        t.js("$('.random-perk-popup').findPopupDialogCancelButton().click(), true");
        yield t.untilJs("$('.random-perk-popup').length == 0");
    }
});
