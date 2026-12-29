// The right button pressed along with the left one sells or takes an item, the drag starts all the
// same, and any button released drops the emptied slot, often onto itself before the sale is done
var FixesItemDragAndDrop = $.fn.assignListItemDragAndDrop;
$.fn.assignListItemDragAndDrop = function (_parent, _onStart, _onEnd, _onDrop) {
    var onDrop = !jQuery.isFunction(_onDrop) ? _onDrop : function (_drag, _drop) {
        if (_drag.data('item').isEmpty === true || _drag[0] === _drop[0]) return;
        _onDrop.apply(this, arguments);
    };
    return FixesItemDragAndDrop.call(this, _parent, _onStart, _onEnd, onDrop);
};
