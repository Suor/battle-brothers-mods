// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, nested, reforged, legends
// mods: mod_fixes@dev stdlib@dev
//       nested: mod_msu mod_nested_tooltips
//       reforged: mod_reforged
//       legends: mod_legends
// needs: ui

// Moves the mouse as the page sees it, keeps ids of the tooltips asked for
local page = @"(function () {
    var asked = [], over = null, tm = Screens.TooltipScreen.mTooltipModule;
    var query = tm.notifyBackendQueryTooltipData;
    tm.notifyBackendQueryTooltipData = function (_data) {
        asked.push(_data.elementId);
        return query.apply(this, arguments);
    };
    window.fxAsked = asked;
    // To a part of a level up row, x and y are shares of its size
    window.fxMove = function (row, part, x, y) {
        var box = $('.levelup-container .row').eq(row).find(part)[0].getBoundingClientRect();
        x = box.left + box.width * x;
        y = box.top + box.height * y;
        var to = document.elementFromPoint(x, y);
        // The original's page has no MouseEvent constructor
        var send = function (el, type, related) {
            var e = document.createEvent('MouseEvents');
            e.initMouseEvent(type, true, true, window, 0, x, y, x, y,
                             false, false, false, false, 0, related);
            el.dispatchEvent(e);
        };
        if (over) send(over, 'mouseout', to);
        send(to, 'mouseover', over);
        over = to;
        asked.length = 0;
    };
})(), true";

test("in a level up only an icon and a meter show a tooltip, not a button", function (t) {
    local bro = t.roster()[0];
    bro.m.LevelUps = 1;
    bro.m.Attributes = [];
    bro.fillAttributeLevelUpValues(1);
    yield t.until(@() !::World.State.getMenuStack().hasBacksteps(), 300, "the world map idle");
    ::World.State.showCharacterScreen();
    yield t.until(@(t) ::World.State.m.CharacterScreen.isVisible()
        && !::World.State.m.CharacterScreen.isAnimating(), 300, "the screen is open");
    t.js("$('.level-container').click(), true");
    yield t.untilJs("$('.levelup-container .row').length == 8");
    t.js(page);
    local rows = "Screens.WorldCharacterScreen.mCharacterPanelModule.mCharacterPanelHeaderModule";
    local ids = t.js("(function (h) { return [h.mLevelUpLeftStatsRows, h.mLevelUpRightStatsRows]"
        + ".reduce(function (all, rows) { return all.concat(Object.keys(rows).map(function (k) {"
        + " return rows[k].TooltipId })) }, []) })(" + rows + ")");

    foreach (c in [
        [1, "> img:first", 0.5, 0.5, [ids[1]]],
        [2, ".l-increase-button-container", 0.5, 0.5, []],
        [1, ".l-progressbar-container", 0.5, 0.5, [ids[1]]],
        [6, ".l-increase-button-container", 0.5, 0.5, []],
        // Under the stars
        [6, ".l-progressbar-container", 0.1, 0.1, [ids[6]]],
    ]) {
        t.js("fxMove(" + c[0] + ", '" + c[1] + "', " + c[2] + ", " + c[3] + "), true");
        yield t.frames(40);
        t.eq(t.js("fxAsked"), c[4], "row " + c[0] + " " + c[1]);
    }
    // Not to leave it to the next tale
    t.js("$('.levelup-popup').findPopupDialogCancelButton().click(), true");
    ::World.State.m.CharacterScreen.hide();
    yield t.until(@(t) !::World.State.m.CharacterScreen.isVisible()
        && !::World.State.m.CharacterScreen.isAnimating(), 300, "the screen is closed");
});
