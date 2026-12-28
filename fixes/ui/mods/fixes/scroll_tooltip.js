// A tooltip hides as the list under the mouse scrolls, the items passing by show none. The next
// one comes as the mouse moves, though it stays on the same item.
(function () {
    // A touchpad's scroll begins by a wheel's turn and goes on by scroll events this close
    var GAP = 200;
    var scrolledAt = 0, waits = false;
    var mouse = {x: 0, y: 0}, stoppedAt = mouse;

    function hide() {
        scrolledAt = Date.now();
        waits = true;
        stoppedAt = mouse;
        Screens.TooltipScreen.mTooltipModule.hideTooltip();
    }

    // Legends scrolls a tall tooltip itself
    function inTooltip(_element) {
        return $(_element).closest('.ui-control-tooltip-module').length > 0;
    }

    function onWheel(_event) {
        var list = $(_event.target).closest('.aciSb_cnt')[0];
        if (list && list.scrollHeight > list.clientHeight && !inTooltip(list)) hide();
    }

    // Others are by the game filling a list, the tooltip stays
    function onScroll(_event) {
        if (Date.now() - scrolledAt < GAP && !inTooltip(_event.target)) hide();
    }

    function onMove(_event) {
        mouse = {x: _event.clientX, y: _event.clientY};
        var moved = Math.abs(mouse.x - stoppedAt.x) + Math.abs(mouse.y - stoppedAt.y);
        if (!waits || moved < Screens.TooltipScreen.mTooltipModule.mMinMouseMovement) return;
        waits = false;
        $(document.elementFromPoint(mouse.x, mouse.y)).parents().addBack().each(function () {
            $(this).triggerHandler('mouseenter' + TooltipModuleIdentifier.KeyEvent.Namespace);
            $(this).triggerHandler('mouseenter.msu-tooltip');
        });
    }

    document.addEventListener('mousewheel', onWheel, true);
    document.addEventListener('scroll', onScroll, true);
    document.addEventListener('mousemove', onMove, true);

    function holdBack(_object, _show) {
        var show = _object[_show];
        _object[_show] = function () {
            if (!waits) return show.apply(this, arguments);
        };
    }
    holdBack(TooltipModule.prototype, 'showTooltip');
    if (window.MSU && MSU.NestedTooltip) holdBack(MSU.NestedTooltip, 'onShowTooltipTimerExpired');
})();
