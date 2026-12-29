// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_random_perk@dev mod_msu
// needs: ui
// allow-padding: .random-perk-popup its title and Cancel are centered between frame and cards

local perks = "Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule";
// The game ignores a call to show the screen while it fades, by the page's own clock
local isClosed = @(t) !::World.State.m.CharacterScreen.isVisible()
    && !::World.State.m.CharacterScreen.isAnimating();

test("the hotkey rolls three perks, a picked one gets unlocked", function (t) {
    local bro = t.roster()[0];
    bro.setPerkPoints(1);
    t.state.bro <- bro;
    t.state.had <- bro.getPerkPointsSpent();
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".getRandomPerkCandidates().length > 0");
    local candidates = t.js(perks + ".getRandomPerkCandidates().length");

    t.js("$(document).trigger($.Event('keyup', {keyCode: 80})), true");
    t.eq(t.js("$('.random-perk-lit').length"), 0, "doesn't roll in the stash");
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.switchToPerks(), true");
    yield t.until(@(t) !::World.State.m.CharacterScreen.isAnimating(), 120, "the screen faded in");
    local tuning = ::RandomPerk.Debug ? 1 : 0;
    t.eq(t.js("[$('.random-perk-debug-button').length, $('.random-perk-tuning').length]"),
        [tuning, tuning], "tuning only in the mod's Debug");
    t.js("$(document).trigger($.Event('keyup', {keyCode: 80})), true");
    yield t.untilJs("$('.random-perk-lit').length > 0", 120);
    yield t.untilJs("$('.random-perk-card').length > 0", 1200);
    t.eq(t.js("$('.random-perk-card').length"), candidates < 3 ? candidates : 3);
    yield t.untilJs("(window.rpWait = (window.rpWait || 0) + 1) > 120", 200);

    local id = t.js(perks + ".getRandomPerkCandidates().filter("
        + "function (c) { return c.Perk.Name == $('.random-perk-card:first .name').text() })[0].Perk.ID");
    t.js("$(document).trigger($.Event('keyup', {keyCode: 49})), true");
    yield t.until(@(t) t.state.bro.getPerkPointsSpent() == t.state.had + 1, 120, "1 picks the first card");
    t.eq(t.js("$('.random-perk-popup').length"), 0, "the popup is closed");
    t.eq(bro.getSkills().hasSkill(id), true, "has " + id);
    t.eq(t.js("$('.random-perk-lit').length"), 0, "no perks left lit");
    t.eq(t.js("$('.random-perk-dim').length"), 0, "no perks left dimmed");
});

test("closing the screen mid-roll stops it, so the screen opens again", function (t) {
    t.roster()[0].setPerkPoints(1);
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.random-perk-button').length > 0");
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.switchToPerks(), true");
    t.js("$('.random-perk-button .ui-control').click(), true");
    yield t.untilJs("$('.random-perk-chosen').length > 0", 200);
    ::World.State.toggleCharacterScreen();
    yield t.frames(600);
    t.eq(t.js("$('.random-perk-popup').length"), 0, "no cards on the hidden screen");
    t.eq(::World.State.m.CharacterScreen.isAnimating(), false, "the game sees no popup");
    ::World.State.toggleCharacterScreen();
    yield t.until(@(t) ::World.State.m.CharacterScreen.isVisible(), 120, "the screen opens");
    t.eq(t.js("$('.random-perk-lit').length"), 3, "only the offer is lit");
});

test("the setting sets how many perks a roll offers, the cards in one row", function (t) {
    t.roster()[0].setPerkPoints(1);
    ::RandomPerk.Mod.ModSettings.getSetting("choices").set(4);
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".getRandomPerkCandidates().length > 0");
    local count = ::Math.min(4, t.js(perks + ".getRandomPerkCandidates().length"));
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.switchToPerks(), true");
    t.js("$('.random-perk-button .ui-control').click(), true");
    yield t.untilJs("$('.random-perk-card').length > 0", 1200);
    t.eq(t.js("$('.random-perk-card').length"), count);
    t.eq(t.js("$('.random-perk-card:last').offset().top == $('.random-perk-card:first').offset().top"), true, "one row");
    t.eq(t.js("$('.random-perk-card:first').offset().left >= 0 && $('.random-perk-card:last').offset().left + $('.random-perk-card:last').outerWidth() <= $(window).width()"),
        true, "on the screen");
    // The game keeps a screen with a popup open, for the next test too
    t.js("$('.random-perk-popup').findPopupDialogCancelButton().click(), true");
    ::RandomPerk.Mod.ModSettings.getSetting("choices").set(3);
});

