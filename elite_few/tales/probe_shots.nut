// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_elite_few@dev mod_msu stdlib@dev
// include: lib/helpers.nut
// needs: ui

// Screenshots of Elite Few's MSU settings page, a slider's tooltip and a master bro. Run by name, with --env app.

local SCREEN = "Screens.ModSettingsScreen";

test("settings page", function (t) {
    ::MSU.SettingsScreen.show(::MSU.SettingsFlags.World);
    yield t.untilJs(SCREEN + ".mOrderedPanels.length > 0");
    t.js("(function (s) { var p = s.getPanel('mod_elite_few'); s.switchToPanel(p); s.switchToFirstPage(p); })("
        + SCREEN + ")");
    yield t.untilJs("$('.msu-settings-screen').css('opacity') == 1", 600);
    ::UI.setCursorPosition(1300, 640);
    yield t.frames(10);
    t.shot("settings_page");

    t.hover(".msu-settings-screen .title:contains('Event/contract')");
    yield t.untilJs("$('.tooltip-module').hasClass('display-block')", 120);
    yield t.frames(10);
    t.shot("event_tooltip");
});


// Character screen: a master sellsword just hired along with a plain one, in a company of veterans.
// [background, level, weapon, offhand, armor, helmet, formation slot]; slots 0-8 front row, 9-17 second.
local company = [
    ["hedge_knight_background",    9, "weapons/greatsword",     null,                    "armor/reinforced_mail_hauberk", "helmets/closed_flat_top_helmet", 4],
    ["retired_soldier_background", 8, "weapons/fighting_spear", "shields/heater_shield", "armor/mail_hauberk",            "helmets/nasal_helmet_with_mail", 3],
    ["militia_background",         7, "weapons/fighting_spear", "shields/kite_shield",   "armor/scale_armor",             "helmets/kettle_hat_with_mail",   5],
    ["brawler_background",         7, "weapons/winged_mace",    "shields/kite_shield",   "armor/lamellar_harness",        "helmets/nasal_helmet_with_mail", 2],
    ["squire_background",          6, "weapons/noble_sword",    "shields/heater_shield", "armor/mail_hauberk",            "helmets/flat_top_with_mail",     6],
    ["deserter_background",        6, "weapons/military_pick",  "shields/heater_shield", "armor/scale_armor",             "helmets/kettle_hat_with_mail",   1],
    ["farmhand_background",        6, "weapons/billhook",       null,                    "armor/mail_shirt",              "helmets/kettle_hat_with_mail",   13],
    ["hunter_background",          7, "weapons/war_bow",        null,                    "armor/padded_leather",          "helmets/padded_kettle_hat",      11],
    ["poacher_background",         5, "weapons/hunting_bow",    null,                    "armor/gambeson",                "helmets/full_aketon_cap",        12],
    ["witchhunter_background",     5, "weapons/crossbow",       null,                    "armor/padded_leather",          "helmets/full_aketon_cap",        14],
];
local stash = [
    ["supplies/ground_grains_item", 25], ["supplies/ground_grains_item", 25], ["supplies/ground_grains_item", 14],
    ["supplies/bread_item", 19], ["ammo/quiver_of_arrows", 11], ["ammo/quiver_of_bolts", 6],
    ["tools/throwing_net", null], ["accessory/bandage_item", null], ["accessory/bandage_item", null],
    ["misc/ghoul_teeth_item", null], ["misc/werewolf_pelt_item", null],
    ["shields/wooden_shield", 0.58], ["weapons/hatchet", 0.81], ["weapons/pitchfork", 0.66], ["weapons/boar_spear", 0.74],
    ["weapons/short_bow", 0.9], ["armor/leather_tunic", 0.62], ["armor/gambeson", 0.47], ["armor/padded_surcoat", 0.88],
    ["helmets/hood", 0.71], ["helmets/aketon_cap", 0.55], ["helmets/mail_coif", 0.39],
    ["weapons/dagger", 0.93], ["weapons/shortsword", 0.62], ["weapons/militia_spear", 0.85], ["weapons/javelin", 0.7],
    ["shields/buckler_shield", 0.44], ["armor/leather_lamellar", 0.36], ["helmets/open_leather_cap", 0.8]
];
local perks = {
    melee = ["perk.colossus", "perk.recover", "perk.steel_brow", "perk.quick_hands", "perk.battle_forged",
        "perk.reach_advantage", "perk.berserk", "perk.killing_frenzy", "perk.indomitable"],
    ranged = ["perk.fast_adaption", "perk.recover", "perk.quick_hands", "perk.pathfinder", "perk.bullseye",
        "perk.footwork", "perk.anticipation", "perk.head_hunter", "perk.overwhelm"]
};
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
local function setupCompany(t) {
    local stashC = ::World.Assets.getStash();
    foreach (e in stash) {
        local item = ::new("scripts/items/" + e[0]);
        if (e[1] != null) {
            if (::std.Util.isKindOf(item, "ammo")) item.setAmmo(e[1]);
            else if (::std.Util.isKindOf(item, "food_item")) item.setAmount(e[1]);
            else item.setCondition(item.getConditionMax() * e[1]);
        }
        stashC.add(item);
    }
    foreach (bro in t.roster()) ::World.getPlayerRoster().remove(bro);
    ::EFT.with({multiplier = "none"}, function () {
        foreach (i, row in company) {
            local bro = ::Tales.hire(row[0], row[6]);
            foreach (j, path in [row[2], row[3], row[4], row[5]]) {
                if (path == null) continue;
                local item = ::new("scripts/items/" + path);
                local wear = row[6] <= 8 ? [0.93, 0.72, 0.81, 0.86][j] : [0.97, 1.0, 0.9, 0.95][j];
                item.setCondition(item.getConditionMax() * (wear - (i % 4) * 0.04));
                ::Tales.equip(bro, item);
            }
            local ranged = row[2].find("bow") != null;
            levelUp(bro, row[1], ranged);
            foreach (p in perks[ranged ? "ranged" : "melee"]) if (bro.getPerkPoints() > 0) bro.unlockPerk(p);
            bro.setHitpoints(bro.getHitpointsMax());
        }
    });
}
// Two sellswords hired the same day, one of them a master
local function hireSellswords() {
    local master = ::EFT.with({multiplier = "all", excludeDubious = true}, @() ::Tales.hire("sellsword_background", 7));
    local plain = ::EFT.with({multiplier = "none"}, @() ::Tales.hire("sellsword_background", 8));
    foreach (bro in [master, plain]) bro.onHired();
    return [master, plain];
}
local function slotOf(t, _bro) {
    return ".is-brother-slot .brother:eq(" + t.js("$('.is-brother-slot .brother').map(function () { return $(this).data('ID'); })"
        + ".get().indexOf(" + _bro.getID() + ")") + ")";
}
local function settle(t) {
    t.state.wait <- 0;
    return t.until(function () { t.state.wait++; return t.state.wait > 60; }, 200, "settled");
}
// Tooltips fade in to 0.99, never quite 1; the frame drawn lags the page by one, so a shot needs a frame more
local function untilTooltip(t) {
    local tip = "$('.tooltip-module')";
    return t.untilJs(tip + ".hasClass('display-block') && !" + tip + ".hasClass('velocity-animating') && +" + tip + ".css('opacity') >= 0.99", 300);
}
local function pointAt(t, _selector) {
    local at = t.js("(function (e) { var o = e.offset(); return [o.left + e.outerWidth() * 0.55, o.top + e.outerHeight() * 0.6]; })($(\"" + _selector + "\"))");
    ::UI.setCursorPosition(at[0].tointeger(), at[1].tointeger());
}

