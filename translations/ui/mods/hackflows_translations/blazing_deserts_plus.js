"use strict";

(function () {
    var LABELS = {
        Leave: "Уйти", Back: "Назад", Select: "Выбрать", Start: "Начать",
        Choose: "Взять", Remove: "Убрать"
    };
    var proto = WorldTownScreenArenaDialogModule.prototype, createDIV = proto.createDIV;

    function translate(button, label) {
        var change = button.changeButtonText;
        button.changeButtonText = function (text) {
            return change.call(this, LABELS[text] || text);
        };
        button.changeButtonText(label);
    }

    proto.createDIV = function (parentDiv) {
        createDIV.call(this, parentDiv);
        translate(this.mLeaveButton, "Leave");
        translate(this.mChooseBrotherButton, "Choose");
        translate(this.mSelectFightButton, "Select");
    };
})();