local function weightOf(_t, _id) {
    return _t.js("(function (m) { return m.getRandomPerkWeight([].concat.apply([], m.mPerkTree)"
        + ".filter(function (p) { return p.ID == '" + _id + "' })[0]) })(" + perks + ")");
}

// The weight as if no perk was passed over
local function unpenalized(_t, _id) {
    local state = perks + ".mDataSource.getSelectedBrother().random_perk";
    local was = _t.js(state + ".Rejected");
    _t.js(state + ".Rejected = '', true");
    local weight = weightOf(_t, _id);
    _t.js(state + ".Rejected = '" + was + "', true");
    return weight;
}

test("an offer survives a reload, passed over perks get rarer", function (t) {
    t.roster()[0].setPerkPoints(2);
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.random-perk-button').length > 0");
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.switchToPerks(), true");
    t.js("$('.random-perk-button .ui-control').click(), true");
    yield t.untilJs("$('.random-perk-card').length == 3", 1200);
    local offer = t.roster()[0].getFlags().get("RandomPerk.Offer");
    t.js("$('.random-perk-popup').findPopupDialogCancelButton().click(), true");
    yield t.frames(5);
    t.eq(t.js("$('.random-perk-lit').length"), 3, "the offer stays lit");
    ::World.State.m.CharacterScreen.hide();
    t.save("offered");
    yield t.load("offered");

    local bro = t.roster()[0];
    t.eq(bro.getFlags().get("RandomPerk.Offer"), offer, "the offer is in the save");
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.random-perk-button').length > 0");
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.switchToPerks(), true");
    t.eq(t.js("$('.random-perk-lit').length"), 3, "lit after a reload");
    t.js("$('.random-perk-button .ui-control').click(), true");
    yield t.untilJs("$('.random-perk-card').length == 3", 10);  // no animation, the same offer
    t.eq(t.js("$('.random-perk-card:last').css('opacity')"), "1", "shown at once");
    local ids = split(split(offer, "|")[1], ",");
    t.eq(t.js("$('.random-perk-card .name').map(function () { return $(this).text() }).get()"),
         ids.map(@(id) ::Const.Perks.findById(id).Name), "the same cards");

    t.js("$('.random-perk-card:first').click(), true");
    yield t.untilJs(perks + ".mPerkTree[0].some(function (p) { return p.ID == '" + ids[0] + "' && p.Unlocked })");
    t.eq(bro.getFlags().has("RandomPerk.Offer"), false, "the offer is spent");
    t.eq(bro.getFlags().get("RandomPerk.Rejected"), ids[1] + "," + ids[2] + ";");
    t.near(weightOf(t, ids[1]), unpenalized(t, ids[1]) / 3.0, 0.001);

    t.js("$('.random-perk-button .ui-control').click(), true");
    yield t.untilJs("$('.random-perk-card').length == 3", 1200);
    t.js("$('.random-perk-card:first').click(), true");
    t.state.was <- ";" + ids[1];
    yield t.until(@(t) t.roster()[0].getFlags().get("RandomPerk.Rejected").find(t.state.was) != null, 120, "the second pick");
    local again = split(bro.getFlags().get("RandomPerk.Rejected"), ";")[0];
    foreach (id in ids.slice(1)) {
        if (!bro.hasPerk(id) && split(again, ",").find(id) == null) t.near(weightOf(t, id), unpenalized(t, id) / 2.0, 0.001, id);
    }
});