test("a master next to a plain bro", function (t) {
    setupCompany(t);
    local bros = hireSellswords();
    t.probe("talents", [bros[0].m.Talents, bros[1].m.Talents]);
    t.probe("skills", bros.map(@(b) b.getSkills().m.Skills.map(@(s) s.getID())));
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.is-brother-slot .brother').length > 0");
    foreach (i, name in ["ef_master", "ef_plain"]) {
        local sel = slotOf(t, bros[i]);
        t.js("$('" + sel + "').trigger('mousedown').trigger('mouseup').trigger('click')");
        yield settle(t);
        if (i == 0) {
            t.shot("ef_master_plain");
            local icon = "img[src$='trait_icon_masterbro_new.png']";
            t.js("$('.tooltip-module').addClass('display-none').removeClass('display-block')");
            t.hover(icon);
            pointAt(t, icon);
            yield untilTooltip(t);
            yield t.frames(1);
        } else {
            t.unhover("img[src$='trait_icon_masterbro_new.png']");
            t.js("$('.tooltip-module').addClass('display-none').removeClass('display-block')");
            yield settle(t);
        }
        t.shot(name);
    }
});

// The hiring screen of the biggest town: a master hunter after a tryout among plain recruits.
test("a master in a town's hiring roster", function (t) {
    setupCompany(t);
    local town = null;
    foreach (s in ::World.EntityManager.getSettlements())
        if (s.isEnterable() && s.hasBuilding("building.crowd") && (town == null || s.getSize() > town.getSize())) town = s;
    // At time 0 entering a town rerolls its roster, so fill it once inside
    ::World.State.enterLocation(town);
    yield t.untilJs("$('.world-town-screen').css('opacity') == 1");
    town.m.RosterSeed = 7;
    ::EFT.with({multiplier = "none"}, @() town.updateRoster(true));
    local master = ::EFT.with({multiplier = "all", excludeDubious = true}, function () {
        local bro = ::World.getRoster(town.getID()).create("scripts/entity/tactical/player");
        bro.setStartValuesEx(["hunter_background"]);
        return bro;
    });
    ::World.Assets.addMoney(9480 - ::World.Assets.getMoney());
    t.probe("recruits", ::World.getRoster(town.getID()).getAll().map(@(b) b.getBackground().getID()));
    town.getBuilding("building.crowd").onClicked(::World.State.getTownScreen());
    local entries = ".l-hire-dialog-container .list-entry";
    yield t.untilJs("$('" + entries + "').length > 0 && $('.l-hire-dialog-container').css('opacity') == 1");
    local tryout = "$('.l-hire-dialog-container .l-tryout-button .ui-control').click()";
    local masterEntry = "$('" + entries + "').filter(function () { return $(this).data('entry').ID == " + master.getID() + "; })";
    // A plain recruit tried out right below the master, for contrast
    t.js("(function (r) { (r.next().length ? r.next() : r.prev()).find('.list-entry').click(); })(" + masterEntry + ".parent())");
    t.js(tryout);
    yield t.untilJs("$('.l-hire-dialog-container .l-tryout-button .ui-control').hasClass('display-none')");
    t.js(masterEntry + ".click()");
    t.js(tryout);
    local icon = entries + ".is-selected img[src$='trait_icon_masterbro_new.png']";
    yield t.untilJs("$(\"" + icon + "\").length > 0");
    // The list's own scrollListToElement doesn't move it, so the master row goes second from the top by hand
    t.js("(function (e) { var p = e.parent(); while (p[0].scrollHeight <= p[0].clientHeight) p = p.parent();"
        + " p.scrollTop(p.scrollTop() + e.offset().top - p.offset().top - e.outerHeight()); })(" + masterEntry + ")");
    yield t.untilJs("$(\"" + icon + "\").offset().top < 800");
    t.hover(icon);
    pointAt(t, icon);
    yield untilTooltip(t);
    yield t.frames(1);
    t.shot("ef_hire");
});
