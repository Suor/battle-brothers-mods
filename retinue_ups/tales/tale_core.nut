// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, hardened, legends-19
// mods: mod_retinue_ups@dev mod_hooks mod_msu stdlib@dev
//       reforged: mod_reforged
//       hardened: mod_hardened
//       19: mod_legends~=19.4

// Promotions through the campfire screen's handler, their effects, and how they survive
// replacing a follower and loading saves. Bug tests are named RU-KB<n> after BUGS.md.
// Overhauls change names, prices and effects of followers, so states are compared to the plain one's.
// Legends 20 has nobody to promote, see tale_legends_20.nut.

local R = @() ::World.Retinue;
local function hire(_slot, _id) {
    local f = ::World.Retinue.getFollower(_id);
    ::World.Retinue.setFollower(_slot, f);
    return f;
}
local function state(_f) {
    return {cost = _f.m.Cost, effects = _f.m.Effects.len(), hasBase = "ru_base" in _f.m,
            promoted = ::World.Retinue.ru_isPromoted(_f)};
}
local function raised(_plain, _cost) {
    return {cost = _plain.cost + _cost, effects = _plain.effects + 1, hasBase = true, promoted = true};
}
local function campfire() { return ::World.State.m.CampfireScreen; }
local function hireSlot() { return ::World.State.m.CampfireScreen.m.HireDialogModule.m.CurrentSlot; }
local function click(_t, _slot, _ctrl = false) {
    _t.js(format("$('img.slot%d').last().trigger($.Event('click', {ctrlKey: %s})) && 0", _slot, _ctrl + ""));
}

test("promote through the campfire handler", function (t) {
    local f = hire(0, "follower.trader");
    local plain = state(f);
    t.eq([plain.hasBase, plain.promoted], [false, false], "hired");
    local hint = f.getTooltip().top();
    t.eq(hint.type, "hint", "promotion hint in the tooltip");

    ::World.Assets.addMoney(-::World.Assets.getMoney() + 6999);
    t.eq(campfire().ru_onSlotCtrlClicked(0), {Result = ::Const.UI.Error.NotEnoughMoney}, "too poor");
    t.eq(state(f).promoted, false, "not promoted when poor");

    ::World.Assets.addMoney(1);
    t.eq(campfire().ru_onSlotCtrlClicked(0), {Result = 0}, "promoted");
    t.eq(::World.Assets.getMoney(), 0, "paid 7000");
    t.eq(state(f), raised(plain, 7000), "promoted state");
    t.eq(f.getName(), f.m.Name + " (Promoted)", "name");
    t.eq(campfire().ru_onSlotCtrlClicked(0), {Result = 999}, "second click does nothing");
});

test("bounty hunter promotion raises the champion chance", function (t) {
    local f = hire(0, "follower.bounty_hunter");
    local plain = ::Tales.factor("hardened") ? 5 : 3;
    ::World.Assets.resetToDefaults();
    t.eq(::World.Assets.m.ChampionChanceAdditional, plain, "plain");
    R().ru_promote(f);
    ::World.Assets.resetToDefaults();
    t.eq(::World.Assets.m.ChampionChanceAdditional, plain + 4, "promoted");
    t.eq(f.m.Effects[0].find("Greatly") != null, true, "effect text");
});

test("drill sergeant promotion trains new hires", function (t) {
    local f = hire(0, "follower.drill_sergeant");
    R().ru_promote(f);
    local bro = ::World.getPlayerRoster().create("scripts/entity/tactical/player");
    bro.setStartValuesEx(["farmhand_background"]);
    bro.onHired();
    local e = bro.getSkills().getSkillByID("effects.trained");
    t.eq(e == null ? null : [e.m.Duration, e.m.XPGainMult], [3, 1.7], "trained effect");
});

test("cook promotion drops one more food", function (t) {
    local f = hire(0, "follower.cook");
    local count = function () {
        local items = [];
        ::Math.seedRandom(7);
        ::World.getPlayerEntity().dropFood(1, ["bread_item"], items);
        return items.len();
    };
    local plain = count();
    R().ru_promote(f);
    t.eq([plain, count()], [1, 2], "food dropped plain, promoted");
});