test("some perks are favored, more so for the player character", function (t) {
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
    if (t.js("typeof DynamicPerks != 'undefined'")) return t.skip("a fixed perk tree");
    local ids = ["perk.nine_lives", "perk.underdog", "perk.colossus", "perk.dodge", "perk.nimble", "perk.battle_forged"];
    local sg = ::Hooks.hasMod("mod_stupid_game");
    t.eq(ids.map(@(id) weightOf(t, id)), sg ? [7, 7, 5, 1, 5, 5] : [3, 3, 1, 1, 5, 5]);

    ::World.State.m.CharacterScreen.hide();
    t.roster()[0].getFlags().set("IsPlayerCharacter", true);
    yield t.until(isClosed, 600, "the screen is closed");
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".mDataSource.getSelectedBrother().random_perk.Special");
    t.eq(ids.map(@(id) weightOf(t, id)), sg ? [7, 7, 10, 3, 5, 5] : [3, 3, 2, 3, 5, 5]);
});

test("druid perks together are in half the offers, necro and bard ones too", function (t) {
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
    local ids = "['perk.druid.regrowth', 'perk.druid.hatch', 'perk.necro.possess',"
        + " 'perk.bard_music', 'perk.druidic', 'perk.a', 'perk.b', 'perk.c', 'perk.d', 'perk.e']";
    local weights = @() t.js("(function (ids) { var w = " + perks + ".getRandomPerkWeights(ids.map(function (id) {"
        + " return {Perk: {ID: id, PerkGroupIDs: []}} }), 3);"
        + " return ids.map(function (id) { return Math.round(w[id] * 100) }) })(" + ids + ")");
    // 1 - (1 - part) ^ 3 = 50%, part = own / total: 2.08 / (2.08 + 8),
    // then 2.36 / (2.36 + 9.08) and 2.71 / (2.71 + 10.44)
    t.eq(weights(), [104, 104, 236, 271, 100, 100, 100, 100, 100, 100]);
    ::RandomPerk.Mod.ModSettings.getSetting("special").set(false);
    t.eq(weights(), array(10, 100));
    ::RandomPerk.Mod.ModSettings.getSetting("special").set(true);
});

test("banner perks together are in 3/4 of the offers for a bro with a banner, Supporter, Command and polearm ones x3", function (t) {
    local bro = t.roster()[0], items = bro.getItems();
    bro.getBaseProperties().RangedSkill = bro.getBaseProperties().MeleeSkill;
    local weights = @(t) t.js("(function (perks) { var w = " + perks + ".getRandomPerkWeights(perks.map(function (p) {"
        + " return {Perk: p} }), 3); return perks.map(function (p) { return Math.round(w[p.ID] * 100) }) })(["
        + "{ID: 'perk.rally_the_troops', PerkGroupIDs: []}, {ID: 'perk.fortified_mind', PerkGroupIDs: []},"
        + " {ID: 'perk.mastery.polearm', PerkGroupIDs: ['pg.special.rf_leadership', 'pg.rf_polearm']},"
        + " {ID: 'perk.inspiring_presence', PerkGroupIDs: ['pg.special.rf_leadership']},"
        + " {ID: 'perk.rf_supporter', PerkGroupIDs: ['pg.special.rf_leadership']},"
        + " {ID: 'perk.rf_polearm_test', PerkGroupIDs: ['pg.rf_polearm']},"
        + " {ID: 'perk.a', PerkGroupIDs: []}, {ID: 'perk.b', PerkGroupIDs: []}])");
    local result = [];
    foreach (banner in [false, true]) {
        ::World.State.m.CharacterScreen.hide();
        foreach (slot in [::Const.ItemSlot.Mainhand, ::Const.ItemSlot.Offhand]) {
            local item = items.getItemAtSlot(slot);
            if (item != null) items.unequip(item);
        }
        if (banner) items.equip(::new("scripts/items/tools/player_banner"));
        yield t.until(isClosed, 600, "the screen is closed");
        ::World.State.showCharacterScreen();
        yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
        result.push(weights(t));
    }
    // 4 * 1.17 / (4 * 1.17 + 8) = 1 - 0.25 ^ (1 / 3)
    t.eq(result, [[100, 100, 100, 100, 100, 100, 100, 100], [117, 117, 117, 117, 300, 300, 100, 100]]);
});

