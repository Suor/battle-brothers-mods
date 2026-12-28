// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_random_perk@dev mod_reforged
// needs: ui
// allow-padding: .random-perk-popup its title and Cancel are centered between frame and cards

local perks = "Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule";
// The game ignores a call to show the screen while it fades, by the page's own clock
local isClosed = @(t) !::World.State.m.CharacterScreen.isVisible()
    && !::World.State.m.CharacterScreen.isAnimating();

// Perks of the bro's tree in a group, weapon or not, sharing no other group
local function groupPerks(_t, _weapon, _n) {
    return _t.js("(function (m) { var all = [].concat.apply([], m.mPerkTree).filter(function (p) {"
        + " return !p.Unlocked && p.PerkGroupIDs.length == 1 && !RandomPerk.Favored[p.ID] });"
        + " var groups = all.map(function (p) { return p.PerkGroupIDs[0] }).filter(function (g) {"
        + "   return g.indexOf('special') < 0 && (RandomPerk.Groups.melee.concat(RandomPerk.Groups.ranged).indexOf(g) >= 0) == " + _weapon + " });"
        + " for (var i = 0; i < groups.length; ++i) {"
        + "   var ps = all.filter(function (p) { return p.PerkGroupIDs[0] == groups[i] });"
        + "   if (ps.length >= " + _n + ") return ps.slice(0, " + _n + ").map(function (p) { return p.ID }); } })(" + perks + ")");
}

local function weightOf(_t, _id) {
    return _t.js("(function (m) { return m.getRandomPerkWeight([].concat.apply([], m.mPerkTree)"
        + ".filter(function (p) { return p.ID == '" + _id + "' })[0]) })(" + perks + ")");
}

test("each taken perk makes its group +100% likelier", function (t) {
    local bro = t.roster()[0];
    bro.getBaseProperties().RangedSkill = bro.getBaseProperties().MeleeSkill;
    // The gear at hand favors its groups
    foreach (slot in [::Const.ItemSlot.Mainhand, ::Const.ItemSlot.Offhand]) {
        local item = bro.getItems().getItemAtSlot(slot);
        if (item != null) bro.getItems().unequip(item);
    }
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.random-perk-button').length > 0 && " + perks + ".mPerkTree");
    local weapon = groupPerks(t, true, 3), other = groupPerks(t, false, 2);
    t.probe("weapon", weapon);
    t.probe("other", other);
    t.eq(weightOf(t, weapon[2]), 1, "nothing taken yet");

    foreach (id in [weapon[0], weapon[1], other[0]]) bro.unlockPerk(id);
    ::World.State.m.CharacterScreen.hide();
    yield t.until(isClosed, 600, "the screen is closed");
    ::World.State.showCharacterScreen();
    yield t.untilJs("[].concat.apply([], " + perks + ".mPerkTree).some(function (p) { return p.ID == '" + other[0] + "' && p.Unlocked })");
    t.near(weightOf(t, weapon[2]), 3.0, 0.001, "two of its weapon group taken");
    t.near(weightOf(t, other[1]), 2.0, 0.001, "one of its group taken");
});

test("Professional is 3x likelier until any weapon perk is taken", function (t) {
    local bro = t.roster()[0];
    foreach (slot in [::Const.ItemSlot.Mainhand, ::Const.ItemSlot.Offhand]) {
        local item = bro.getItems().getItemAtSlot(slot);
        if (item != null) bro.getItems().unequip(item);
    }
    local professional = "{ID: 'perk.rf_professional',"
        + " PerkGroupIDs: ['pg.special.rf_professional']}";
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.random-perk-button').length > 0 && " + perks + ".mPerkTree");
    local weapon = t.js("[].concat.apply([], " + perks + ".mPerkTree).filter(function (p) {"
        + " return !p.Unlocked && RandomPerk.isWeaponPerk(p) }).map(function (p) { return p.ID })");
    t.eq(t.js(perks + ".getRandomPerkWeight(" + professional + ")"), 3, "no weapon perk yet");

    bro.unlockPerk(weapon[0]);
    ::World.State.m.CharacterScreen.hide();
    yield t.until(isClosed, 600, "the screen is closed");
    ::World.State.showCharacterScreen();
    yield t.untilJs("[].concat.apply([], " + perks + ".mPerkTree).some(function (p) {"
        + " return p.ID == '" + weapon[0] + "' && p.Unlocked })");
    t.eq(t.js(perks + ".getRandomPerkWeight(" + professional + ")"), 1, "a weapon perk taken");
});
