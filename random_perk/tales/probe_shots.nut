// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_random_perk@dev mod_msu
// needs: ui

// Frames of a roll, for eyeballing the animation. Run by name.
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
