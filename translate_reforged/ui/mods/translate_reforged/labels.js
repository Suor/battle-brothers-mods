"use strict";

(function () {
    var showMessage = TacticalScreen.prototype.RF_showMessage;
    TacticalScreen.prototype.RF_showMessage = function (data) {
        showMessage.call(this, {
            Header: data.Header === "Paused" ? "Пауза" : data.Header,
            Subheader: data.Subheader
                && data.Subheader.replace(/^\(Press (.*) to unpause\)$/, "($1 – продолжить)")
        });
    };
})();