test("the weapon at hand favors its perks, and more with Stupid Game", function (t) {
    local bro = t.roster()[0], items = bro.getItems();
    local props = bro.getBaseProperties();
    props.RangedSkill = props.MeleeSkill;
    // Vanilla perks and Reforged ones by group, as Reforged has no masteries
    local tests = ["perk.bullseye", "perk.footwork", "perk.mastery.bow", "perk.mastery.polearm", "perk.shield_expert",
        "pg.rf_bow", "pg.rf_polearm", "pg.rf_shield"];
    local weightOf = @(t, id) t.js(perks + ".getRandomPerkWeight("
        + (id.find("pg.") == 0 ? "{ID: 'perk.test', PerkGroupIDs: ['" + id + "']})" : "{ID: '" + id + "', PerkGroupIDs: []})"));
    local weights = [];
    foreach (gear in [["weapons/short_bow"], ["weapons/pike"], ["weapons/arming_sword", "shields/wooden_shield"]]) {
        ::World.State.m.CharacterScreen.hide();
        foreach (slot in [::Const.ItemSlot.Mainhand, ::Const.ItemSlot.Offhand]) {
            local item = items.getItemAtSlot(slot);
            if (item != null) items.unequip(item);
        }
        foreach (path in gear) items.equip(::new("scripts/items/" + path));
        yield t.until(isClosed, 600, "the screen is closed");
        ::World.State.showCharacterScreen();
        yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
        weights.push(tests.map(@(id) weightOf(t, id)));
    }
    local sg = ::Hooks.hasMod("mod_stupid_game");
    t.eq(weights, [[sg ? 9 : 1, sg ? 5 : 1, 2, 1, 1, 2, 1, 1], [1, sg ? 5 : 1, 1, 2, 0.5, 1, 2, 1], [1, 1, 1, 1, 2, 1, 1, 2]]);
});

test("a two-handed weapon is at odds with shields, duelists and Crippling Strikes, a free hand with shields", function (t) {
    local bro = t.roster()[0], items = bro.getItems();
    bro.getBaseProperties().RangedSkill = bro.getBaseProperties().MeleeSkill;
    local ids = ["perk.shield_expert", "perk.duelist", "perk.crippling_strikes"];
    local result = [];
    foreach (gear in [["greatsword"], ["arming_sword"], ["arming_sword", "wooden_shield"],
                      ["short_bow"], []]) {
        ::World.State.m.CharacterScreen.hide();
        foreach (slot in [::Const.ItemSlot.Mainhand, ::Const.ItemSlot.Offhand]) {
            local item = items.getItemAtSlot(slot);
            if (item != null) items.unequip(item);
        }
        if (gear.len() > 0) items.equip(::new("scripts/items/weapons/" + gear[0]));
        if (gear.len() > 1) items.equip(::new("scripts/items/shields/" + gear[1]));
        yield t.until(isClosed, 600, "the screen is closed");
        ::World.State.showCharacterScreen();
        yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
        result.push(ids.map(@(id) t.js(perks + ".getRandomPerkWeight({ID: '" + id
            + "', PerkGroupIDs: []})")));
    }
    // A shield at hand favors its perks x2
    t.eq(result, [[0.5, 0.5, 0.5], [0.5, 1, 1], [2, 1, 1], [1, 1, 1], [1, 1, 1]]);
});

test("potential perks weigh 9, with Stupid Game 99", function (t) {
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
    t.eq(t.js(perks + ".getRandomPerkWeight({ID: 'perk.rf_promised_potential', PerkGroupIDs: []})"),
        ::Hooks.hasMod("mod_stupid_game") ? 99 : 9);
});

