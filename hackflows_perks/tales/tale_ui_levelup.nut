// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_hackflows_perks@dev mod_bro_studio@dev mod_retinue_ups@dev mod_hooks mod_msu stdlib@dev
// include: lib/vanilla.nut
// needs: ui
// langs: ru

// The level up dialog has a translated title with icons under it for each mod's changes.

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
// Whether the last line ends above the buttons and the dialog ends right under them
local fits = @"(function () {
    var box = function (s) { return $('.levelup-popup ' + s).last()[0].getBoundingClientRect() };
    var popup = $('.levelup-popup')[0].getBoundingClientRect();
    var button = box('.footer .ui-control');
    return [box('.change-items').bottom <= button.top, button.bottom <= popup.bottom
        && popup.bottom - button.bottom < button.height];
})()";

// Whether each block is under the previous one
local column = @"$('.levelup-popup .change-block').get().every(function (block, i, all) {
    return i == 0
        || all[i - 1].getBoundingClientRect().bottom <= block.getBoundingClientRect().top;
})";
// Whether the gaps above the first title's letters and below the last icon differ by 3px at most
local even = @"(function () {
    var box = function (s) { return $('.levelup-popup ' + s).last()[0].getBoundingClientRect() };
    var title = $('.levelup-popup .change-title')[0].getBoundingClientRect();
    var letters = title.top + title.height * 0.27;
    var above = letters - box('.levelup-container .row .ui-control').bottom;
    var below = box('.footer .ui-control').top - box('.change-items img').bottom;
    return Math.abs(above - below) <= 3 || [above, below];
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

test("Rising Potential and its cure share a title", function (t) {
    local bro = rise({});
    foreach (_ in openDialog(t, bro)) yield _;
    t.eq([t.js(titles), t.js(icons), t.js(fits), t.js(even)],
        [["Растущий потенциал растёт и исцеляет"], [2], [true, true], true],
        "[titles, icons, fits, even gaps]");
    t.js(cancel);
});

test("many causes and changes fit in the dialog", function (t) {
    local traits = ["strong" "brave" "lucky" "tough" "athletic"].map(@(s) "traits/" + s + "_trait");
    local bro = rise({});
    // One by one, a table's order isn't the order of adding
    bro.addLevelUpChanges("Promoted Surgeon fixes",
        skills(["injury_permanent/brain_damage_injury"]));
    bro.addLevelUpChanges("Bro Studio adds", skills(traits));
    foreach (_ in openDialog(t, bro)) yield _;
    local got = t.js(titles);
    got.sort();
    t.eq([got, t.js(column), t.js(fits), t.js(even)], [["Бро Студио добавляет", "Повышенный врачеватель исцеляет",
        "Растущий потенциал растёт и исцеляет"], true, [true, true], true],
        "[titles, column, fits, even gaps]");
    t.js(cancel);
});
