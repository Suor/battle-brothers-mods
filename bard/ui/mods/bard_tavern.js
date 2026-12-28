(function () {
    var proto = WorldTownScreenTavernDialogModule.prototype;

    var createDIV = proto.createDIV;
    proto.createDIV = function (_parentDiv) {
        createDIV.call(this, _parentDiv);
        var self = this;
        var layout = $('<div class="l-bard-sing-button"/>');
        this.mDialogContainer.findDialogFooterContainer().append(layout);
        this.mBardSing = layout.createTextButton('', function () {
            SQ.call(self.mSQHandle, 'onBardSing');
        }, '', 1);
        this.mBardSing.bindTooltip({contentType: 'ui-element', elementId: 'bard.Sing'});
    };

    var destroyDIV = proto.destroyDIV;
    proto.destroyDIV = function () {
        this.mBardSing.unbindTooltip();
        this.mBardSing.remove();
        this.mBardSing = null;
        destroyDIV.call(this);
    };

    var loadFromData = proto.loadFromData;
    proto.loadFromData = function (_data) {
        loadFromData.call(this, _data);
        if (!_data) return;
        this.mBardSing.parent().toggle(!!_data.BardSing);
        if (_data.BardSing) this.mBardSing.changeButtonText(_data.BardSing);
    };
})();
