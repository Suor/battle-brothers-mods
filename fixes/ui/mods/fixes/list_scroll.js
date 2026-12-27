// The step vanilla has cut to 1.77 for other lists of 60px rows, at 8.85 a notch skips a page
var FixesCreateList = $.fn.createList;
$.fn.createList = function (_scrollDelta) {
    if (_scrollDelta === 8.85) arguments[0] = 1.77;
    return FixesCreateList.apply(this, arguments);
};
