// mode: campaign
// matrix: reforged_old, reforged
// mods: mod_fixes@dev stdlib@dev
//       reforged_old: mod_reforged==0.8.18
//       reforged: mod_reforged
// needs: ui

// Keeps the tooltip data the page gets next in window.fxTip
local function catchTip(t) {
    t.js(@"(function () {
        window.fxTip = undefined;
        var tm = Screens.TooltipScreen.mTooltipModule;
        if (!tm.fxQuery) tm.fxQuery = tm.notifyBackendQueryTooltipData;
        tm.notifyBackendQueryTooltipData = function (_data, _callback) {
            return tm.fxQuery.call(this, _data, function (_ret) { window.fxTip = _ret; _callback(_ret); });
        };
    })(), true");
}

test("a sellsword leaving for a better deal shows his tooltip", function (t) {
    local bro = t.roster()[0], id = bro.getID();
    ::Tales.Autoplay = false;
    local ev = ::World.Events.getEvent("event.sellsword_gets_better_deal");
    ev.m.Sellsword = bro;
    ev.m.Amount = 10;
    ev.m.OldPay = bro.getDailyCost();
    t.ok(::World.Events.fire(ev.getID(), false), "fired");
    yield t.untilJs("Screens.WorldEventScreen.isVisible() && $('.msu-nested-tooltip-source').length > 0");
    t.rolls([100]);  // "There must be a way": he refuses and leaves
    ::World.Events.processInput(1);

    local link = "img[src*=kills] + .text .msu-nested-tooltip-source";
    yield t.untilJs("$('" + link + "').length > 0");
    t.eq([::Tales.byId(id), ::Tactical.getEntityByID(id)], [null, null], "gone");
    bro.getID = @() 1969629218;  // in the original a gone bro's id is read from freed memory
    catchTip(t);
    t.hover(link);
    yield t.untilJs("window.fxTip !== undefined");
    local tip = t.js("fxTip");
    t.eq(tip == null ? null : tip[0], {id = 1, type = "title", text = bro.getName()});
    yield t.untilJs("$('.msu-nested-tooltip:visible').css('opacity') > 0.95");
    ::Tales.Autoplay = true;
});
