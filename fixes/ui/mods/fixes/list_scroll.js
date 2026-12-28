// A notch scrolls 60 times the step in pixels, by those above 5 it skips a page or the whole list.
// 1.77 is what vanilla has cut its other lists to.
var FixesCreateList = $.fn.createList;
$.fn.createList = function (_scrollDelta, _classes, _withoutFrame) {
    var delta = _scrollDelta <= 5 ? _scrollDelta : 1.77;
    return FixesCreateList.call(this, delta, _classes, _withoutFrame);
};
