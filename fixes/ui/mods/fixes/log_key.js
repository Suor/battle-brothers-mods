"use strict";

(function () {
    var log = TacticalScreenTopbarEventLogModule.prototype;
    var expand = log.expand;
    log.expand = function (_value) {
        this.mExpandDelay = 80; // ms, vanilla's 400 is slow for a key
        return expand.call(this, _value);
    };
    log.fixesToggle = function () {
        this.expand(!this.mIsExpanded);
    };
})();
