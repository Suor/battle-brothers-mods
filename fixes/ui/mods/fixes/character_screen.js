// A popup closes on Esc before the game handles that Esc, which then closes the whole screen
var FixesNotifyPopup = CharacterScreenDatasource.prototype.notifyBackendPopupDialogIsVisible;
CharacterScreenDatasource.prototype.notifyBackendPopupDialogIsVisible = function (_visible) {
    var self = this;
    clearTimeout(this.mFixesPopupTimer);
    if (_visible) return FixesNotifyPopup.call(this, _visible);
    this.mFixesPopupTimer = setTimeout(function () { FixesNotifyPopup.call(self, _visible) }, 200);
};
