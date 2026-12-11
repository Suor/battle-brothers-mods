// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_random_perk@dev mod_reforged
// needs: ui

local perks = "Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule";

// Perks of the bro's tree in a group, strong (weapon, armor) or not, sharing no other group
local function groupPerks(_t, _strong, _n) {
    return _t.js("(function (m) { var all = [].concat.apply([], m.mPerkTree).filter(function (p) {"
        + " return !p.Unlocked && p.PerkGroupIDs.length == 1 && !RandomPerk.Favored[p.ID] });"
        + " var groups = all.map(function (p) { return p.PerkGroupIDs[0] }).filter(function (g) {"
        + "   return g.indexOf('special') < 0 && (RandomPerk.StrongGroups.indexOf(g) >= 0) == " + _strong + " });"
        + " for (var i = 0; i < groups.length; ++i) {"
        + "   var ps = all.filter(function (p) { return p.PerkGroupIDs[0] == groups[i] });"
        + "   if (ps.length >= " + _n + ") return ps.slice(0, " + _n + ").map(function (p) { return p.ID }); } })(" + perks + ")");
}

local function weightOf(_t, _id) {
    return _t.js("(function (m) { return m.getRandomPerkWeight([].concat.apply([], m.mPerkTree)"
        + ".filter(function (p) { return p.ID == '" + _id + "' })[0]) })(" + perks + ")");
}

test("taken perks make their group likelier: +100% for weapons, +50% otherwise", function (t) {
    local bro = t.roster()[0];
    bro.getBaseProperties().RangedSkill = bro.getBaseProperties().MeleeSkill;
    ::World.State.showCharacterScreen();
    yield t.untilJs("$('.random-perk-button').length > 0 && " + perks + ".mPerkTree");
    local weapon = groupPerks(t, true, 3), other = groupPerks(t, false, 2);
    t.probe("weapon", weapon);
    t.probe("other", other);
    t.eq(weightOf(t, weapon[2]), 1, "nothing taken yet");

    foreach (id in [weapon[0], weapon[1], other[0]]) bro.unlockPerk(id);
    ::World.State.m.CharacterScreen.hide();
    yield t.frames(30);
    ::World.State.showCharacterScreen();
    yield t.untilJs("[].concat.apply([], " + perks + ".mPerkTree).some(function (p) { return p.ID == '" + other[0] + "' && p.Unlocked })");
    t.near(weightOf(t, weapon[2]), 3.0, 0.001, "two of its weapon group taken");
    t.near(weightOf(t, other[1]), 1.5, 0.001, "one of its group taken");
});