test("a ranged perk doubles Quick Hands, Bags and Belts and Footwork", function (t) {
    if (t.js("typeof DynamicPerks != 'undefined'")) return t.skip("vanilla perk groups");
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
    local ids = ["perk.quick_hands", "perk.bags_and_belts", "perk.footwork", "perk.pathfinder"];
    t.state.before <- ids.map(@(id) weightOf(t, id));

    ::World.State.m.CharacterScreen.hide();
    t.roster()[0].unlockPerk("perk.mastery.bow");
    yield t.until(isClosed, 600, "the screen is closed");
    ::World.State.showCharacterScreen();
    yield t.untilJs("[].concat.apply([], " + perks + ".mPerkTree).some(function (p) { return p.ID == 'perk.mastery.bow' && p.Unlocked })");
    local after = ids.map(@(id) weightOf(t, id));
    foreach (i, k in [2, 2, 2, 1]) t.near(after[i], t.state.before[i] * k, 0.001, ids[i]);
});

test("vanilla stand-in groups: +100%", function (t) {
    if (t.js("typeof DynamicPerks != 'undefined'")) return t.skip("vanilla perk groups");
    local bro = t.roster()[0];
    foreach (id in ["perk.dodge", "perk.brawny", "perk.quick_hands"]) bro.unlockPerk(id);
    bro.getBaseProperties().RangedSkill = bro.getBaseProperties().MeleeSkill;
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
    local ids = ["perk.nimble", "perk.relentless", "perk.battle_forged", "perk.bags_and_belts", "perk.mastery.throwing",
        "perk.rally_the_troops", "perk.pathfinder"];
    local weights = ids.map(@(id) weightOf(t, id));
    // Nimble is at odds with Brawny
    foreach (i, w in [5, 2, 10, 2, 2, 1, 1]) t.near(weights[i], w, 0.001, ids[i]);
});

test("settings turn off special weights and favored groups", function (t) {
    if (t.js("typeof DynamicPerks != 'undefined'")) return t.skip("vanilla perk groups");
    t.roster()[0].unlockPerk("perk.dodge");
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
    local potential = @() t.js(perks + ".getRandomPerkWeight({ID: 'perk.rf_promised_potential', PerkGroupIDs: []})");
    local settings = ::RandomPerk.Mod.ModSettings;
    settings.getSetting("special").set(false);
    t.eq([weightOf(t, "perk.nine_lives"), potential(), weightOf(t, "perk.nimble")], [1, 1, 2]);
    settings.getSetting("groups").set(false);
    t.eq(weightOf(t, "perk.nimble"), 1);
    settings.getSetting("special").set(true);
    t.eq([weightOf(t, "perk.nine_lives"), potential(), weightOf(t, "perk.nimble")], [::Hooks.hasMod("mod_stupid_game") ? 7 : 3, ::Hooks.hasMod("mod_stupid_game") ? 99 : 9, 5]);
    settings.getSetting("groups").set(true);
});

test("a ranged bro gets melee perks half as often, a melee bro ranged ones", function (t) {
    local perksJs = ["{ID: 'perk.mastery.bow'}", "{ID: 'perk.rf_target_practice', PerkGroupIDs: ['pg.rf_bow']}",
        "{ID: 'perk.mastery.throwing', PerkGroupIDs: []}", "{ID: 'perk.mastery.sword'}",
        "{ID: 'perk.rf_tempo', PerkGroupIDs: ['pg.rf_sword']}", "{ID: 'perk.quick_hands', PerkGroupIDs: []}",
        "{ID: 'perk.overwhelm', PerkGroupIDs: ['pg.rf_ranged']}"];
    // Melee and ranged skills, the style they make, weights
    local cases = [[40, 50, "ranged", [1, 1, 1, 0.5, 0.5, 1, 1]], [60, 50, "melee", [0.5, 0.5, 0.5, 1, 1, 1, 1]],
        [55, 50, "", [1, 1, 1, 1, 1, 1, 1]]];
    local bro = t.roster()[1];
    ::RandomPerk.Mod.ModSettings.getSetting("groups").set(false);
    foreach (c in cases) {
        bro.getBaseProperties().MeleeSkill = c[0];
        bro.getBaseProperties().RangedSkill = c[1];
        ::World.State.showCharacterScreen();
        yield t.untilJs(perks + ".mDataSource.getSelectedBrother()");
        t.js(perks + ".mDataSource.selectedBrotherById(" + bro.getID() + "), true");
        t.js(perks + ".mDataSource.getSelectedBrother().random_perk.Rejected = '', true");
        t.eq(t.js(perks + ".mDataSource.getSelectedBrother().random_perk.Style"), c[2], c[2]);
        t.eq(perksJs.map(@(p) t.js(perks + ".getRandomPerkWeight(" + p + ")")), c[3], c[2]);
        ::World.State.m.CharacterScreen.hide();
        yield t.until(isClosed, 600, "the screen is closed");
    }
    ::RandomPerk.Mod.ModSettings.getSetting("groups").set(true);
});

