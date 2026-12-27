"use strict";

(function () {
    var LABELS = {Perks: "Навыки", "Perk Groups": "Группы навыков"};

    [CharacterScreenPerksModule, WorldTownScreenHireDialogModule].forEach(function (module) {
        var createDIV = module.prototype.createDIV;
        module.prototype.createDIV = function (parentDiv) {
            createDIV.call(this, parentDiv);
            this.mContainer.find(".name").each(function () {
                var text = $(this).text();
                if (LABELS.hasOwnProperty(text)) $(this).text(LABELS[text]);
            });
        };
    });

    var showMessage = TacticalScreen.prototype.RF_showMessage;
    TacticalScreen.prototype.RF_showMessage = function (data) {
        showMessage.call(this, {
            Header: data.Header === "Paused" ? "Пауза" : data.Header,
            Subheader: data.Subheader
                && data.Subheader.replace(/^\(Press (.*) to unpause\)$/, "($1 – продолжить)")
        });
    };
})();
