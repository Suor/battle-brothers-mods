// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_stupid_game@dev mod_hooks mod_msu stdlib@dev

// Screenshots: the after-battle screen with Tempered among injuries and its tooltip.
// Run with --env app, by name (not a tale_ file, so suites skip it).

local Shots = {};
local function showResult(t) {
    local bros = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player);
    local bro = bros[0];
    bro.getFlags().set("sg.Cultist", 3);
    bro.getFlags().set("sg.Finger", 12);
    bro.getFlags().set("sg.Mad", 14);
    ::StupidGame.refresh(bro, ["Mad"]);
    ::Tactical.CombatResultRoster <- bros;
    ::Tactical.State.m.TacticalCombatResultScreen.show();
}
local function untilJs(_code) {
    return @(t) t.js(_code) == true;
}
local firstBro = @() ::World.getPlayerRoster().getAll()[0];
local steps = [
    showResult
    untilJs("$('.overlays-container img').length > 0")
    ::Tales.wait(90)
    function (t) {
        Shots.result <- t.shot("sg_result");
        t.hover(".overlays-container img");
    }
    untilJs("$('.tooltip-module').hasClass('display-block')")
    ::Tales.wait(60)
    function (t) {
        Shots.tooltip <- t.shot("sg_tooltip");
        t.probe("tooltip", t.js("$('.tooltip-module').find('.title, .text').map(function () { return $(this).text(); }).get()"));
        ::Tactical.State.m.TacticalCombatResultScreen.hide();
    }
];

test("shots", function (t) {
    ::Tales.toughen();
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted(steps, firstBro)});
    t.eq(Shots.len(), 2, "shots taken");
});
