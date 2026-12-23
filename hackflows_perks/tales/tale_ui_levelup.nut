// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_hackflows_perks@dev mod_bro_studio@dev mod_retinue_ups@dev mod_hooks mod_msu stdlib@dev
// include: lib/vanilla.nut
// needs: ui
// langs: ru

// The level up dialog has a translated line for each cause of a change, other mods' included.

local function openDialog(t, _bro) {
    ::World.State.showCharacterScreen();
    yield t.until(@(t) !::World.State.m.CharacterScreen.isAnimating(), 300, "the screen faded in");
    local data = "Screens.WorldCharacterScreen.mDataSource";
    t.js(data + ".selectedBrotherById(" + _bro.getID() + "), true");
    yield t.frames(2);
    t.js("$('.character-screen .xp-container .progressbar').click(), true");
    yield t.untilJs("$('.levelup-popup').length == 1");
    yield t.frames(10);
}
// The game env runs all the tests on one page
local cancel = "$('.levelup-popup .l-cancel-button .ui-control').click(), true";
local titles = "$('.levelup-popup .change-title').map(function () { return $(this).text() }).get()";
local icons = "$('.levelup-popup .change-items')"
    + ".map(function () { return $(this).find('img').length }).get()";
// Whether the last line ends above the buttons and the buttons are inside the dialog
local fits = @"(function () {
    var box = function (s) { return $('.levelup-popup ' + s).last()[0].getBoundingClientRect() };
    var popup = $('.levelup-popup')[0].getBoundingClientRect();
    var button = box('.footer .ui-control');
    return [box('.change-items').bottom <= button.top, button.bottom <= popup.bottom];
})()";

local function rise(_changes) {
    local bro = ::Tales.hire("beggar_background");
    local potential = ::HPV.pickPotential(bro);
    foreach (s in bro.getSkills().query(::Const.SkillType.PermanentInjury))
        bro.getSkills().remove(s.get());
    bro.getSkills().add(::new("scripts/skills/injury_permanent/traumatized_injury"));
    potential.m.WillSucceed = true;
    ::HPV.levelTo(bro, 7);
    bro.levelUpChanges <- [];
    potential.m.WillSucceed = true;
    ::HPV.levelTo(bro, 8);
    foreach (title, items in _changes) bro.addLevelUpChanges(title, items);
    return bro;
}
local function skills(_scripts) {
    return _scripts.map(@(s) ::new("scripts/skills/" + s));
}

test("Rising Potential and its cure are separate lines", function (t) {
    local bro = rise({});
    foreach (_ in openDialog(t, bro)) yield _;
    t.eq([t.js(titles), t.js(icons), t.js(fits)],
        [["Растущий потенциал", "Растущий потенциал исцеляет"], [1, 1], [true, true]],
        "[titles, icons, fits]");
    t.shot("levelup_potential");
    t.js(cancel);
});

test("many causes and changes fit in the dialog", function (t) {
    local traits = ["strong" "brave" "lucky" "tough" "athletic"].map(@(s) "traits/" + s + "_trait");
    local bro = rise({
        ["Bro Studio adds"] = skills(traits),
        ["Promoted Surgeon fixes"] = skills(["injury_permanent/brain_damage_injury"])
    });
    foreach (_ in openDialog(t, bro)) yield _;
    local got = t.js(titles);
    got.sort();
    t.eq([got, t.js(fits)], [["Бро Студио добавляет", "Повышенный врачеватель исцеляет",
        "Растущий потенциал", "Растущий потенциал исцеляет"], [true, true]], "[titles, fits]");
    t.shot("levelup_many");
    t.js(cancel);
});
