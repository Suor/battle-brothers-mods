// A tooltip over a button covers the rows above, so only an icon and a meter show it
(function () {
    var Header = CharacterScreenLeftPanelHeaderModule.prototype;
    var createRows = Header.createLevelUpDialogContentRow;
    Header.createLevelUpDialogContentRow = function (_definitions) {
        createRows.apply(this, arguments);
        $.each(_definitions, function (_key, _value) {
            var meter = _value.Progressbar.parent(), row = meter.parent();
            row.unbindTooltip();
            [row.children('img:first'), meter].forEach(function (part) {
                part.bindTooltip({contentType: 'ui-element', elementId: _value.TooltipId});
            });
            // Lies over the meter
            _value.Talent.css('pointer-events', 'none');
        });
    };
})();