test("replacing a promoted follower demotes it", function (t) {
    local smith = hire(2, "follower.blacksmith");
    local plain = state(smith), effects = clone smith.m.Effects;
    R().ru_promote(smith);
    t.eq(state(smith), raised(plain, 3000), "promoted");
    local cook = hire(2, "follower.cook");
    t.eq(R().m.Slots[2] == cook, true, "cook in the slot");
    t.eq(state(smith), plain, "blacksmith demoted");
    t.eq(smith.m.Effects, effects, "blacksmith's effects");
});

// RU2: a leftover m.ru_base makes ru_onPromote take the follower for already promoted.
test("RU2: a demoted follower promoted again gets the promotion again", function (t) {
    local smith = hire(2, "follower.blacksmith");
    local plain = state(smith);
    R().ru_promote(smith);
    hire(2, "follower.cook");
    hire(2, "follower.blacksmith");
    R().ru_promote(smith);
    t.eq(state(smith), raised(plain, 3000), "promoted again");
});

// RU1: the UI sends ctrl-clicks on empty slots too.
test("RU1: ctrl-click on an empty slot does nothing", function (t) {
    t.eq(R().m.Slots[1], null, "slot 1 empty");
    t.eq(campfire().ru_onSlotCtrlClicked(1), {Result = 999}, "empty slot does nothing");
});

// RU-KB3 (fixed in 1.2.2): replacing a follower that was never promoted.
test("RU-KB3: replace a non-promotable follower", function (t) {
    hire(2, "follower.cartographer");
    local f = hire(2, "follower.blacksmith");
    t.eq(R().m.Slots[2] == f, true, "new one in the slot");
});

// RU-KB2: a promotion survives a save/load (here within the session: the engine can't restart).
test("RU-KB2: promotion survives save and load", function (t) {
    if (::Tales.factor("legends")) {
        // Legends' event dismisses a follower whose requirements the company doesn't meet
        ::World.Statistics.getFlags().set("TradeGoodsSold", 25);
        ::World.getPlayerRoster().create("scripts/entity/tactical/player")
            .setStartValuesEx(["caravan_hand_background"]);
    }
    local f = hire(0, "follower.trader"), plain = state(f);
    R().ru_promote(f);
    t.save("ru_kb2");
    yield t.load("ru_kb2");
    local g = R().getFollower("follower.trader");
    t.eq(R().m.Slots[0] == g, true, "trader in slot 0");
    t.eq(state(g), raised(plain, 7000), "still promoted");
});

// RU-KB1: the follower objects outlive a load, a save made before the promotion must demote them.
test("RU-KB1: loading an older save undoes the promotion", function (t) {
    local f = hire(0, "follower.trader"), plain = state(f);
    t.save("ru_kb1");
    R().ru_promote(f);
    yield t.load("ru_kb1");
    local g = R().getFollower("follower.trader");
    t.probe("same follower object", f == g);
    t.eq(state(g), plain, "trader after the load");
});

test("clicks on slots: promote with Ctrl, hire without, a locked slot does nothing", {needs = ["ui"]}, function (t) {
    hire(0, "follower.cook");
    ::World.Assets.addMoney(10000);
    ::World.State.m.WorldScreen.hide();
    campfire().show(); // Legends has no button for it
    yield t.untilJs("$('img.slot4').length == 2");
    yield t.until(@() !campfire().isAnimating());

    t.eq(R().getNumberOfUnlockedSlots() < 5, true, "slot 4 is locked");
    campfire().m.HireDialogModule.setCurrentSlot(-1);
    click(t, 4);
    yield t.frames(30);
    // Hardened opens it itself
    t.eq(hireSlot(), ::Tales.factor("hardened") ? 4 : -1, "no hiring to a locked slot");

    click(t, 0, true);
    yield t.until(@() R().ru_isPromoted("cook_follower"), 600, "a promotion");
    // A click is lost while the screen is refreshed
    yield t.until(@(t) click(t, 0) || hireSlot() == 0, 600, "hiring");
});