test("throwing weapons at hand or in the bag favor their perks x3, a weapon in the bag Quick Hands, a heavy one Bags and Belts", function (t) {
    local bro = t.roster()[0], items = bro.getItems();
    bro.getBaseProperties().RangedSkill = bro.getBaseProperties().MeleeSkill;
    local ids = ["perk.mastery.throwing", "pg.rf_throwing", "perk.quick_hands", "perk.bags_and_belts", "perk.rf_tricksters_purses"];
    local weightsOf = @(t, ids) ids.map(@(id) t.js(perks + ".getRandomPerkWeight("
        + (id.find("pg.") == 0 ? "{ID: 'perk.test', PerkGroupIDs: ['" + id + "']})" : "{ID: '" + id + "', PerkGroupIDs: []})")));
    local result = [];
    foreach (gear in [[], ["throwing_axe"], [null, "throwing_axe"], [null, "knife"], [null, "hand_axe"], [null, "longsword"]]) {
        ::World.State.m.CharacterScreen.hide();
        foreach (slot in [::Const.ItemSlot.Mainhand, ::Const.ItemSlot.Offhand, ::Const.ItemSlot.Bag])
            foreach (item in items.getAllItemsAtSlot(slot)) slot == ::Const.ItemSlot.Bag ? items.removeFromBag(item) : items.unequip(item);
        if (gear.len() > 0 && gear[0] != null) items.equip(::new("scripts/items/weapons/" + gear[0]));
        if (gear.len() > 1) items.addToBag(::new("scripts/items/weapons/" + gear[1]));
        yield t.until(isClosed, 600, "the screen is closed");
        ::World.State.showCharacterScreen();
        yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
        result.push(weightsOf(t, ids));
    }
    t.eq(result, [[1, 1, 1, 1, 1], [3, 3, 3, 3, 3], [3, 3, 3, 3, 3], [1, 1, 2, 1, 1], [1, 1, 2, 2, 1], [1, 1, 2, 1, 1]]);

    // A taken perk doing the same drops the multiplier
    ::World.State.m.CharacterScreen.hide();
    items.addToBag(::new("scripts/items/weapons/throwing_axe"));
    bro.unlockPerk("perk.bags_and_belts");
    local hybrid = ::Hooks.hasMod("mod_reforged") && bro.getPerkTree().hasPerk("perk.rf_hybridization");
    if (hybrid) bro.unlockPerk("perk.rf_hybridization");
    yield t.until(isClosed, 600, "the screen is closed");
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
    // Hybridization is of the throwing group itself
    t.eq(weightsOf(t, ids), [3, hybrid ? 6 : 3, hybrid ? 1 : 3, 3, 1]);
});

