"use strict";

(function () {
    var LABELS = {
        "Dynamic Perks": "Обзор навыков", "Filter by name": "Поиск по названию", Leave: "Уйти"
    };
    var proto = DynamicPerksOverviewScreen.prototype, createDIV = proto.createDIV;
    proto.createDIV = function (parentDiv) {
        createDIV.call(this, parentDiv);
        this.mContainer.find(".dpf-overview-title, .font-color-subtitle, .label").each(function () {
            var text = $(this).text();
            if (LABELS.hasOwnProperty(text)) $(this).text(LABELS[text]);
        });
    };
})();
