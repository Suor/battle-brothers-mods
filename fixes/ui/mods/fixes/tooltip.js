// A tooltip is positioned by its height before its images load, so a tall one ends up past the window's edge
var FixesSetupUITooltip = TooltipModule.prototype.setupUITooltip;
TooltipModule.prototype.setupUITooltip = function (_targetDIV, _data) {
    FixesSetupUITooltip.call(this, _targetDIV, _data);
    var self = this, container = this.mContainer;  // MSU's nested tooltips swap mContainer for the call
    container.find('img').filter(function () { return !this.complete }).one('load', function () {
        if (!container.hasClass('display-block') || !$.contains(container[0], this)) return;
        var current = self.mContainer;
        self.mContainer = container;
        try { self.setupUITooltip(_targetDIV, _data) } finally { self.mContainer = current }
    });
};
