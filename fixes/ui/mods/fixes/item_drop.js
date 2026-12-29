// Any mouse button released ends a drag, so the right one sells or takes the dragged item,
// then drops its emptied slot
var FixesItemDragAndDrop = $.fn.assignListItemDragAndDrop;
$.fn.assignListItemDragAndDrop = function (_parent, _onStart, _onEnd, _onDrop) {
    var onDrop = !jQuery.isFunction(_onDrop) ? _onDrop : function (_drag) {
        if (_drag.data('item').isEmpty !== true) _onDrop.apply(this, arguments);
    };
    return FixesItemDragAndDrop.call(this, _parent, _onStart, _onEnd, onDrop);
};
