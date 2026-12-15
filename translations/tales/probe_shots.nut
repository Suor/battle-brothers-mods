// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_hackflows_translations@dev mod_settlement_prices_tooltip==6 backgroundBonuses mod_swifter mod_msu mod_hooks
// langs: ru
// needs: ui

// Screenshots for the mod page: translated mods in a Russian game. Run by name, with --lang ru --env app.

// Tooltips fade in to 0.99, never quite 1; the frame drawn lags the page by one, so a shot needs a frame more
local function untilTooltip(t) {
    local tip = "$('.tooltip-module')";
    return t.untilJs(tip + ".hasClass('display-block') && !" + tip + ".hasClass('velocity-animating') && +" + tip + ".css('opacity') >= 0.99", 300);
}
local function pointAt(t, _selector) {
    local at = t.js("(function (e) { var o = e.offset(); return [o.left + e.outerWidth() * 0.55, o.top + e.outerHeight() * 0.6]; })($(\"" + _selector + "\"))");
    ::UI.setCursorPosition(at[0].tointeger(), at[1].tointeger());
}
local function biggestTown() {
    local town = null;
    foreach (s in ::World.EntityManager.getSettlements())
        if (s.isEnterable() && s.hasBuilding("building.crowd") && (town == null || s.getSize() > town.getSize())) town = s;
    return town;
}

test("Settlement Prices Tooltip: a town's tooltip", function (t) {
    local town = biggestTown();
    town.m.IsVisited = true;  // prices show only for a town seen
    ::World.getCamera().setPos(town.getPos());
    yield t.frames(30);
    // No mouse moves over the engine's window, so the world's hover sees a cursor off the UI at its center
    local cursor = ::Cursor;
    ::Cursor = {getX = @() 960, getY = @() 540, isOverUI = @() false, wasOverUI = @() false}.setdelegate(cursor);
    ::UI.setCursorPosition(960, 540);
    yield t.frames(2);
    yield untilTooltip(t);
    yield t.frames(1);
    t.shot("spt_town");
    ::Cursor = cursor;
});

test("Background Bonuses: a recruit's background", function (t) {
    local town = biggestTown();
    ::World.State.enterLocation(town);
    yield t.untilJs("$('.world-town-screen').css('opacity') == 1");
    town.getBuilding("building.crowd").onClicked(::World.State.getTownScreen());
    local entries = ".l-hire-dialog-container .list-entry";
    yield t.untilJs("$('" + entries + "').length > 1 && $('.l-hire-dialog-container').css('opacity') == 1");
    t.js("$('" + entries + ":eq(1)').click()");
    local icon = entries + ":eq(1) .is-right .is-top img";
    t.hover(icon);
    pointAt(t, icon);
    yield untilTooltip(t);
    yield t.frames(1);
    t.shot("bb_hire");
});

test("Swifter: its settings page", function (t) {
    local screen = "Screens.ModSettingsScreen";
    ::MSU.SettingsScreen.show(::MSU.SettingsFlags.World);
    yield t.untilJs(screen + ".mOrderedPanels.length > 0");
    t.js("(function (s) { var p = s.getPanel('mod_swifter'); s.switchToPanel(p); s.switchToFirstPage(p); })(" + screen + ")");
    yield t.untilJs("$('.msu-settings-screen').css('opacity') == 1", 600);
    ::UI.setCursorPosition(1300, 640);
    yield t.frames(10);
    t.shot("swifter_settings");
});
