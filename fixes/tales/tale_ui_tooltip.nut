// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_fixes@dev mod_hooks mod_msu mod_nested_tooltips stdlib@dev
// needs: ui

test("A tall tooltip stays within the window once its images load", function (t) {
    // Too tall for either side of the target once its images load, short before that
    t.js(@"(function () {
        var data = [{id: 1, type: 'title', text: 'Tall'}];
        var wnd = $(window).height(), n = Math.floor((wnd - 80) / 212);  // an event image adds ~212px
        for (var i = 1; i <= n; i++)
            data.push({id: i + 1, type: 'text', text: '[img]gfx/ui/events/event_0' + i + '.png[/img]'});
        var tm = Screens.TooltipScreen.mTooltipModule, query = tm.notifyBackendQueryTooltipData;
        tm.notifyBackendQueryTooltipData = function (_data, _callback) {
            if (_data.elementId !== 'fx.tall') return query.apply(this, arguments);
            _callback(data);
            window.fxPending = $('.msu-nested-tooltip img').filter(function () { return !this.complete }).length == n;
        };
        $('body').append('<div id=""fx-tip-target"" style=""position:fixed;left:200px;top:' + (wnd / 2 - 20) + 'px;width:40px;height:40px""></div>');
        $('#fx-tip-target').bindTooltip({contentType: 'ui-element', elementId: 'fx.tall'});
    })(), true");
    t.hover("#fx-tip-target");
    yield t.untilJs("window.fxPending !== undefined");
    t.eq(t.js("fxPending"), true, "images were loading when placed");

    yield t.untilJs("$('.msu-nested-tooltip img').get().every(function (i) { return i.complete })");
    yield t.frames(5);
    local box = t.js(@"(function () {
        var c = $('.msu-nested-tooltip');
        return {shown: c.hasClass('display-block'), fits: c.offset().top + c.outerHeight(true) <= $(window).height()};
    })()");
    t.eq(box, {shown = true, fits = true});
});