test("perks at odds with the taken ones are rarer, a group's bonus is capped", function (t) {
    ::World.State.showCharacterScreen();
    yield t.untilJs(perks + ".mPerkTree && " + perks + ".mDataSource.getSelectedBrother()");
    local settings = ::RandomPerk.Mod.ModSettings;
    local style = "";
    // A perk is "id" in vanilla, "id@group" in Reforged
    local weight = @(id, taken) t.js("(function () {"
        + " var perk = function (s) { var p = s.split('@');"
        + "   return {ID: 'perk.' + p[0], Unlocked: true,"
        + "     PerkGroupIDs: p[1] && ['pg.' + p[1]]} };"
        + " var m = {mPerkTree: ['" + taken + "'.split(' ').filter(Boolean).map(perk)],"
        + "   mDataSource: {getSelectedBrother: function () { return {random_perk: {Offer: '',"
        + "     Rejected: '', Style: '" + style + "', Mods: [], Weapon: '', Wielded: []}} }}};"
        + " return Math.round(1000 * " + perks + ".getRandomPerkWeight.call(m, perk('" + id + "')))"
        + " })()");
    // Against the same perk with nothing taken
    local change = @(id, taken) ::Math.round(1000.0 * weight(id, taken) / weight(id, ""));
    local sweeping = "rf_sweeping_strikes@rf_power", reaper = "rf_swordmaster_reaper@rf_swordmaster",
        dealer = "rf_death_dealer@rf_agile", gaps = "rf_through_the_gaps@rf_spear",
        spear = "mastery.spear@rf_spear", king = "rf_king_of_all_weapons@rf_spear",
        double = "rf_double_strike@rf_swift";
    local cases = [
        [sweeping, "", 1000],
        [sweeping, gaps, 500],
        [sweeping, gaps + " " + spear, 333],
        // No lower than a third
        [sweeping, gaps + " " + spear + " " + king + " " + double, 333],
        // Taken perks of the same side cancel, a group mate off the pair does not
        [sweeping, gaps + " " + dealer, 1000],
        [sweeping, gaps + " " + spear + " " + dealer, 500],
        [sweeping, gaps + " crippling_strikes@rf_power", 1000],
        [gaps, spear + " " + sweeping, 2000],
        [gaps, sweeping + " " + reaper, 333],
        // A group gives x3 at most
        [gaps, "a@rf_spear b@rf_spear", 3000],
        [gaps, "a@rf_spear b@rf_spear c@rf_spear d@rf_spear", 3000],
        // Vanilla: Nimble is of a group with Dodge
        ["nimble", "battle_forged", 500],
        ["nimble", "battle_forged brawny", 333],
        ["nimble", "battle_forged dodge", 1000],
        ["brawny", "nimble", 500],
        ["lone_wolf", "rf_phalanx@rf_shield", 500],
        ["rotation", "lone_wolf", 500],
        ["lone_wolf", "rally_the_troops", 1000],
        ["nimble", "colossus", 2000],
        ["colossus", "nimble", 2000],
        // Injuries
        ["coup_de_grace", "crippling_strikes", 2000],
        ["crippling_strikes", "coup_de_grace", 2000],
        ["coup_de_grace@rf_unstoppable", "crippling_strikes@rf_power", 2000],
        ["coup_de_grace@rf_unstoppable", "rf_mauler@rf_cleaver", 1500],
        ["coup_de_grace@rf_unstoppable", "crippling_strikes@rf_power rf_mauler@rf_cleaver", 2500],
        ["coup_de_grace@rf_unstoppable", "rf_kingfisher@rf_trapper", 1500],
        ["rf_dismemberment@rf_axe", "crippling_strikes@rf_power", 1500],
        ["crippling_strikes@rf_power", "rf_dismemberment@rf_axe", 1500],
        ["crippling_strikes", "reach_advantage", 500],
        // Initiative
        ["overwhelm", "dodge", 2000],
        ["overwhelm", "dodge relentless", 2000],
        ["dodge", "overwhelm", 1000],
        ["overwhelm@rf_fast", "rf_skirmisher@rf_medium_armor", 2000],
        ["rf_calculated_strikes@rf_fast", "relentless@rf_light_armor", 2000],
        ["overwhelm@rf_fast", "rf_tempo@rf_sword", 1500],
        ["dodge@rf_light_armor", "rf_tempo@rf_sword", 1500],
        // Medium armor is at odds with both others
        ["rf_poise@rf_medium_armor", "nimble@rf_light_armor", 500],
        ["rf_skirmisher@rf_medium_armor", "battle_forged@rf_heavy_armor", 500],
        // Hackflow's Perks
        ["hackflows.full_force", "brawny", 2000],
        ["hackflows.full_force", "nimble", 500],
        ["hackflows.full_force", "mastery.bow", 500],
        ["hackflows.balance", "hackflows.stabilized", 2000],
        ["hackflows.balance", "battle_forged", 500],
        ["hackflows.stabilized", "dodge", 2000],
        ["hackflows.stabilized", "dodge relentless", 3000],
        // Of two groups together, but it's still one perk
        ["relentless", "dodge", 2000],
        ["hackflows.battle_flow", "taunt", 500],
        ["battle_flow@rf_agile", "shield_expert@rf_shield taunt@rf_tough", 333],
        ["hackflows.battle_flow", "indomitable", 1000],
        ["hackflows.stabilized", "nimble", 500],
        ["hackflows.bloody_harvest", "duelist", 500],
        ["hackflows.bloody_harvest", "shield_expert", 500],
        ["hackflows.bloody_harvest", "mastery.bow", 500],
        // The second hand holds a two-handed weapon, a shield or a net
        ["shield_expert", "mastery.polearm", 500],
        ["shield_expert", "reach_advantage", 500],
        ["shield_expert@rf_shield", sweeping, 500],
        ["rf_kingfisher@rf_trapper", "shield_expert@rf_shield", 500],
        ["rf_kingfisher@rf_trapper", "shield_expert@rf_shield mastery.polearm@rf_polearm", 333],
        // Melee and ranged
        ["mastery.bow", "mastery.sword", 500],
        ["mastery.bow", "mastery.sword mastery.axe", 333],
        ["mastery.sword", "mastery.bow mastery.axe", 1000],
        ["overwhelm@rf_ranged", "mastery.sword@rf_sword", 1000],
        // Melee bros throw too
        ["mastery.throwing", "mastery.sword", 500],
        ["mastery.sword", "mastery.throwing", 1000],
        ["mastery.sword@rf_sword", "bullseye@rf_ranged rf_hybridization@rf_throwing", 1000],
        ["rf_decisive@rf_vigorous", "rf_second_wind@rf_tough", 500],
        ["rf_vigilant@rf_trained", "rf_unstoppable@rf_unstoppable", 500],
        // Duelist works with a shield in Reforged
        ["duelist", "shield_expert", 500],
        ["duelist", "shield_expert reach_advantage", 333],
        ["duelist@rf_swift", "shield_expert@rf_shield", 1000],
    ];
    foreach (c in cases) t.eq(change(c[0], c[1]), c[2], c[0] + " after " + c[1]);

    settings.getSetting("groups").set(false);
    t.eq([change("nimble", "battle_forged"), change("nimble", "dodge")], [500, 1000],
        "Favor Groups is of groups only");
    settings.getSetting("groups").set(true);
    settings.getSetting("special").set(false);
    t.eq([change("nimble", "battle_forged"), change("nimble", "dodge")], [1000, 2000],
        "opposites are of Special Weights");
    settings.getSetting("special").set(true);

    t.eq(weight("hackflows.stabilized", ""), 5000, "as other armor perks");
    t.eq(["brawny", "rf_bulwark", "rf_skirmisher"].map(@(id) weight(id, "")), [2000, 2000, 2000],
        "help in armor, but don't protect themselves");
    // Rare in Reforged, an ordinary perk in vanilla
    t.eq(["rf_rising_star@special.rf_rising_star", "gifted@special.rf_gifted", "gifted",
          "student@special.rf_student", "student"]
        .map(@(id) weight(id, "")), [2000, 2000, 1000, 2000, 1000], "rare perks");
    // By base skills and by perks: the bigger divisor of the two
    style = "ranged";
    t.eq(["", "mastery.bow", "mastery.bow bullseye", "rf_hybridization@rf_throwing"]
        .map(@(taken) weight("mastery.sword", taken)), [500, 500, 333, 1000], "a ranged bro");
    t.eq(weight("underdog", ""), 1000, "Underdog is not for ranged bros");
    style = "melee";
    t.eq(weight("underdog", ""), 3000);
    style = "";
    t.eq([weight("fearsome", "fortified_mind"), weight("fortified_mind", "fearsome")],
        [2000, 1000], "Fearsome is by Resolve");
    // Any ranged perk favors these, once
    foreach (id in ["quick_hands", "bags_and_belts", "footwork", "rf_tricksters_purses@rf_knave"])
        t.eq(["bullseye", "bullseye mastery.crossbow", "mastery.sword"]
            .map(@(taken) weight(id, taken)), [2000, 2000, 1000], id);
});
